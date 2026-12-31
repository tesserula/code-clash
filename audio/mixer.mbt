///|
/// Track order matches the selection screen followed by the five arenas.
let tracks : Array[(String, Double)] = [
  ("lobby", 0.81),
  ("versus", 1.35),
  ("neon", 0.91),
  ("pier", 1.0),
  ("ice", 0.9),
  ("magma", 0.94),
]

///|
priv struct Loop {
  track : Int32
  source : AudioNode
  fader : AudioNode
}

///|
priv struct Mixer {
  ctx : AudioContext
  limiter : AudioNode
  master : AudioNode
  music : AudioNode
  ducking : AudioNode
  effects : AudioNode
  mut playing : Loop?
  cache : Array[(Int32, AudioBuffer)]
  fetching : Array[Bool]
  banks : Array[Bank]
  mut recording : AudioNode?
}

///|
priv struct Bank {
  mut buffer : AudioBuffer?
  mut loading : Bool
  pending : Array[(Double, Voice)]
}

///|
priv struct Voice {
  cue : Cue
  rate : Double
  level : Double
  pan : Double
  delay : Double
}

///|
/// The audio context is created lazily on a user gesture.
struct Sound {
  mut enabled : Bool
  mut music : Int32
  mut effects : Int32
  mut track : Int32
  mut in_fight : Bool
  mut stage : Int32
  mut paused : Bool
  mut mixer : Mixer?
  mut tape : Tape?
}

///|
pub fn Sound::new(
  enabled : Bool,
  music : Int32,
  effects : Int32,
  track : Int32,
) -> Sound {
  {
    enabled,
    music: music.clamp(min=0, max=100),
    effects: effects.clamp(min=0, max=100),
    track: track.clamp(min=-1, max=tracks.length() - 1),
    in_fight: false,
    stage: 0,
    paused: false,
    mixer: None,
    tape: None,
  }
}

///|
pub fn Sound::current(self : Sound) -> Int32 {
  if self.track >= 0 {
    self.track
  } else if self.in_fight {
    self.stage + 1
  } else {
    0
  }
}

///|
pub fn Sound::configure(
  self : Sound,
  enabled : Bool,
  music : Int32,
  effects : Int32,
  track : Int32,
) -> Unit {
  self.enabled = enabled
  if music >= 0 && music <= 100 {
    self.music = music
  }
  if effects >= 0 && effects <= 100 {
    self.effects = effects
  }
  if track >= -1 && track < tracks.length() {
    self.track = track
  }
  if enabled {
    self.unlock()
  }
  self.sync()
}

///|
pub fn Sound::battle(
  self : Sound,
  active : Bool,
  paused : Bool,
  stage : Int32,
) -> Unit {
  self.in_fight = active
  self.stage = stage.clamp(min=0, max=tracks.length() - 2)
  self.paused = paused
  if self.tape is Some(tape) {
    tape.append(Battle(active, paused, self.stage))
    return
  }
  self.sync()
}

///|
fn AudioContext::channel(
  self : AudioContext,
  output : AudioNode,
  level : Double,
) -> AudioNode {
  let node = self.gain()
  node.set("gain", level)
  node.connect(output)
  node
}

///|
fn Mixer::new(ctx : AudioContext) -> Mixer {
  let limiter = ctx.compressor()
  limiter.set("threshold", -6.0)
  limiter.set("ratio", 12.0)
  limiter.set("knee", 4.0)
  limiter.set("attack", 0.002)
  limiter.set("release", 0.115)
  limiter.connect(ctx.destination())
  let master = ctx.channel(limiter, 0.92)
  let music = ctx.channel(master, 0.0)
  {
    ctx,
    limiter,
    master,
    music,
    ducking: ctx.channel(music, 1.0),
    effects: ctx.channel(master, 0.0),
    playing: None,
    cache: [],
    fetching: Array::make(tracks.length(), false),
    banks: Array::makei(2, _ => { buffer: None, loading: false, pending: [], }),
    recording: None,
  }
}

///|
fn AudioContext::load(
  self : AudioContext,
  file : String,
  done : (AudioBuffer?) -> Unit,
) -> Unit {
  let fail = fn() { done(None) }
  request_bytes(
    asset(file),
    bytes => self.decode(bytes, buffer => done(Some(buffer)), fail),
    fail,
  )
}

///|
pub fn Sound::unlock(self : Sound) -> Unit {
  if self.tape is Some(_) || !self.enabled || hidden() {
    return
  }
  if self.mixer is None {
    let ctx = open_context()
    if !ctx.valid() {
      return
    }
    self.mixer = Some(Mixer::new(ctx))
    self.sync()
  }
  guard self.mixer is Some(m) else { return }
  let state = m.ctx.state()
  if state == "suspended" || state == "interrupted" {
    m.ctx.wake()
  }
  // A failed request can recover on a later gesture without reloading the page.
  for i, bank in m.banks {
    if bank.buffer is None && !bank.loading {
      bank.loading = true
      m.ctx.load(if i == 0 { "arcade" } else { "strikes" }, fn(result) {
        bank.loading = false
        bank.buffer = result
        if result is Some(buffer) && self.enabled && self.effects > 0 {
          let now = wall_clock()
          for request in bank.pending {
            let (started, voice) = request
            if now - started < 250.0 {
              m.trigger(buffer, voice)
            }
          }
        }
        bank.pending.clear()
      })
    }
  }
  self.start_music(m)
}

///|
pub fn Sound::suspend(self : Sound) -> Unit {
  if self.mixer is Some(m) {
    m.ctx.suspend()
  }
}

///|
/// Post-limiter output, for local gameplay captures. No microphone input.
pub fn Sound::recording_stream(self : Sound) -> MediaStream? {
  guard self.mixer is Some(m) else { return None }
  if m.recording is Some(node) {
    return Some(node.stream())
  }
  if !m.ctx.has_capture() {
    return None
  }
  let output = m.ctx.capture()
  m.limiter.connect(output)
  m.recording = Some(output)
  Some(output.stream())
}

///|
fn Sound::sync(self : Sound) -> Unit {
  guard self.mixer is Some(m) else { return }
  let now = m.ctx.time()
  m.master.target(if self.enabled { 0.92 } else { 0.0 }, now, 0.012)
  m.effects.target(self.effects.to_double() * 0.01, now, 0.009)
  let level = if self.paused {
    0.21
  } else if self.in_fight {
    0.59
  } else {
    0.65
  }
  m.music.target(self.music.to_double() * 0.01 * level, now, 0.053)
  self.start_music(m)
}

///|
/// Keep just the two most recently played soundtracks decoded. A stage change
/// can outrun a fetch, so only play a finished request if it is still current.
fn Sound::start_music(self : Sound, m : Mixer) -> Unit {
  if !self.enabled {
    return
  }
  let index = self.current()
  if m.playing is Some(song) && song.track == index {
    return
  }
  if m.fetching[index] {
    return
  }
  if m.cache.search_by(entry => entry.0 == index) is Some(i) {
    let cached = m.cache.remove(i)
    m.cache.push(cached)
    m.crossfade(index, cached.1)
    return
  }
  m.fetching[index] = true
  m.ctx.load(tracks[index].0, fn(result) {
    m.fetching[index] = false
    guard result is Some(buffer) else { return }
    if !self.enabled || self.current() != index {
      return
    }
    if m.cache.length() >= 2 {
      ignore(m.cache.remove(0))
    }
    m.cache.push((index, buffer))
    m.crossfade(index, buffer)
  })
}

///|
fn Mixer::crossfade(self : Mixer, index : Int32, buffer : AudioBuffer) -> Unit {
  let now = self.ctx.time()
  let source = self.ctx.source()
  let fader = self.ctx.channel(self.ducking, 0.0)
  source.buffer(buffer)
  source.looping(true)
  source.connect(fader)
  source.on_ended(fn() {
    source.disconnect()
    fader.disconnect()
  })
  source.start(now)
  fader.gain_at(0.0, now)
  fader.ramp(
    tracks[index].1,
    now + (if self.playing is Some(_) { 0.31 } else { 0.115 }),
  )
  if self.playing is Some(old) {
    let level = old.fader.level()
    old.fader.cancel(now)
    old.fader.gain_at(level, now)
    old.fader.ramp(0.0, now + 0.27)
    old.source.stop(now + 0.29)
  }
  self.playing = Some({ track: index, source, fader, })
}

///|
fn Sound::duck(self : Sound, to : Double, duration : Double) -> Unit {
  if !self.enabled || self.effects == 0 {
    return
  }
  if self.tape is Some(tape) {
    tape.append(Duck(to, duration))
    return
  }
  guard self.mixer is Some(m) else { return }
  let now = m.ctx.time()
  let level = m.ducking.level()
  m.ducking.cancel(now)
  m.ducking.gain_at(level, now)
  m.ducking.ramp(to.min(level), now + 0.011)
  m.ducking.target(1.0, now + 0.033 + duration * 0.23, duration * 0.52)
}

///|
pub fn Sound::play(
  self : Sound,
  name : String,
  rate~ : Double = 1.0,
  level~ : Double = 1.0,
  pan~ : Double = 0.0,
  delay~ : Double = 0.0,
) -> Unit {
  if !self.enabled || self.effects == 0 {
    return
  }
  guard cues.get(name) is Some(cue) else { return }
  let voice = Voice::{ cue, rate, level, pan, delay, }
  if self.tape is Some(tape) {
    tape.append(Play(voice))
    return
  }
  guard self.mixer is Some(m) else { return }
  let bank = m.banks[cue.bank]
  if bank.buffer is Some(buffer) {
    m.trigger(buffer, voice)
  } else if bank.loading && bank.pending.length() < 32 {
    bank.pending.push((wall_clock(), voice))
  }
}

///|
fn Mixer::trigger(self : Mixer, buffer : AudioBuffer, voice : Voice) -> Unit {
  let source = self.ctx.source()
  let stereo = self.ctx.has_panner()
  let output = if stereo {
    let panner = self.ctx.panner()
    panner.set("pan", voice.pan)
    panner.connect(self.effects)
    panner
  } else {
    self.effects
  }
  let fader = self.ctx.channel(output, 0.0)
  let cue = voice.cue
  let rate = cue.speed * voice.rate
  let volume = cue.gain * voice.level
  let now = self.ctx.time() + voice.delay
  let stop = now + cue.duration / rate
  source.buffer(buffer)
  source.set("playbackRate", rate)
  fader.gain_at(0.0, now)
  fader.ramp(volume, now + 0.0018)
  fader.gain_at(volume, stop - 0.016)
  fader.ramp(0.0, stop)
  source.connect(fader)
  source.on_ended(fn() {
    source.disconnect()
    fader.disconnect()
    if stereo {
      output.disconnect()
    }
  })
  source.sample(now, cue.offset, cue.duration)
}
