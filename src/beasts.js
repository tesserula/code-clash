import { black as ink, bone, tints, joint, glove, boot } from './art-kit.js'
import { cobraHood, cobraCrown, scales, snakePendant } from './signatures.js'
import { hand, shoe } from './armory.js'
import { silhouette, costume, facewear } from './outfits.js'

const gold = ['#aa4916', '#dd760d', '#ffbb22', '#ffdf54', '#ffffbe']
const midnight = ['#11132a', '#262037', '#393349', '#524765', '#9890ae']
const blush = '#ff767b'
const jade = '#52ffca'
const ember = ['#91112e', '#c91b31', '#fa352a', '#ff7837', '#ffe194']

function eye(p, s, x, y, sz = 1, dir = 1, kind = 'fighter', col = bone) {
  p.group(
    x,
    y,
    0,
    () => {
      if (s.dead) p.l('M-4 -4L4 4 M4 -4L-4 4', ink, 2.6)
      else if (s.blink || s.victory) p.l('M-5 1Q0 -6 5 1', ink, 2.4)
      else if (s.hurt) {
        p.e(0, 0, 6.5, 7, bone, ink, 2)
        p.e(0, 0, 2, 3, ink)
      } else if (kind === 'dot') {
        p.e(0, 0, 3.5, 5.5, ink)
        p.r(0, -4, 2, 2, 'white')
      } else if (kind === 'arc') {
        p.p('M-6 -4L6 -1L4 4Q-6 7 -6 -4Z', col, ink, 2.3)
      } else if (kind === 'round') {
        p.e(0, 0, 8.5, 9.5, col, ink, 2.2)
        p.e(2 * dir, 0, 4, 5.6, ink)
        p.r(2 * dir - 2, -4, 2.5, 3, 'white')
      } else {
        p.p('M-7 -6L6 -2L6 2Q4 8 -3 5Q-7 3 -7 -6Z', col, ink, 2.2)
        p.e(dir * 1.5, 0.5, 2.6, 4.3, ink)
        p.r(dir * 1.5, -2, 1.7, 1.6, '#fff')
        p.l('M-8 -7L6 -2', ink, 2.6)
      }
    },
    dir * sz,
    sz,
  )
}
function eyes(p, s, x, y, w, sz = 1, kind, col) {
  eye(p, s, x - w, y, sz, 1, kind, col)
  eye(p, s, x + w, y - 0.4, sz * 0.94, -1, kind, col)
}
function grin(p, s, x, y, sz = 1) {
  p.group(
    x,
    y,
    0,
    () => {
      if (s.hurt) p.e(0, 0, 4, 4, ink)
      else if (s.hit || s.victory) {
        p.p('M-7 -3L7 -4Q7 4 0 5Q-7 4 -7 -3Z', ink, ink, 1)
        p.p('M-4 2Q0 -1 4 2L2 4H-2Z', '#ff5978')
        p.p('M-4 -2H0L-2 1Z', bone)
      } else p.l('M-6 -1Q0 4 6 -2', ink, 2)
    },
    sz,
    sz,
  )
}
function ear(p, t, x, y, sz = 1) {
  p.e(x, y, 7 * sz, 8 * sz, t[1], ink, 2.5)
  p.e(x, y, 4.5 * sz, 5 * sz, blush)
}
function head(p, t, w = 24, h = 20) {
  p.e(0, 0, w, h, t[0], ink, 2.8)
  p.e(0, -2, w - 1.3, h - 3.5, t[2])
  p.e(-5, -h * 0.69, w * 0.51, h * 0.16, t[3], null, 0, -0.23)
  p.l(`M${-w * 0.74} ${-h * 0.5}l4 -4`, t[4], 2)
}
function scarf(p, s, t) {
  p.group(-8, 0, s.wave * 0.09, () => {
    p.p('M0 0Q-22 -17 -42 -5L-48 0L-36 -1L-41 7Q-24 -2 -5 10Z', t[0], ink, 2.4)
    p.p('M-1 1Q-27 -16 -44 -2Q-20 -6 -5 7Z', t[2])
    p.p('M-10 0Q-32 -7 -37 2L-28 0Z', t[3])
  })
}
function diamond(p, x, y, w, h, c, k) {
  p.p(`M${x} ${y - h}l${w} ${h}l-${w} ${h}l-${w} -${h}Z`, c, k, 1.5)
}
function addBack(p, s, t, id) {
  if (id === 'cpp') {
    p.group(0, -12, 0.12 * s.wave, () => {
      p.p('M0 -5Q-34 -9 -53 2L-46 5L-56 14L-44 14L-47 19L-8 17Z', t[0], ink, 2.6)
      p.p('M-7 -4Q-30 -6 -49 2L-39 2L-49 11L-26 7Z', t[1])
      p.p('M-18 -2L-49 2L-42 2Z', t[3])
    })
  } else if (id === 'js') {
    p.group(-10, 8, s.wave * 0.08, () => {
      p.p('M1 4L-25 6L-19 -9L-34 -6L-43 -30L-19 -16L-27 -15L-2 -23L-10 -6L2 -9Z', t[1], ink, 3)
      p.p('M-2 0L-22 4L-16 -11L-33 -8L-39 -26L-22 -17L-30 -13L-5 -20L-14 -3L-2 -7Z', t[2])
      p.p('M-38 -25L-24 -17L-34 -20Z', t[4])
    })
  } else if (id === 'ruby' || id === 'scala') {
    for (let d of [-1, 1])
      p.group(
        0,
        -7,
        0.28 * s.wave,
        () => {
          p.p('M10 13Q13 -19 50 -30Q42 -18 52 2Q37 -6 35 7Q24 -3 19 13Z', t[0], ink, 2.6)
          p.p('M14 7Q19 -14 46 -26L34 -17L36 0L33 -12L20 5Z', t[2])
          p.l('M19 -4L31 -16L41 -22', t[3], 2)
        },
        d,
        1,
      )
  } else if (id === 'swift' || id === 'kotlin' || id === 'r' || id === 'cs') {
    p.group(-11, 7, s.wave * 0.12, () => {
      p.p('M-1 7Q-47 19 -46 -23Q-33 -12 -26 -15Q-6 -18 -1 7Z', t[0], ink, 2.7)
      p.p('M-6 4Q-41 14 -44 -19Q-33 -10 -26 -14Q-12 -16 -6 4Z', t[2])
      p.p('M-44 -19L-26 -13L-32 -10L-23 -8L-37 -4Z', id === 'cs' ? gold[2] : bone)
      if (id === 'r') p.l('M-31 -11L-27 2 M-20 -9L-15 3', midnight[1], 6)
      if (id === 'kotlin') p.p('M-10 -5L-15 4L-34 0L-22 -8Z', '#a05cff')
    })
  } else if (id === 'zig') {
    p.group(0, 0, s.wave * 0.25, () => {
      p.e(-23, -15, 13, 25, '#96def5', ink, 2.6, -0.9)
      p.e(-27, -15, 7, 16, '#e7fffa', null, 1, -0.9)
      p.e(-33, 0, 14, 9, '#86aced', ink, 2.6, -0.35)
    })
    p.p('M-10 1L-42 12L-12 13Z', midnight[1], ink, 2)
  }
  const cloth = {
    java: ember,
    go: gold,
    ts: tints.ts,
    dart: ember,
    lua: tints.lua,
    haskell: midnight,
    ocaml: ember,
  }[id]
  if (cloth) p.group(0, -11, 0, () => scarf(p, s, cloth))
}

function torso(p, s, t, id, scale) {
  const suit =
    {
      js: midnight,
      ts: tints.ts,
      cpp: tints.cpp,
      java: midnight,
      lua: tints.lua,
      dart: midnight,
      zig: midnight,
      bash: tints.bash,
    }[id] || t
  p.group(
    0,
    0,
    s.tilt + 0.11,
    () => {
      p.p('M-16 8Q-20 -18 1 -18Q20 -17 17 8L11 14Q-3 20 -16 8Z', suit[0], ink, 2.7)
      p.p('M-15 6Q-18 -15 2 -16Q19 -13 15 7Q9 16 -15 6Z', suit[2])
      p.e(-11, -2, 3, 7, suit[3])
      if (id === 'cpp' || id === 'c' || id === 'bash') {
        p.p('M-15 -6L3 -2L17 -7L14 5L3 11L-12 5Z', suit[1], ink, 2)
        diamond(p, 3, 3, 6, 5, id === 'c' ? gold[2] : jade, ink)
      } else if (id === 'js' || id === 'ts') {
        p.r(-5, -6, 16, 14, id === 'js' ? gold[2] : '#f3fdff')
        const color = id === 'js' ? ink : t[1]
        p.group(
          s.flipped ? 6 : 0,
          0,
          0,
          () => {
            p.l(id === 'js' ? 'M1 -3L1 4H-2V2' : 'M-3 -3H1 M-1 -3V4', color, 1.8)
            p.l('M8 -3H4V0H8V4H4', color, 1.8)
          },
          s.flipped ? -1 : 1,
          1,
        )
      } else if (id === 'zig') {
        p.l('M-10 -2Q4 3 15 -1M-8 6Q3 11 12 7', t[2], 4.2)
      } else if (id === 'java' || id === 'dart' || id === 'ocaml') {
        p.l('M-14 -9Q2 0 16 -8', ember[0], 8)
        p.l('M-13 -10Q3 -3 16 -9', ember[2], 5)
        p.l('M-5 9L12 9', gold[2], 4)
      } else {
        p.e(4, 1, 9, 10, id === 'lua' ? t[0] : bone)
        if (id === 'go') p.p('M-16 -11Q0 0 16 -10L10 -2L-4 1Z', gold[2], ink, 1.5)
        if (id === 'ruby' || id === 'lua' || id === 'elixir')
          diamond(p, 3, 1, 6, 8, id === 'ruby' ? t[2] : gold[2], ink)
      }
      costume(p, s, t, id)
    },
    scale,
    1,
  )
}

function python(p, s, t) {
  const top = -54 + s.breath + s.y
  const x = s.x + 6 + s.wave * 1.5
  p.group(-18, -11, s.wave * 0.15, () => {
    p.p('M2 9Q-43 14 -38 -17L-29 -6L-34 -27Q-16 -20 -17 -6L0 -10Z', gold[2], ink, 2.5)
    p.l('M-25 -13L-22 -7', gold[1], 3)
  })
  p.e(-6, -11, 39, 11, t[0], ink, 2.5)
  p.e(-4, -12, 37, 8, t[2])
  p.p('M-30 -12L-18 -14L-22 -5L-34 -6Z M11 -15L23 -13L19 -5L8 -5Z', gold[2])
  p.e(-1, -21, 29, 10, gold[1], ink, 2.5)
  p.e(-1, -22, 27, 7, gold[2])
  p.l('M-18 -23L-15 -17 M7 -25L10 -15', gold[3], 4)
  scales(p, s, t, x, top)
  const neck = `M-5 -22Q${x - 26} -38 ${x} ${top + 2}`
  joint(p, neck, t, 21)
  p.l(`M2 -23Q${x - 16} -35 ${x + 6} ${top + 2}`, gold[3], 10)
  snakePendant(p, x, top, s, t)
  p.group(x, top, s.tilt, () => {
    cobraHood(p, s, t)
    p.p('M-15 19Q-45 -3 -27 -19Q-19 -27 -6 -17L-9 16Z', gold[1], ink, 2.4)
    p.p('M-18 15Q-41 -6 -25 -18Q-15 -23 -10 -13Z', gold[2])
    p.l('M-24 -14L-20 -3 M-29 -5L-23 2', t[2], 3)
    head(p, t, 24, 19)
    cobraCrown(p, s, t)
    p.p('M-15 6Q7 0 22 2Q34 5 24 14Q6 24 -11 15Z', gold[2], ink, 2.4)
    p.p('M-11 7Q4 3 24 4L26 7Q10 11 -9 10Z', gold[3])
    eyes(p, s, 6, -4, 10, 1)
    p.r(20, 5, 2, 2, ink)
    p.r(14, 6, 2, 2, ink)
    p.l('M-6 10Q8 14 24 9', ink, 1.8)
    p.p('M2 12L8 12L6 19Z M17 11L21 10L19 16Z', bone, ink, 1.1)
    if (s.hit || s.wave < -0.4) p.l('M12 13Q26 24 36 14L42 18 M36 14L40 10', blush, 2)
  })
  if (s.hit || s.guard) {
    const dist = s.guard ? 22 : 30 + s.reach
    joint(p, `M12 -18Q${dist} -11 ${dist} -33`, t, 11)
    glove(p, gold, dist, -33 - s.up, 0.8, 1.15)
  }
}

function goHead(p, s, t) {
  ear(p, t, -19, -19)
  ear(p, t, 20, -20)
  head(p, t, 26, 24)
  p.p('M-25 0Q-22 -16 -17 -18L-15 -5Z', t[3])
  eyes(p, s, 3, -6, 10.2, 1.18, 'round')
  p.e(-16, 8, 4, 1.8, '#ef8793')
  p.e(20, 7, 3, 1.8, '#ef8793')
  p.p('M-1 9L10 9L9 20H0Z', bone, ink, 1.9)
  p.l('M5 12V19', '#c2aeb3', 1.1)
  p.e(4, 8, 11, 6.2, '#ffda9b', ink, 1.9)
  p.e(5, 4, 5.4, 3.5, ink)
  p.r(4, 2, 3, 1, '#63798b')
}
function jsHead(p, s, t) {
  p.p('M-24 -2L-26 -26L-10 -18L9 -18L23 -27L24 -4L27 1L24 14L18 20H-18L-25 14L-25 4Z', t[1], ink, 2.9)
  p.p('M-23 -1L-24 -23L-10 -17L10 -17L22 -24L22 -2L24 3L22 12L14 16H-17L-23 11Z', t[2])
  p.p('M-22 -18L-14 -14L-21 -10Z M20 -20L15 -14L20 -11Z', t[0])
  p.p('M-4 -17H6L0 -11H5L-3 -6L-1 -10H-5Z', t[1])
  p.l('M-19 -6L-19 1', t[4], 2.8)
  eyes(p, s, 3, 1, 10, 0.91)
  p.p('M1 6H6L4 9Z', ink)
  p.l('M-4 10Q0 14 4 9Q9 13 12 9', ink, 1.8)
  p.l('M-19 6L-29 4 M-19 10L-28 12 M21 6L29 4 M21 10L28 12', ink, 1.8)
}
function knight(p, s, t) {
  p.p('M-9 -17Q-23 -37 -44 -15Q-41 -38 -24 -37Q-10 -37 -3 -22Z', ember[1], ink, 2.6)
  p.p('M-39 -25Q-21 -40 -10 -25Q-25 -47 -39 -25Z', ember[3])
  p.p('M-28 11L-26 -10L-18 -20L0 -27L17 -20L27 -10L29 14L8 23L-11 21Z', t[0], ink, 3)
  p.p('M-25 4L-24 -10L-15 -20L0 -25L17 -18L25 -9L26 8L6 20Z', t[2])
  p.p('M-22 -5L-20 -12L-1 -23L-6 -14Z M4 -22L18 -15L22 -9L6 -13Z', t[3])
  p.p('M-18 -5L5 0L27 -7L25 9L5 16L-17 9Z', midnight[0], ink, 2.6)
  eyes(p, s, 6, 6, 9, 0.89, 'arc', jade)
  p.p('M-9 13L6 10L19 13L7 22L-7 19Z', t[1], ink, 1.6)
  p.l('M1 15V19M6 14V19M11 15V17', t[3], 1.7)
  p.p('M-11 -23L-7 -28L6 -27L12 -23L7 -5L0 0Z', t[1], ink, 2.4)
  p.l('M-2 -23L1 -10', t[3], 4)
  p.p('M-29 4L-26 -9L-16 -5L-14 15L-26 19Z', t[1], ink, 2)
  p.l('M-25 6H-17M-21 2V10', bone, 2)
  p.l('M-1 -14H7 M3 -18V-10 M10 -13H18 M14 -17V-9', bone, 2)
}
function coffee(p, s, t) {
  p.group(0, -22, s.wave * 0.12, () => {
    p.p('M-8 4C-33 -14 5 -11 -5 -28C15 -13 -14 -12 -8 4', ember[2], ink, 1.6)
    p.p('M5 3C-5 -9 16 -9 9 -22C29 -7 6 -12 5 3', ember[3], ink, 1.6)
  })
  joint(p, 'M-20 -6Q-41 -16 -36 2Q-32 11 -20 9', t, 6)
  p.p('M-25 -15L27 -15Q27 17 10 22H-9Q-24 18 -25 -15', t[1], ink, 2.8)
  p.p('M-23 -13L25 -13Q25 14 9 18H-6Q-18 17 -23 -13Z', t[2])
  p.l('M-18 -6L-15 5', bone, 3.5)
  p.e(1, -15, 26, 7.8, bone, ink, 2.5)
  p.e(1, -14, 21.5, 4.7, '#692821')
  p.l('M-11 -14Q-5 -17 6 -15', '#c37b3a', 2)
  eyes(p, s, 4, 1, 10, 0.85)
  grin(p, s, 5, 10, 0.85)
}
function owl(p, s, t) {
  p.p('M-29 -25L-10 -19L0 -22L13 -19L27 -26L24 -9Q33 11 19 20L-15 21Q-31 11 -25 -9Z', t[0], ink, 2.7)
  p.p('M-25 -21L-11 -17L0 -20L13 -17L24 -22L22 -8Q28 10 16 17L-14 18Q-27 9 -23 -8Z', t[2])
  p.p('M-21 -5L2 1L24 -7L21 11L6 20L-6 18L-20 9Z', bone)
  p.e(-8, 1, 12.5, 12, t[0], ink, 1.8)
  p.e(15, 1, 11.7, 11.5, t[0], ink, 1.8)
  eyes(p, s, 4, 1, 11.6, 0.92, 'round', '#8ce8ff')
  p.l('M-23 -14L2 -6L25 -14', t[4], 3)
  p.p('M-2 9L4 5L9 8L4 15Z', gold[2], ink, 2)
  p.l('M-5 -14H6M1 -14V-9', bone, 2)
}

const heads = { go: goHead, js: jsHead, cpp: knight, java: coffee, ts: owl }

export function beast(p, s, t, id) {
  if (id === 'python') return python(p, s, t)
  const floating = ['ruby', 'zig', 'elixir', 'julia'].includes(id)
  const big = ['cpp', 'php', 'c', 'haskell', 'bash'].includes(id)
  const torsoY = -26 + s.breath + s.y - (floating ? 6 + s.wave * 2 : 0)
  const hip = s.x * 0.54 - 3
  const gloveTint =
    { go: gold, java: ember, cpp: tints.cpp, dart: midnight, ocaml: ember, bash: midnight, zig: midnight }[
      id
    ] || t
  const bootTint =
    { java: ember, js: midnight, ts: midnight, ocaml: midnight, go: gold, dart: midnight }[id] || t
  p.group(hip, torsoY, 0, () => {
    addBack(p, s, t, id)
    silhouette(p, s, t, id)
  })
  if (id !== 'elixir')
    for (let d of [-1, 1]) {
      const x = (big ? 19 : 16) * d - s.step * d + (id === 'swift' ? 3 : 0)
      const fx = s.air && s.hit && d > 0 ? 51 : x
      const fy =
        s.air && s.hit && d > 0
          ? -33
          : -4 - Math.max(0, s.step * d) - (s.air ? (d < 0 ? 13 : 6) : 0) - (floating ? 5 : 0)
      joint(p, `M${hip + d * 6} ${torsoY + 6}L${fx} ${fy - 5}`, t, big ? 12 : 9)
      shoe(p, bootTint, id, fx, fy, s.air ? -0.6 : 0, d)
    }
  const reach = (big ? 35 : 32) + s.x * 0.6 + s.reach
  const frontX = s.guard ? 22 : reach
  const frontY = torsoY - (s.guard ? 16 : 6) - s.up + s.wave
  joint(
    p,
    `M${hip + 10} ${torsoY - 3}L${frontX - 8} ${s.hit ? frontY : torsoY + 5}L${frontX} ${frontY}`,
    t,
    big ? 11 : 8,
  )
  p.group(hip, torsoY, 0, () => torso(p, s, t, id, big ? 1.24 : 1))
  p.group(s.x, torsoY - 24 + (id === 'java' ? 3 : 0), s.tilt, () => {
    heads[id](p, s, t, id)
    facewear(p, s, t, id)
  })
  if (id === 'cpp' || id === 'c') {
    p.p(`M${hip - 31} ${torsoY - 4}l7 -9h11l8 6l-3 7h-22Z`, t[1], ink, 2)
    p.r(hip - 24, torsoY - 11, 9, 3, t[3])
  }
  let lx = s.guard ? -5 : hip - 20 - s.back,
    ly = torsoY - 2 - s.wave * 1.6 - s.back - (s.guard ? 14 : 0)
  joint(p, `M${hip - 10} ${torsoY}L${hip - 16} ${torsoY + 6}L${lx} ${ly}`, t, 9)
  hand(p, s, gloveTint, id, lx, ly, s.guard ? 0.45 : -0.18, big ? 1.13 : 1, -1)
  hand(p, s, gloveTint, id, frontX, frontY, s.hit ? 1.2 : 0.3, (big ? 1.15 : 1.02) * (s.hit ? 1.2 : 1), 1)
}

function rhino(p, s, t) {
  ear(p, t, -20, -16)
  ear(p, t, 12, -18)
  head(p, t, 27, 22)
  p.p('M-25 -9L-8 -20L13 -21L23 -12L17 -14L-6 -12Z', t[3])
  p.l('M-20 -6L-14 -3L-14 6L-20 8', t[0], 2.4)
  eyes(p, s, 3, -3, 10, 1)
  p.p('M-8 7Q-7 1 7 2L23 2Q36 2 34 13Q32 21 20 21H2Q-12 20 -8 7Z', t[1], ink, 2.3)
  p.p('M-6 7Q2 0 25 4Q33 6 32 11Q10 16 -6 11Z', t[2])
  p.p('M16 4Q26 -6 29 -19Q39 -6 32 6L24 8Z', bone, ink, 2.5)
  p.p('M26 6Q33 -3 30 -15Q36 -5 31 5Z', gold[2])
  p.e(3, 8, 2, 3, t[0])
  p.e(11, 7, 2, 3, t[0])
  p.l('M3 15Q12 18 23 14', ink, 1.7)
  p.l(s.flipped ? 'M-7 -18H1V-11H-7' : 'M1 -18H-7V-11H1', bone, 2.4)
}
function dragon(p, s, t, id) {
  for (const d of [-1, 1])
    p.group(
      0,
      0,
      0,
      () => {
        p.p('M12 -11Q23 -22 26 -31Q32 -18 20 -6Z', gold[2], ink, 2.5)
        p.p('M16 -10L36 -14L30 -3L19 6Z', t[1], ink, 2.6)
        p.p('M20 -7L32 -11L26 -4Z', t[3])
      },
      d,
      1,
    )
  head(p, t, 23, 21)
  for (let i = 0; i < 3; i++) {
    p.group(-13 + i * 8, -17 - 3 * (i % 2), -0.25, () => p.p('M-4 1L-2 -9L6 0Z', t[3], ink, 1.7))
  }
  eyes(p, s, 3, -1, 10, 0.95, 'fighter', gold[4])
  p.e(8, 11, 15, 8, gold[3], ink, 2.2)
  p.r(5, 6, 2, 3, t[0])
  p.r(14, 6, 2, 3, t[0])
  p.l('M-5 12Q7 17 20 12', ink, 2)
  p.p('M-4 13L2 15L-1 20Z M14 15L20 12L18 19Z', bone, ink, 1.1)
  if (id === 'cs') p.l('M-8 -14H6M-8 -9H6 M-3 -17L-5 -6 M3 -17L1 -6', bone, 1.7)
  else p.l('M-8 -14L5 -17M-8 -10L6 -13M-7 -6L6 -9', bone, 1.8)
}
function bird(p, s, t) {
  p.p(
    'M-20 8Q-24 -1 -37 -7L-25 -9L-39 -21L-22 -17L-28 -30L-2 -21Q13 -23 22 -10Q31 3 13 18Q-6 25 -20 8Z',
    t[0],
    ink,
    2.8,
  )
  p.p('M-19 5L-31 -6L-19 -6L-34 -18L-14 -13L-24 -26L-2 -18Q15 -22 22 -5Q23 8 11 16Q-8 21 -19 5Z', t[2])
  p.p('M-20 -24L-3 -17L9 -18L14 -14L-3 -14Z', t[3])
  p.p('M-24 -10L-2 1L11 1L22 -6L20 7L12 16L-6 17L-20 5L-10 5Z', bone)
  eyes(p, s, 6, -3, 10, 0.88)
  p.p('M2 5L10 2L26 8L14 14L7 13Z', gold[2], ink, 2.1)
  p.l('M6 9L22 9', t[0], 1.3)
}
function fox(p, s, t) {
  p.p('M-24 0L-31 -25L-11 -17L8 -19L21 -30L24 -2L27 8L22 9L23 14L2 22L-21 15L-27 6L-23 6Z', t[0], ink, 2.7)
  p.p('M-22 3L-29 -23L-11 -16L9 -17L20 -27L22 -2L25 7L17 7L20 12L-1 20L-23 9L-17 6Z', t[2])
  p.p('M-28 -22L-14 -15L-21 -5Z M18 -22L14 -15L20 -8Z', '#7936c6')
  p.p('M-16 -6L-10 -16L9 -17L-3 2Z', '#a357ff')
  p.p('M-22 -2L0 6L6 4L23 -2L22 6L12 11L3 19L-16 12Z', bone)
  p.p('M-12 -14L3 -13L-5 -2Z', t[3])
  eyes(p, s, 3, 1, 10, 0.88, 'arc', '#ffce12')
  p.p('M-1 8L10 7L5 13Z', ink, ink, 1.4)
  p.l('M5 12L2 15L-1 13', ink, 1.5)
}
function elephant(p, s, t) {
  for (let d of [-1, 1])
    p.group(
      0,
      0,
      0.05 * s.wave,
      () => {
        p.e(23, -2, 17, 22, t[1], ink, 2.6)
        p.e(25, -2, 11, 16, '#ee95bc')
        p.e(24, -2, 7, 13, '#c17bc1')
      },
      d,
      1,
    )
  head(p, t, 25, 23)
  p.p('M-11 11Q-15 16 -21 15Q-14 24 -5 18Z M15 11Q21 16 27 11Q25 22 14 19Z', bone, ink, 2)
  eyes(p, s, 4, -2, 10, 1.02)
  p.group(3, 6, s.wave * 0.08, () => {
    p.p('M-6 2Q-4 24 17 20Q31 18 28 9L19 8Q14 17 7 3Q7 -5 -6 2Z', t[1], ink, 2.4)
    p.p('M-4 1Q3 18 19 15Q27 15 27 10L20 10Q10 17 6 2Z', t[2])
    p.e(24, 9, 5, 3.2, t[3], ink, 1.7)
    p.l('M-1 7L5 5 M3 12L8 9', t[0], 1.6)
  })
  p.l('M-9 -16L-1 -19L6 -18', t[4], 2.2)
}
function bat(p, s, t) {
  p.p('M-23 6L-27 -24L-10 -17L8 -17L26 -27L24 7L10 19L-9 19Z', t[0], ink, 2.6)
  p.p('M-21 5L-25 -21L-9 -14L9 -15L24 -24L21 4L7 17L-12 15Z', t[2])
  p.p('M-24 -18L-14 -13L-20 -7Z M22 -19L14 -13L20 -6Z', t[0])
  p.p('M-21 -4Q-14 -11 0 -5Q15 -12 23 -4L20 6L6 17L-9 14Z', '#421c3f')
  eyes(p, s, 3, 1, 10, 0.93, 'arc', '#fff193')
  p.p('M-10 -15L-6 -22L6 -22L12 -15L1 -8Z', t[3], ink, 1.8)
  p.p('M-8 -15L-5 -20H4L-2 -15Z', bone)
  p.p('M1 -9L4 -15L10 -15Z', t[0])
  p.p('M-7 8L12 7L9 16L6 11L0 11L-3 16Z', bone)
}
function catMage(p, s, t) {
  head(p, midnight, 23, 20)
  p.p('M-22 -7L-24 -22L-9 -12Z M12 -12L22 -23L22 -6Z', t[1], ink, 2.3)
  eyes(p, s, 4, 3, 10, 1, 'arc', gold[3])
  p.l('M0 11L5 13L10 10 M-18 6L-27 4 M-17 10L-25 13 M20 9L26 12', bone, 1.4)
  p.p('M-31 -11L-19 -16L-11 -30L-19 -37L2 -35L18 -16L30 -11L29 -7L-4 -5L-34 -8Z', t[0], ink, 2.7)
  p.p('M-17 -16L-8 -29L-15 -35L2 -33L16 -15Z', t[2])
  p.p('M-29 -11L-18 -14L18 -13L27 -10L-2 -7Z', t[3])
  p.p('M3 -29Q-3 -19 10 -21Q8 -15 1 -16Q-9 -20 3 -29Z', gold[3])
  p.r(-9, -24, 2, 2, bone)
}
function bee(p, s, t) {
  for (let d of [-1, 1])
    p.group(
      0,
      0,
      s.wave * 0.07,
      () => {
        p.l('M8 -16Q10 -29 21 -28', ink, 2.8)
        p.e(22, -28, 4, 4, gold[2], ink, 2.1)
      },
      d,
      1,
    )
  head(p, t)
  p.p('M-23 -5Q-22 -21 -3 -20L-9 -6Z M3 -20Q20 -18 23 -8L14 -6Z', midnight[1])
  p.p('M-13 -17L7 -21L1 -14L12 -16L-3 -6L0 -12L-10 -11Z', gold[4])
  p.p('M-20 -4L4 -6L25 -6L24 6L8 9L-15 8Z', midnight[1], ink, 2.7)
  eyes(p, s, 4, 1, 10, 0.9, 'arc', jade)
  grin(p, s, 4, 12, 0.82)
}
Object.assign(heads, {
  c: rhino,
  cs: dragon,
  swift: bird,
  kotlin: fox,
  php: elephant,
  ruby: bat,
  lua: catMage,
  zig: bee,
})
function frog(p, s, t) {
  head(p, t, 25, 18)
  p.e(-12, -12, 12, 12, t[3], ink, 2.6)
  p.e(14, -13, 11, 11, t[3], ink, 2.6)
  p.p('M-22 -9L0 -1L21 -9L22 2H-22Z', t[2])
  p.p('M-23 -12L-2 -7L26 -12L26 -1L-2 3L-24 0Z', midnight[1], ink, 2.2)
  eyes(p, s, 2, -7, 13, 0.86, 'arc', bone)
  p.p('M-22 6L-10 2L9 3L23 4L17 13L2 16L-14 13Z', t[4])
  p.l('M-11 7Q2 12 16 5', ink, 2.1)
  p.r(0, 2, 2, 2, t[0])
  p.r(6, 2, 2, 2, t[0])
  p.p('M-24 -4L-36 -17L-21 -11Z M-25 -3L-43 -8L-34 -1Z', ember[2], ink, 1.6)
}
function fire(p, s, t) {
  p.group(0, 0, s.wave * 0.04, () => {
    p.p(
      'M-21 -15Q-21 -7 -15 -10Q-11 -32 8 -38Q1 -18 14 -12Q23 -7 21 -24Q38 7 19 17Q3 27 -14 19Q-31 13 -21 -15Z',
      t[0],
      ink,
      2.9,
    )
    p.p(
      'M-20 -9Q-15 -1 -10 -18Q-7 -25 4 -33Q0 -16 12 -10Q19 -4 22 -15Q31 6 16 15Q0 22 -13 14Q-25 9 -20 -9Z',
      t[2],
    )
    p.p('M-15 9Q-10 -11 5 -14Q-4 -2 12 -6Q24 -1 19 9Q8 21 -15 9Z', t[3])
    p.p('M-17 -2Q0 2 22 -4L20 8Q2 16 -14 8Z', midnight[0])
    p.p('M-3 -19L2 -28L-1 -15Z', t[4])
    eyes(p, s, 4, 4, 10, 0.82, 'arc', jade)
  })
}
function ram(p, s, t) {
  for (let d of [-1, 1])
    p.group(
      0,
      0,
      0,
      () => {
        p.e(22, -2, 16, 19, t[1], ink, 2.4)
        p.l('M18 -12C36 -20 40 16 22 10C13 7 23 -6 26 4', gold[2], 5)
        p.p('M14 -13L33 -27L29 -14Z', t[4], ink, 2.2)
      },
      d,
      1,
    )
  head(p, t, 21, 20)
  for (let i = -1; i <= 1; i++) {
    p.e(i * 11, -14 - (i === 0 ? 4 : 0), 10, 8, bone, ink, 2)
  }
  p.e(0, -11, 19, 6, bone)
  p.e(3, 12, 13, 8, bone, ink, 1.8)
  p.l('M1 9L4 11L8 9', ink, 1.8)
  grin(p, s, 5, 15, 0.75)
  eyes(p, s, 3, 0, 10, 0.85)
  p.l(s.flipped ? 'M6 -21L-4 -10 M2 -16L8 -9' : 'M-6 -21L4 -10 M-2 -16L-8 -9', t[1], 2.3)
}
function raccoon(p, s, t) {
  ear(p, t, -17, -16)
  ear(p, t, 17, -17)
  p.p('M-24 -4Q-14 -24 8 -18Q24 -14 25 1L31 7L24 8L27 12Q4 24 -20 13L-26 8L-23 6L-31 6Z', t[2], ink, 2.7)
  p.p('M-24 5Q-12 -8 0 0L5 8L12 1L26 5L16 13L-10 14Z', bone)
  p.p('M-24 -1L-14 -7L2 -4L7 -3L20 -9L26 1L21 9L14 10L4 5L-13 10L-21 8Z', t[0])
  eyes(p, s, 3, 0, 11, 0.8, 'arc', bone)
  p.e(4, 8, 4, 2.5, ink)
  grin(p, s, 4, 12, 0.62)
  p.group(0, 0, 0, () => p.l('M-5 -9L-5 -16L2 -15L2 -12L-4 -12L3 -9', '#356ff4', 2), s.flipped ? -1 : 1, 1)
}
function flower(p, s, t) {
  for (let i = 0; i < 8; i++) {
    const a = (i * Math.PI) / 4 + s.wave * 0.08
    p.group(0, 0, a, () => {
      p.p('M-5 -8Q-19 -24 0 -31Q18 -26 5 -8Z', i % 2 ? t[2] : t[3], ink, 2.3)
      p.l('M0 -25L0 -16', t[1], 1.7)
    })
  }
  head(p, gold, 21, 19)
  eyes(p, s, 2, 1, 9, 1, 'dot')
  p.e(-15, 6, 3, 1.8, blush)
  p.e(17, 6, 3, 1.8, blush)
  grin(p, s, 3, 10)
  for (const [x, y, col] of [
    [1, -21, '#92ed53'],
    [-6, -13, '#ff4161'],
    [8, -13, '#af72ee'],
  ]) {
    p.e(x, y, 5, 5, col, ink, 1.5)
    p.r(x - 2, y - 3, 2, 2, bone)
  }
}
function camel(p, s, t) {
  ear(p, t, -16, -15, 0.84)
  ear(p, t, 14, -16, 0.8)
  head(p, t, 21, 21)
  p.p('M-16 -17L-21 -24L-9 -23L-13 -30L1 -23L11 -29L9 -19L0 -14Z', t[3], ink, 2)
  eyes(p, s, 4, -5, 10, 0.84)
  p.e(10, 10, 19, 12, t[3], ink, 2.4)
  p.e(11, 10, 17, 8, t[4])
  p.e(8, 6, 2, 2, t[0])
  p.e(20, 6, 2, 2, t[0])
  p.l('M-3 12Q4 19 13 12Q18 15 24 11', ink, 1.8)
  p.p('M4 15L10 15L9 20H5Z', bone, ink, 1.2)
}
function terminal(p, s, t) {
  p.l('M-12 -20L-19 -30', ink, 4)
  p.e(-20, -31, 4, 4, jade, ink, 2)
  p.p('M-29 -13L-22 -21H18L27 -14L29 12L21 19H-21L-29 12Z', t[0], ink, 2.8)
  p.p('M-27 -12L-22 -19H19L26 -12L25 12L20 15H-18L-26 9Z', t[2])
  p.p('M-22 -15L17 -18L20 -14H-21Z', t[4])
  p.p('M-19 -9L-14 -13L21 -13L25 -9V8L20 12H-14L-19 8Z', '#092626', ink, 2.3)
  if (s.hurt) p.l('M-9 -6L-1 3 M-9 3L-1 -6 M8 -6L16 3 M8 3L16 -6', ember[2], 2.4)
  else {
    p.l(s.flipped ? 'M15 -7L7 -1L15 6' : 'M-10 -7L-2 -1L-10 6', '#58ff8b', 3)
    if (!s.blink) p.l(s.flipped ? 'M1 6H-11' : 'M4 6H16', '#58ff8b', 3)
  }
  p.r(-22, 13, 4, 2, jade)
  p.r(-15, 13, 3, 2, gold[2])
}
Object.assign(heads, {
  dart: frog,
  scala: dragon,
  elixir: fire,
  haskell: ram,
  r: raccoon,
  julia: flower,
  ocaml: camel,
  bash: terminal,
})
