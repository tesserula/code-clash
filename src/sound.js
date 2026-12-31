import lobby from '../assets/lobby.mp3'
import forest from '../assets/versus.mp3'
import neon from '../assets/neon.mp3'
import pier from '../assets/pier.mp3'
import ice from '../assets/ice.mp3'
import magma from '../assets/magma.mp3'
import samples from '../assets/arcade.mp3'
import strikes from '../assets/strikes.mp3'
import { cues, tracks, defaultMix } from './cues.js'

const musicFiles = [lobby, forest, neon, pier, ice, magma]

function channel(context, output, level = 1) {
  const gain = context.createGain()
  gain.gain.value = level
  gain.connect(output)
  return gain
}
const valid = (v, lo, hi, fallback) => (Number.isInteger(v) && v >= lo && v <= hi ? v : fallback)
export class Sound {
  constructor(on = true, settings = {}) {
    this.enabled = !!on
    this.inFight = false
    this.stage = 0
    this.paused = false
    this.cache = new Map()
    this.configure(settings)
  }
  configure({ music, effects, track } = {}) {
    const previous = this.mix || defaultMix
    this.mix = {
      music: valid(music, 0, 100, previous.music),
      effects: valid(effects, 0, 100, previous.effects),
      track: valid(track, -1, tracks.length - 1, previous.track),
    }
    this.sync()
  }
  get current() {
    return this.mix.track < 0 ? (this.inFight ? this.stage + 1 : 0) : this.mix.track
  }
  unlock() {
    const AC = window.AudioContext || window.webkitAudioContext
    if (!AC || !this.enabled || document.hidden) return
    if (!this.ctx) {
      try {
        this.attach(new AC({ latencyHint: 'interactive' }))
      } catch {
        this.failed = true
        return
      }
    }
    if (this.ctx.state === 'suspended' || this.ctx.state === 'interrupted')
      this.ctx.resume().catch(() => {})
  }
  attach(c) {
    this.ctx = c
    const limiter = c.createDynamicsCompressor()
    limiter.threshold.value = -6
    limiter.ratio.value = 12
    limiter.knee.value = 4
    limiter.attack.value = 0.002
    limiter.release.value = 0.115
    limiter.connect(c.destination)
    this.master = channel(c, limiter, 0.92)
    this.music = channel(c, this.master, 0)
    this.headroom = channel(c, this.music)
    this.effects = channel(c, this.master, 0)
    this.banksReady = Promise.all(
      [samples, strikes].map(async (uri) => {
        try {
          return await this.decode(uri)
        } catch {
          this.failed = true
          return null
        }
      }),
    ).then((banks) => {
      this.banks = banks
      this.samples = banks[0]
    })
    this.sync()
  }
  async decode(uri) {
    if (!uri.startsWith('data:')) {
      const response = await fetch(uri)
      if (!response.ok) throw new Error('Audio request failed (' + response.status + ')')
      return this.ctx.decodeAudioData(await response.arrayBuffer())
    }
    const raw = atob(uri.slice(uri.indexOf(',') + 1)),
      buf = new Uint8Array(raw.length)
    for (let i = 0; i < raw.length; i++) buf[i] = raw.charCodeAt(i)
    return this.ctx.decodeAudioData(buf.buffer)
  }
  async switchTrack(index) {
    // Only keep two decoded songs. A stage change may outrun an old decode.
    if (!this.cache.has(index)) this.cache.set(index, this.decode(musicFiles[index]))
    const pending = this.cache.get(index)
    this.cache.delete(index)
    this.cache.set(index, pending)
    if (this.cache.size > 2) this.cache.delete(this.cache.keys().next().value)
    let buffer
    try {
      buffer = await pending
    } catch {
      this.cache.delete(index)
      this.failed = true
      return
    }
    if (index !== this.current || !this.enabled || this.playing === index) return
    const c = this.ctx,
      now = c.currentTime
    const source = c.createBufferSource()
    const bus = channel(c, this.headroom, 0)
    const old = this.bg
    const gain = tracks[index][2]
    source.buffer = buffer
    source.loop = true
    source.connect(bus)
    source.onended = () => {
      source.disconnect()
      bus.disconnect()
    }
    source.start(now)
    bus.gain.setValueAtTime(0, now)
    bus.gain.linearRampToValueAtTime(gain, now + (old ? 0.31 : 0.115))
    if (old) {
      const out = this.fader.gain
      const level = out.value
      out.cancelScheduledValues(now)
      out.setValueAtTime(level, now)
      out.linearRampToValueAtTime(0, now + 0.27)
      old.stop(now + 0.29)
    }
    this.playing = index
    this.bg = source
    this.melody = buffer
    this.fader = bus
  }
  set(on) {
    this.enabled = on
    if (on) this.unlock()
    this.sync()
  }
  sync() {
    const c = this.ctx
    if (!c || !this.master) return
    const now = c.currentTime
    this.master.gain.setTargetAtTime(this.enabled ? 0.92 : 0, now, 0.012)
    this.effects.gain.setTargetAtTime(this.mix.effects * 0.01, now, 0.009)
    this.volume = this.mix.music * 0.01 * (this.paused ? 0.21 : this.inFight ? 0.59 : 0.65)
    this.music.gain.setTargetAtTime(this.volume, now, 0.053)
    if (this.enabled && this.playing !== this.current) {
      this.ready = Promise.all([this.banksReady, this.switchTrack(this.current)])
    }
  }
  battle(active, paused = false, stage = this.stage) {
    this.inFight = active
    this.stage = stage
    this.paused = paused
    this.sync()
  }
  duck(to, time) {
    if (!this.enabled || !this.headroom || !this.mix.effects) return
    const now = this.ctx.currentTime,
      g = this.headroom.gain
    const level = g.value
    g.cancelScheduledValues(now)
    g.setValueAtTime(level, now)
    g.linearRampToValueAtTime(Math.min(to, level), now + 0.011)
    g.setTargetAtTime(1, now + 0.033 + time * 0.23, time * 0.52)
  }
  play(name, rate = 1, level = 1, pan = 0, delay = 0) {
    if (!this.enabled || !this.mix.effects || !cues[name]) return
    if (!this.banks) {
      const started = performance.now()
      this.banksReady?.then(() => {
        // Don't replay a whole exchange at once after a slow network request.
        if (performance.now() - started < 250) this.play(name, rate, level, pan, delay)
      })
      return
    }
    const [offset, duration, gain, speed, bank = 0] = cues[name]
    const c = this.ctx
    if (!this.banks[bank]) return
    const src = c.createBufferSource()
    let output = this.effects
    if (c.createStereoPanner) {
      output = c.createStereoPanner()
      output.pan.value = pan
      output.connect(this.effects)
    }
    const v = channel(c, output, 0)
    src.buffer = this.banks[bank]
    src.playbackRate.value = speed * rate
    const now = c.currentTime + delay,
      end = now + duration / (speed * rate)
    const volume = gain * level
    v.gain.setValueAtTime(0, now)
    v.gain.linearRampToValueAtTime(volume, now + 0.0018)
    v.gain.setValueAtTime(volume, end - 0.016)
    v.gain.linearRampToValueAtTime(0, end)
    src.connect(v)
    src.onended = () => {
      src.disconnect()
      v.disconnect()
      if (output !== this.effects) output.disconnect()
    }
    src.start(now, offset, duration)
  }
}
