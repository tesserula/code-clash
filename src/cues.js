// name, title and loudness trim. Every cue and loop is stored locally.
export const tracks = [
  ['lobby', 'introTrack', 0.81],
  ['versus', 'forestTrack', 1.35],
  ['neon', 'neonTrack', 0.91],
  ['pier', 'pierTrack', 1],
  ['ice', 'iceTrack', 0.9],
  ['magma', 'magmaTrack', 0.94],
]
export const defaultMix = { music: 72, effects: 90, track: -1 }

// Start, duration, gain, pitch and bank. Attacks are cut at the transient.
export const cues = {
  swing: [0.103, 0.35, 1.07, 1.55],
  punch: [1.197, 0.18, 1.08, 1],
  hook: [2.397, 0.18, 1.13, 1],
  jump: [3.596, 0.48, 0.69, 1.26],
  heavy: [5.996, 0.49, 0.9, 0.96],
  skill: [7.196, 0.36, 0.48, 0.86],
  select: [7.195, 0.18, 0.34, 1.72],
  confirm: [8.396, 0.59, 0.9, 1.12],
  land: [9.595, 0.37, 0.89, 1.1],
  guard: [10.795, 0.54, 1.17, 1.16],
  start: [10.795, 0.85, 1.17, 0.86],
  break: [11.996, 0.51, 0.64, 0.95],
  ko: [13.194, 0.55, 0.8, 0.83],
  whip: [0.157, 0.26, 0.82, 1.1, 1],
  snap: [1.195, 0.125, 1.22, 1.12, 1],
  crack: [2.396, 0.133, 1.24, 0.95, 1],
  clap: [3.595, 0.135, 1.14, 0.92, 1],
  thud: [4.795, 0.575, 0.85, 1.12, 1],
  jab: [5.996, 0.132, 1.15, 1, 1],
  slam: [7.205, 0.61, 0.87, 0.93, 1],
  metal: [8.411, 0.8, 0.93, 1.08, 1],
  shatter: [8.416, 0.61, 0.88, 0.87, 1],
  blast: [10.794, 1.18, 0.84, 0.99, 1],
  grit: [11.994, 0.71, 1.42, 1.08, 1],
}

// 0 is the centre of the stereo field. Keeping most of the bass near the
// centre helps the contact read well on both headphones and small speakers.
export function battleMix(e, sound, strength = 1) {
  const pan = Math.max(-0.67, Math.min(0.67, (e.x - 240) / 332))
  const play = (name, rate = 1, gain = 1, delay = 0, bass = false) =>
    sound.play(name, rate, gain * strength, bass ? pan * 0.31 : pan, delay)
  const duck = (to, duration) => sound.duck(1 - (1 - to) * strength, duration)
  switch (e.type) {
    case 'swing':
      play(
        'swing',
        e.kind === 'heavy' ? 0.85 : e.kind === 'hook' ? 1.23 : 1,
        e.kind === 'heavy' ? 1.23 : 0.78,
      )
      break
    case 'dash':
      play('swing', 1.3, 0.66)
      break
    case 'jump':
      play('jump')
      break
    case 'land':
      play('land', e.slam ? 0.7 : 1, e.slam ? 1.47 : 0.84)
      if (e.slam) {
        play('thud', 0.86, 0.7, 0, true)
        play('grit', 0.87, 0.85, 0.025)
      }
      break
    case 'wall':
      play('heavy', 0.76, 0.7)
      play('grit', 1.2, 1.3)
      break
    case 'bell':
      play('guard', 1.1)
      break
    case 'start':
      play('start')
      break
    case 'cast':
      play('skill', e.ex ? 0.78 : 1, e.ex ? 1.14 : 0.79)
      if (['dash', 'zig', 'ram', 'blink', 'upper', 'slash'].includes(e.style)) play('whip', 1.2, 0.6)
      break
    case 'super':
      play('confirm', 0.91, 1.17)
      play('swing', 0.55, 1.4, 0.039)
      duck(0.49, 0.21)
      break
    case 'release':
      play('break')
      break
    case 'hit': {
      if (e.armor) {
        play('metal', 0.83, 1.16)
        play('heavy', 1.15, 0.63)
        break
      }
      if (e.light && !e.final) {
        play(e.kind === 'hook' ? 'crack' : 'snap', 1, e.kind === 'hook' ? 1 : 0.94)
        play(e.kind === 'hook' ? 'hook' : 'punch', 1, 0.92, 0.005)
        play('thud', 1.5, 0.38, 0.011, true)
        duck(0.89, 0.06)
        break
      }
      const scale = e.damage < 9 && !e.final ? 0.68 : 1
      play(e.projectile ? 'clap' : e.combo % 2 ? 'crack' : 'jab', e.ex ? 0.85 : 1, scale)
      play(e.ex || e.skill || e.final ? 'slam' : 'thud', e.final ? 0.84 : 1, scale, 0.007, true)
      play('heavy', e.kind === 'finish' ? 1.15 : 0.89, 0.72 * scale, 0.014)
      if (e.ex && !e.final) play('ko', 1.18, 0.6, 0.048)
      if (e.final) play('blast', 1, 1, 0.043, true)
      duck(e.final ? 0.18 : e.ex ? 0.32 : 0.59, e.final ? 0.45 : e.ex ? 0.26 : 0.15)
      break
    }
    case 'block':
      play('guard', 1.13, 1.04)
      play('jab', 0.86, 0.59, 0.009)
      break
    case 'parry':
      play('guard', 1.72, 1.2)
      play('metal', 1.27, 1.16)
      duck(0.64, 0.11)
      break
    case 'break':
      play('shatter', 1, 1.2)
      play('break', 1.33, 0.52, 0.018)
      break
    case 'ko':
      if (e.reason === 'timeout') play('start', 0.72)
      else play('ko', 0.84, 0.92, 0.25)
      break
  }
}
