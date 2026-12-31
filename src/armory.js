// Every piece uses a local joint. The decorations turn with the wearer, and the
// silhouette, cuff and hand stay in register even in hit and recovery poses.
import { black as ink, bone, tints, glove, boot } from './art-kit.js'
const night = ['#0a1425', '#202039', '#35354f', '#5b5e85', '#97abd9']
const brass = ['#78371e', '#c46419', '#ffb01c', '#ffe265', '#fffec8']
const steel = ['#233248', '#5b718b', '#89acb6', '#cde4ea', '#f5ffed']
const fire = ['#7c2031', '#b72437', '#f64036', '#ff8653', '#ffe9a7']
const aqua = '#50ffda',
  gilt = '#ffcd43'
const arms = {
  cpp: 'plate',
  c: 'plate',
  cs: 'scale',
  php: 'plate',
  zig: 'plate',
  bash: 'plate',
  kotlin: 'paw',
  js: 'paw',
  r: 'paw',
  swift: 'talon',
  scala: 'scale',
  ruby: 'gem',
  elixir: 'gem',
  julia: 'petal',
  haskell: 'rune',
  dart: 'wrap',
  lua: 'rune',
  ts: 'wrap',
}
export function gleam(p, x, y, s = 1, c = bone) {
  p.group(x, y, 0, () => p.p('M-6 0L-1 -1L0 -7L1 -1L6 0L1 1L0 6L-1 1Z', c), s, s)
}
export function jewel(p, x, y, w, h, t = brass) {
  p.group(
    x,
    y,
    0,
    () => {
      p.p('M0 -6L5 -1L4 3L0 6L-5 1L-4 -3Z', t[0], ink, 1.25)
      p.p('M0 -5L4 -1L0 4L-4 0Z', t[2])
      p.p('M-4 0L0 -5L1 -1Z', t[4])
      p.p('M1 -1L4 -1L0 4Z', t[1])
      p.r(-1, -2, 2, 2, '#fff')
    },
    w / 5,
    h / 6,
  )
}
export function rivet(p, x, y, t = steel, r = 2) {
  p.e(x, y, r, r, t[1], ink, 1)
  p.r(x - r * 0.73, y - r * 0.8, r * 1.1, r, t[4])
}
export function cog(p, x, y, r, t = brass, n = 8) {
  p.group(
    x,
    y,
    0,
    () => {
      for (let j = 0; j < n; j++)
        p.group(0, 0, (Math.PI * 2 * j) / n, () => {
          p.r(-1.7, -10, 3.4, 4, ink)
          p.r(-1, -9, 2, 3, t[3])
        })
      p.e(0, 0, 7, 7, t[1], ink, 1.6)
      p.e(-0.6, -0.9, 6, 5.6, t[3])
      p.e(0, 0, 3.8, 3.8, ink)
      p.l('M-5 -4L-3 -5', t[4], 1.7)
    },
    r / 10,
    r / 10,
  )
}
function cuff(p, t, detail) {
  p.p('M-8 4L8 5L9 12L3 15L-9 12Z', t[0], ink, 2.3)
  p.p('M-8 7L8 8L8 11L3 13L-8 10Z', t[2])
  p.l('M-6 8L1 10L6 10', detail || t[4], 1.6)
}
function plate(p, t, id, side) {
  const trim = id === 'c' ? brass : id === 'php' ? brass : id === 'zig' ? tints.zig : steel
  cuff(p, trim)
  p.p('M-12 2L-11 -7L-6 -12H6L12 -6L11 3L7 9L-7 9Z', t[0], ink, 2.6)
  p.p('M-10 -5L-6 -11H6L11 -6L8 3L-6 6L-10 2Z', t[2])
  p.p('M-10 -5L-5 -11H6L9 -8L-4 -7L-9 -1Z', t[3])
  p.l('M-8 -7L-5 -10H0', t[4], 1.8)
  p.p('M-8 5L-6 -1L3 -4L10 -1L8 5L-3 8Z', t[1], ink, 1.5)
  p.l('M-6 1L2 -2L8 0', trim[3], 1.5)
  p.l('M-1 6L0 1 M4 5L5 1', t[0], 1.6)
  if (id === 'cpp' || id === 'php') jewel(p, -2, -4, 3.9, 5, id === 'cpp' ? tints.dart : tints.lua)
  if (id === 'c') {
    p.l('M-6 -5L-2 -7 M-2 -4L2 -6', gilt, 2)
    rivet(p, 7, -5, steel, 1.7)
  }
  if (id === 'zig') p.l('M-9 -3L-3 -7L-3 -4L4 -7', gilt, 2.2)
  if (id === 'bash') {
    p.p('M-8 -5L-4 -8H7L8 -4L-8 -2Z', ink)
    p.l('M-5 -5H1', aqua, 2)
    p.r(4, -7, 2, 2, fire[2])
  }
}
function claws(p, t, id) {
  cuff(p, brass)
  p.p('M-9 5Q-16 -6 -6 -10L-1 -9L2 -12L7 -9Q16 -7 9 4L3 10Z', t[0], ink, 2.3)
  p.p('M-10 2Q-11 -8 -7 -9L-1 -7L2 -10L8 -6L9 1L2 6Z', t[2])
  for (let i = 0; i < 3; i++) {
    p.group(-7 + i * 6, i === 1 ? -8 : -5, 0.23, () => {
      p.p('M-3 4L-3 -1L3 -6L2 4L-1 6Z', id === 'swift' ? brass[2] : bone, ink, 1.6)
      p.p('M-2 2L-2 -1L2 -4L0 2Z', id === 'swift' ? brass[4] : t[3])
    })
  }
  p.l('M-6 4L2 6L7 3', t[3], 1.7)
}
export function hand(p, s, t, id, x, y, angle, size, side) {
  let style = arms[id]
  const tint = id === 'kotlin' && side < 0 ? tints.elixir : id === 'r' ? night : t
  p.group(
    x,
    y,
    angle,
    () => {
      if (style === 'plate') return plate(p, tint, id, side)
      if (style === 'scale' || style === 'talon') return claws(p, t, id)
      if (style === 'gem' || style === 'petal' || style === 'rune') {
        if (id === 'julia') {
          for (let n = 0; n < 5; n++)
            p.group(0, 0, n * 1.256, () =>
              p.p('M-6 -3Q-8 -11 0 -13Q6 -10 5 -2Z', t[n % 2 ? 3 : 2], ink, 1.7),
            )
          p.e(0, 0, 6, 6, brass[2], ink, 1.5)
          p.e(-1, -1, 3.7, 3.7, brass[3])
          p.r(-3, -4, 3, 2, bone)
          return
        }
        if (style === 'gem') {
          if (id === 'elixir')
            p.p('M-6 5Q-14 2 -15 -8L-9 -4L-5 -15L-2 -10L6 -16L8 -5L13 -9L10 3Z', t[2], ink, 2)
          cuff(p, id === 'elixir' ? night : brass)
          p.p('M-12 -3L-7 -10L5 -12L12 -6L10 2L1 10L-9 6Z', t[0], ink, 2.5)
          p.p('M-11 -3L-6 -9L5 -10L10 -6L9 1L1 8L-7 5Z', t[1])
          p.p('M-10 -3L-4 -8L5 -10L2 -4L8 1L2 7Z', t[3])
          p.p('M-2 -4L6 -9L10 -5L7 0Z M-9 -1L1 6L-7 4Z', t[2])
          p.p('M-9 -4L-5 -9L1 -9L-4 -4Z', t[4])
          gleam(p, -4, -5, 0.57)
          return
        }
        glove(p, t, 0, 0, 0, 0.96)
        p.p('M-9 -1Q-2 -7 8 -3L7 5L1 7L-7 4Z', night[1], t[3], 1.6)
        if (id === 'lua') p.p('M2 -3Q-1 2 5 2Q1 7 -4 2Q-6 -2 2 -3Z', brass[3])
        else p.l('M-4 4L0 -3L4 4M-1 0L-3 -3', brass[3], 1.9)
        return
      }
      if (style === 'paw') {
        cuff(p, id === 'r' ? tints.ts : night, id === 'js' ? gilt : bone)
        p.p('M-10 4Q-14 -6 -7 -8L-3 -8Q2 -15 6 -9Q14 -9 11 1L8 7L2 10L-6 8Z', tint[0], ink, 2.4)
        p.p('M-10 1Q-12 -7 -6 -7L-3 -6Q2 -14 5 -7Q12 -7 9 1Q5 7 -3 5Z', tint[2])
        p.l('M-9 -3L-6 -5M-2 -6L1 -9L3 -8M7 -5L8 -5', tint[4], 2)
        p.l('M-4 -6L-4 -3 M5 -7L5 -4', tint[1], 1.7)
        p.p('M-4 3L0 -1L5 1L6 4L2 7L-2 6Z', id === 'js' ? night[1] : id === 'r' ? tints.ts[2] : bone)
        if (id === 'js') p.l('M1 0L-1 3H3L1 6', brass[3], 1.3)
        return
      }
      cuff(p, id === 'java' || id === 'moonbit' ? night : steel, id === 'moonbit' ? '#caff34' : bone)
      glove(p, t, 0, -1, 0, 1)
      if (style === 'wrap') {
        p.l('M-8 -1L5 -7M-6 3L8 -4M-2 5L9 0', id === 'dart' ? steel[3] : '#96d6ff', 1.6)
        if (id === 'dart') p.p('M-7 4L2 -7L5 3Z', '#19f4eb', ink, 1.3)
      } else {
        p.l('M-7 7L6 8', ink, 1.5)
        p.l('M-6 9L4 10', id === 'moonbit' ? '#caff32' : bone, 1.9)
        if (id === 'go') p.l('M-5 1L-1 -3L2 0L6 -4', bone, 2)
        if (id === 'java') p.p('M-6 0L-5 -4L2 -2L1 2Z', bone)
        if (id === 'moonbit') gleam(p, -5, -4, 0.68)
      }
    },
    size,
    size,
  )
}
export function shoe(p, t, id, x, y, tilt, side) {
  const mech = ['c', 'cpp', 'bash', 'php', 'haskell'].includes(id)
  const inner = id === 'moonbit' || id === 'zig' || id === 'go' || id === 'js' || id === 'kotlin'
  if (mech) {
    const edge = id === 'bash' ? aqua : id === 'c' || id === 'php' ? gilt : t[4]
    p.group(
      x,
      y,
      tilt,
      () => {
        p.p('M-9 2V-11L-6 -14H5L8 -9L14 -5L15 0L11 3H-7Z', t[0], ink, 2.3)
        p.p('M-8 -3V-10L-5 -12H5L6 -7L13 -5L12 -2Z', t[2])
        p.p('M-6 -3L2 -8L11 -6L13 -3Z', t[3])
        p.l('M-8 -1H13', ink, 1.8)
        p.l('M-7 -9H3', edge, 1.8)
        p.r(-1, 0, 4, 2, t[1])
      },
      side,
      1,
    )
  } else {
    boot(p, t, x, y, tilt, side)
    const accent = {
      go: '#ecffff',
      js: '#ffdb2c',
      zig: brass[3],
      kotlin: bone,
      moonbit: '#d5ff39',
      swift: brass[3],
    }[id]
    p.group(
      x,
      y,
      tilt,
      () => {
        if (inner) {
          p.l('M-6 -1H10', accent, 2)
          p.p('M-6 -10L3 -8L-2 -5L-8 -6Z', night[1])
          p.l('M-3 -9L1 -8M-3 -6L1 -5', bone, 1.25)
          if (id === 'go' || id === 'moonbit')
            p.p('M-7 -7L-16 -11L-13 -6L-16 -5L-8 -3Z', id === 'go' ? bone : accent, ink, 1.3)
        } else if (['swift', 'cs', 'scala', 'dart', 'julia'].includes(id)) {
          p.l('M2 -2L3 -5 M7 -2L7 -4', accent || bone, 1.7)
        } else p.l('M-6 -1H10', id === 'lua' || id === 'ocaml' ? gilt : t[3], 1.5)
      },
      side,
      1,
    )
  }
}
