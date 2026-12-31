// Costume accents use the same five-step ramps as the underlying sprites.
// Space below the chin is reserved for a readable crest on each uniform.
import { black as k, bone as w, tints as P } from './art-kit.js'
import { jewel, cog, rivet, gleam } from './armory.js'
const gold = ['#873e22', '#c47524', '#ffbc21', '#ffdf56', '#fffaad']
const cool = ['#131d35', '#263453', '#424f68', '#7995ab', '#d5f1ef']
const pearl = ['#736287', '#b69dbe', '#dcd2da', '#fff6eb', '#fff']
const red = ['#840e30', '#bc2433', '#ef3c39', '#ff7848', '#ffdb6e']
const a = '#54ffdd',
  y = '#ffcb45',
  mint = '#caff35',
  v = '#ab66ff'

// Pieces behind the shoulders move on their own timing.
export function silhouette(p, s, t, id) {
  const f = s.wave
  switch (id) {
    case 'js':
      p.group(-10, 8, f * 0.08, () => {
        p.p('M-42 -29L-19 -16L-31 -11L-21 -11L-24 0L-18 -7L-6 -18L-25 -14L-31 -6Z', '#45213c', k, 1.5)
        p.p('M-42 -29L-26 -19L-34 -19L-29 -11Z', w)
        if (f > 0.4 || s.wind) {
          p.l('M-44 -34L-50 -30L-49 -36L-54 -32 M-51 -19L-55 -13H-48', y, 1.7)
          gleam(p, -46, -23, 0.56)
        }
      })
      break
    case 'go':
      p.group(-15, -3, 0.14 + f * 0.08, () => {
        p.p('M-8 -10L1 -15L10 -8L9 13L-9 14L-11 6Z', cool[1], k, 2.6)
        p.l('M-7 -7L-8 4L-4 10', y, 2)
        rivet(p, -5, -5)
      })
      p.group(-12, -12, 0.06 * f, () => {
        p.p('M4 3Q-13 -12 -36 -5L-50 -10L-44 -3L-49 3L-31 0L-6 9Z', gold[1], k, 2)
        p.p('M1 5Q-19 -8 -39 -4L-46 -7L-40 0L-29 -2L-8 7Z', gold[3])
        p.l('M-32 -5L-30 -1M-37 -5L-35 0', red[1], 2)
      })
      break
    case 'cpp':
      p.group(-23, -2, -0.56 + 0.04 * f, () => {
        p.p('M-3 6V-39H4V6Z', red[1], k, 2.2)
        p.l('M-2 -34L4 -31M-2 -28L4 -25', gold[2], 1.8)
        jewel(p, 0.5, -40, 5, 6, P.dart)
        p.p('M-12 -19L0 -15L12 -19L9 -10L0 -8L-9 -10Z', gold[2], k, 1.9)
      })
      p.l('M-26 1L-40 8L-49 11', gold[2], 1.6)
      p.l('M-28 -9L-37 -8L-45 -6', t[4], 1.6)
      break
    case 'ts':
      p.group(-14, -8, 0.07 * f, () => {
        for (let i = 0; i < 3; i++)
          p.group(-i * 3, 0, -0.6 - i * 0.25, () => {
            p.l('M0 4V-35', cool[4], 2)
            p.p('M-1 -27L-6 -35L0 -33L5 -36L3 -27L0 -24Z', t[2], k, 1.7)
            p.l('M0 -33L0 -26', a, 1.6)
          })
        p.p('M5 -14Q-17 -15 -39 13L-27 10L-30 18L-16 13L-17 19L1 11Z', t[0], k, 2.1)
        p.l('M-33 9L-20 0M-25 14L-10 5M-15 16L-5 10', t[2], 2)
        p.l('M-33 9L-29 6M-24 13L-19 10', w, 1.75)
      })
      break
    case 'c':
      for (let i = 0; i < 2; i++)
        p.group(-23 - i * 6, 1, -0.14 - i * 0.22, () => {
          p.p('M-5 7L-5 -19L4 -21L5 6Z', cool[2], k, 2)
          p.p('M-6 -18V-24L4 -26L5 -20Z', cool[3], k, 1.65)
          p.l('M-4 -22L3 -23', k, 2.4)
          p.l('M-3 -16L-3 -10', cool[4], 2)
          if (s.hit || f > 0.7) p.e(0, -30 - 3 * f, 3, 2.4, '#c2ffff96')
        })
      break
    case 'cs':
      p.group(-11, 7, 0.12 * f, () => {
        p.p('M-40 -11Q-27 -26 -10 -17L-7 -11L-17 -14L-11 -7L-29 -10L-39 -3Z', t[1], k, 1.8)
        p.l('M-36 -11L-31 -8M-28 -14L-24 -9M-19 -12L-16 -8', t[3], 2)
      })
      p.group(0, -7, 0.09 * f, () => {
        p.p('M-11 -5Q-30 -34 -53 -30L-41 -18L-54 -15L-35 -7L-45 -3Q-29 3 -15 8Z', t[0], k, 2.6)
        p.p('M-18 4L-32 -18L-48 -29L-35 -16L-48 -15L-29 -8L-39 -4Z', t[2])
        p.l('M-46 -28L-25 -13L-20 -4M-45 -14L-28 -9', t[4], 1.7)
        p.l('M-36 -25L-26 -21', y, 2)
      })
      break
    case 'swift':
      p.group(-9, -11, 0.16 * f, () => {
        p.p(
          'M7 15Q-24 26 -51 6L-26 8Q-51 -1 -56 -14L-35 -7L-48 -24L-27 -13L-33 -31Q-7 -23 0 -5Z',
          t[0],
          k,
          2.5,
        )
        p.p('M-4 9L-49 -10L-26 -4L-44 -20L-20 -10L-29 -26L-13 -16Z', t[2])
        p.p('M-10 6L-50 -11L-29 -7L-21 -8Z M-43 -19L-24 -10L-27 -9Z M-30 -26L-21 -14L-13 -12Z', w)
        p.l('M-40 10L-28 13M-21 15L-10 16', gold[3], 2)
      })
      break
    case 'kotlin':
      p.group(-9, 0, -0.12 * f, () => {
        p.p('M-5 5Q-45 5 -48 -25L-57 -37L-40 -33Q-13 -32 -5 5Z', '#6f268b', k, 2.7)
        p.p('M-8 2Q-39 -2 -51 -33Q-19 -28 -8 2Z', v)
        p.p('M-52 -33L-35 -28L-40 -24L-31 -18L-41 -16Z', w)
        p.l('M-35 -14L-21 -6', '#ed98ff', 2.2)
      })
      break
    case 'ruby':
      for (const d of [-1, 1])
        p.group(
          0,
          -7,
          0.28 * f,
          () => {
            p.p('M19 -1L33 -15L34 1L29 -5L21 9Z M36 -15L45 -22L48 -2L43 -8L38 -4Z', '#4e1742')
            p.l('M22 -8L35 -19L47 -27M35 -18L36 0', '#ff937d', 1.5)
            jewel(p, 43, -21, 3, 4, P.ruby)
          },
          d,
          1,
        )
      break
    case 'lua':
      p.group(-17, 0, 0.2 + s.wave * 0.14, () => {
        p.l('M-13 17L-23 -37', k, 6)
        p.l('M-13 16L-23 -36', gold[1], 3)
        p.l('M-15 15L-22 -33', gold[3], 1.2)
        p.p('M-23 -26Q-43 -31 -29 -46Q-33 -33 -21 -34L-14 -39Q-11 -30 -23 -26Z', gold[2], k, 2)
        jewel(p, -22, -42, 6, 8, P.ts)
        gleam(p, -24, -45, 0.7)
      })
      break
    case 'zig':
      p.group(0, 0, s.wave * 0.25, () => {
        p.l('M-11 -7L-36 -26L-30 -16L-35 -18M-17 -6L-38 -2L-43 3M-24 -17L-26 -25', '#518ac0', 1.7)
        p.l('M-19 -6L-44 2M-21 -13L-35 -25', w, 1.7)
      })
      p.p('M-6 4L-41 12L-19 16L-9 12Z', gold[2], k, 1.8)
      p.l('M-26 9L-22 14M-18 8L-14 13', k, 2.2)
      break
    case 'dart':
      p.group(-18, -2, -0.45 + f * 0.1, () => {
        p.l('M-9 17V-30', k, 6)
        p.l('M-9 16V-28', a, 2)
        p.l('M-16 -15H-2', k, 4)
        p.l('M-14 -16H-3', w, 1.65)
        p.e(-9, -30, 4, 4, k, t[4], 1.4)
        p.p('M-6 -29L-26 -36L-22 -30L-29 -28L-8 -26Z', red[2], k, 1.6)
      })
      break
    case 'scala':
      for (const d of [-1, 1])
        p.group(
          0,
          -7,
          0.28 * f,
          () => {
            p.p(
              'M14 -2L20 -20Q27 -36 56 -39L47 -27L56 -28L45 -14L48 -6L37 -11L35 2L27 -10L19 4Z',
              t[0],
              k,
              2,
            )
            p.p('M19 -4L25 -22L50 -36L36 -22L50 -26L35 -15L35 -5L30 -13Z', t[2])
            p.l('M20 -7L29 -22L50 -35M29 -21L32 -13', gold[2], 2.1)
            p.p('M24 -19L21 -31L31 -26Z', gold[3], k, 1.7)
          },
          d,
          1,
        )
      break
    case 'elixir':
      p.group(-6, -4, f * 0.12, () => {
        p.p('M-2 2C-26 16 -45 -8 -40 -23Q-56 -7 -42 8L-53 3Q-44 27 -13 19Z', t[0], k, 2.6)
        p.p('M-6 6Q-42 13 -41 -17Q-48 0 -35 11L-46 9Q-34 22 -13 15Z', t[2])
        p.p('M-35 11L-26 14L-15 10L-19 16Z', t[4])
        jewel(p, -47, -26 - 5 * f, 3, 5, P.elixir)
      })
      break
    case 'haskell':
      p.p('M-9 -12L-28 -17L-40 9L-48 15L-32 12L-36 20L-13 14Z', t[0], k, 2.4)
      p.l('M-35 9L-27 4L-28 11L-13 6', gold[2], 1.8)
      break
    case 'r':
      p.group(-11, 7, f * 0.12, () => {
        p.p('M-43 -19L-37 -26L-31 -21L-17 -26L-19 -16L-8 -15L-11 4L-30 4Z', t[1], k, 2.4)
        p.p('M-42 -16L-35 -23L-31 -19L-21 -21L-25 -14L-16 -13L-20 -4L-34 1Z', w)
        p.l('M-34 -20L-29 -15L-27 -2 M-21 -15L-19 -5L-16 1', t[0], 5)
      })
      break
    case 'julia':
      for (let d of [-1, 1])
        p.group(
          0,
          -6,
          d * 0.1 * f,
          () => {
            p.p('M4 15Q13 -5 31 -8L49 -24Q56 8 21 13L34 18Q10 24 4 15Z', t[0], k, 2.4)
            p.p('M13 13L33 -3L46 -19Q50 4 13 13Z', t[2])
            p.l('M18 10L40 -6L45 -15M35 -1L45 -3M22 15L29 18', t[4], 1.8)
          },
          d,
          1,
        )
      break
    case 'ocaml':
      p.group(-22, -7, -0.12, () => {
        p.p('M-17 -14L6 -16L11 17L-16 18Z', t[0], k, 2.4)
        p.p('M-17 -10L4 -13L6 11L-14 12Z', t[1])
        p.l('M-14 -3L1 -5M-10 -11L-8 12', t[3], 2)
        p.p('M-18 -22H5L9 -8L-20 -7Z', red[2], k, 2)
        p.e(-17, -15, 7, 8, red[3], k, 2.1)
        p.l('M-18 -9Q-23 -17 -16 -20Q-12 -16 -17 -14', red[0], 1.7)
        p.l('M-5 -21L-3 -9', gold[3], 2.5)
      })
      break
    case 'bash':
      p.group(-25, -2, f * 0.08, () => {
        p.l('M6 8Q-14 28 -22 13L-29 0L-24 -9', k, 7)
        p.l('M6 8Q-14 28 -22 13L-29 0L-24 -9', t[2], 3)
        p.p('M-31 -4L-30 -15L-23 -18L-18 -13L-20 -6L-26 -2Z', t[2], k, 2)
        p.l('M-27 -14L-24 -10L-21 -14', a, 2)
      })
      break
  }
}

// Torso patterns, tabards and belts stay under the leading fist.
function clasp(p, x, yy, width, t = gold, button = red) {
  p.group(
    x,
    yy,
    0,
    () => {
      p.p('M-14 -3Q1 0 14 -3L13 3Q1 8 -14 3Z', t[0], k, 1.8)
      p.l('M-12 -1Q2 2 12 -1', t[2], 2)
      jewel(p, 2, 1, 4.2, 4.6, button)
    },
    width / 28,
    1,
  )
}
export function costume(p, s, t, id) {
  const edge = id === 'scala' ? red : t
  switch (id) {
    case 'js':
    case 'ts':
      p.l('M-12 -10L-14 -2L-11 7L-6 10 M13 -11L16 -6L16 4', t[2], 2.5)
      p.l('M-13 -3L-10 0M-10 3L-7 6', t[4], 1.6)
      p.p('M-7 10L15 7L12 13L-5 14Z', t[0], k, 1.2)
      p.l('M-4 11L9 10', id === 'js' ? gold[3] : a, 1.7)
      break
    case 'go':
      p.p('M-12 -12L-6 -11L-11 3L8 11L5 15L-15 7Z', cool[1], k, 1.5)
      p.l('M-11 -7L-13 4L4 13', cool[3], 1.6)
      p.p('M-13 -4L-7 -6L2 -1L14 -6L11 -1L3 4Z', gold[2], k, 1.6)
      rivet(p, -5, 7, gold, 3.3)
      break
    case 'cpp':
    case 'c':
    case 'bash':
      p.l('M-14 -5L2 1L15 -5 M-11 7L2 12L12 7', id === 'c' ? gold[2] : t[3], 1.7)
      p.l('M-12 10L1 15L11 11', k, 2)
      if (id === 'bash') {
        p.p('M-11 -3L-6 -6H13L15 4L9 9H-12Z', cool[1], k, 1.8)
        p.r(-8, -2, 19, 8, k)
        for (let i = 0; i < 5; i++)
          p.r(-6 + i * 3.5, 4 - [2, 4, 6, 4, 2][i], 2, [2, 4, 6, 4, 2][i], i === 4 ? y : a)
      } else {
        jewel(p, 3, 3, 5.3, 5, id === 'c' ? gold : P.dart)
        rivet(p, -10, 2, t)
        rivet(p, 12, 1, t)
      }
      break
    case 'java':
      p.p('M-16 -7Q0 0 17 -7L14 6L0 10L-15 4Z', cool[0], k, 1)
      p.p('M-12 -7L0 4L12 -6L6 5L1 7L-7 2Z', red[2])
      clasp(p, 0.5, 7, 31, red, gold)
      break
    case 'cs':
    case 'scala':
      p.p('M-15 -8L4 -2L15 -7L10 8L4 14L-8 8Z', gold[1], k, 2)
      p.p('M-10 -4L4 1L13 -5L7 9L4 11L-6 6Z', gold[3])
      p.l('M-6 1L4 5L10 1M-3 6L4 9L9 6', gold[0], 1.5)
      p.l('M-11 -8L-16 1L-12 8 M15 -8L14 2L11 8', edge[3], 2.6)
      jewel(p, 2, -1, 4.3, 5, t)
      break
    case 'swift':
      p.p('M-16 -13L-6 -7L1 1L17 -9L9 8L4 13L-3 8L-3 12L-12 4L-9 4Z', w, k, 1.9)
      p.p('M-11 -8L0 4L10 1L4 7L-4 5Z', gold[1])
      p.l('M-5 -5L1 2L10 -2', y, 2.6)
      break
    case 'kotlin':
      p.p('M-16 -10L-5 -6L12 5L17 14L5 11L-9 14L-17 10Z', cool[0], k, 2)
      p.p('M-12 -7L8 4L-4 11L-16 9Z', v)
      p.p('M13 -8L-9 4L-12 10L14 3Z', t[3], k, 1.7)
      clasp(p, 0, 7, 30, P.lua, t)
      break
    case 'php':
      p.p('M-15 -9L1 -3L16 -7L14 9L0 14L-11 9Z', P.lua[0], k, 1.6)
      p.l('M-13 -3L2 6L15 -2 M-10 5L1 12L11 5', gold[2], 2.2)
      jewel(p, 0, 3, 5, 6, P.elixir)
      break
    case 'ruby':
      p.p('M-14 12L-13 -4L-22 -16L3 -5L20 -15L15 -4L15 10L5 15Z', cool[0], k, 2)
      p.p('M-9 -2L2 13L12 -2L4 3Z', w)
      p.l('M-13 -7L2 1L16 -8 M-9 9L-4 13', gold[2], 1.9)
      jewel(p, 2, 2, 5.8, 6, t)
      break
    case 'lua':
    case 'haskell':
    case 'elixir':
      p.p('M-14 -7Q0 1 13 -7L16 5L23 16L12 14L5 19L-5 15L-16 18L-24 13L-18 6Z', t[0], k, 2.4)
      p.p('M-9 -6L2 0L12 -7L16 11L4 14L-7 11L-17 13Z', t[1])
      p.p('M-6 -5L2 0L12 -8L6 7L1 13Z', t[2])
      p.l('M-18 11L-7 9L3 15L13 10L18 12', id === 'elixir' ? a : y, 1.8)
      jewel(p, 2, 1, 5, 6.7, id === 'elixir' ? P.dart : gold)
      if (id === 'elixir') {
        p.p('M-14 8L1 14L15 7Q20 20 1 26L6 19Q-5 23 -14 8Z', t[1], k, 2)
        p.l('M-7 14L-1 17L9 14', t[4], 2.5)
      }
      break
    case 'zig':
      p.p('M-14 -7L12 -4L15 4L1 13L-14 7Z', cool[1], k, 1.8)
      p.p('M-13 -5L14 -2L10 2L-12 -1Z M-10 3L10 6L2 10L-7 8Z', gold[2])
      p.p('M-3 -4H8L3 0H7L-2 7L0 2H-6Z', w, k, 1)
      break
    case 'dart':
      p.l('M-12 -5L7 10M14 -7L-8 9', cool[3], 3)
      p.p('M0 -5L4 -1L10 -3L7 2L10 8L4 6L-2 9L0 3L-5 -1L1 0Z', t[3], k, 1.45)
      p.e(3, 2, 2, 2, k)
      p.l('M-12 9L0 13L12 9', red[2], 3)
      break
    case 'r':
      p.p('M-17 10L-14 -11L-7 -9L4 3L10 -11L15 -8L19 10L9 15L1 12L-9 15Z', pearl[2], k, 2)
      p.p('M-12 -7L-4 -4L1 9L-9 2L-6 0Z M11 -8L5 6L15 -1L10 -1Z', w)
      p.p('M-2 -7L8 -6L3 -1L5 5L2 12L-2 6L1 1Z', P.ts[2], k, 1.4)
      p.r(9, 3, 6, 6, cool[1])
      p.r(10, 6, 1, 2, a)
      p.r(12, 5, 1, 3, a)
      p.r(14, 3, 1, 5, a)
      break
    case 'julia':
      for (let i = -1; i <= 1; i++)
        p.group(0, -3, -i * 0.9, () => {
          p.p('M0 1Q-15 10 0 22Q16 10 0 1Z', t[i ? 2 : 3], k, 1.8)
          p.l('M0 8V18', t[1], 1.6)
        })
      jewel(p, 3, 0, 5, 5, P.ruby)
      break
    case 'ocaml':
      p.p('M-16 -9L12 -4L17 6L5 13L-13 9Z', red[0], k, 1.8)
      p.p('M-12 -7L4 -1L15 -5L8 6L-8 3Z', red[2])
      p.l('M-13 -8L7 8', cool[1], 5)
      p.l('M-12 -8L10 9', gold[2], 1.5)
      clasp(p, 0, 8, 30, gold, P.dart)
  }
}

// Head-specific detail pass. Face and brows are never baked into the portrait,
// so eyelids, injured expressions and headgear stay synchronized in the album.
export function facewear(p, s, t, id) {
  const light = s.victory || s.wave > 0.6
  switch (id) {
    case 'go': {
      p.p('M-27 -9L-24 -19L-12 -24L10 -24L24 -19L26 -11L18 -14L-20 -14Z', gold[1], k, 2)
      p.l('M-24 -15L-19 -17 M2 -18H7M20 -17L24 -15', gold[3], 3)
      for (const x of [-8, 12])
        p.group(x, -20, x > 0 ? 0.15 : -0.19, () => {
          p.e(0, 0, 10.5, 7.6, gold[2], k, 2)
          p.e(0, 0, 8, 5.7, cool[0], k, 1.3)
          p.p('M-7 2Q-9 -4 -2 -5L6 -3L-2 -2L-4 3Z', t[1])
          p.p('M-6 0L-3 -4H0L-4 1Z M0 2L4 -3L6 -2L2 2Z', t[4])
        })
      p.e(-23, -4, 3.6, 6, gold[2], k, 2)
      p.l('M-25 -6L-22 -7', w, 1.4)
      p.r(-16, 4, 2, 2, t[0])
      p.r(-20, 5, 2, 2, t[0])
      if (light) gleam(p, -12, -24, 0.87)
      break
    }
    case 'js':
      p.p('M-23 -21L-14 -15L-23 -10Z M21 -23L13 -16L20 -11Z', '#87363c')
      p.l('M-21 -18L-19 -15M18 -19L17 -15', '#ff8a54', 1.8)
      p.p('M-6 -16L8 -17L2 -12L9 -12L-2 -6L0 -10H-7Z', k)
      p.p('M-4 -15H4L-2 -11H-4Z', gold[3])
      p.p('M-25 1L-16 4L-23 5Z M-24 7L-18 10L-23 11Z M24 2L19 5L24 6Z', cool[1])
      p.l('M-15 10L-11 12M16 11L19 9', gold[0], 1.4)
      p.p('M-26 -16L-31 -18L-30 -10L-26 -9Z', gold[3], k, 1.5)
      p.l('M-29 -9V-6L-33 -2H-28L-31 2', y, 1.9)
      if (light) gleam(p, -25, -15, 0.68)
      break
    case 'cpp':
      p.p('M-40 -22L-30 -33L-19 -35L-31 -29Z M-32 -27L-22 -32L-16 -30L-22 -30Z', gold[2])
      p.l('M-28 -20L-22 -27L-16 -27', red[2], 1.65)
      p.l('M-23 -7L-17 -12L-9 -15M-21 -12L-12 -18', t[4], 1.4)
      p.l('M-14 -5L4 0L24 -7', gold[2], 1.7)
      p.l('M-26 12L-17 14M22 8L25 3', t[3], 2)
      rivet(p, -23, -3, t, 2.2)
      rivet(p, -16, 6, gold, 2)
      jewel(p, 0, -23, 3.8, 5, P.dart)
      if (light) gleam(p, 0, -25, 0.67)
      break
    case 'java':
      p.l('M-5 -21Q-14 -29 -5 -35M6 -23Q6 -29 13 -32', gold[3], 2)
      p.p('M-21 -10Q-4 -5 20 -10L25 -12L23 -9Q0 -3 -19 -8Z', gold[1])
      p.l('M-14 -13Q-9 -19 6 -16Q14 -15 4 -13L-3 -14', gold[3], 1.55)
      p.l('M-15 11Q1 23 17 11', red[2], 1.8)
      p.r(-18, 2, 3, 2, red[3])
      p.r(19, 4, 3, 2, red[3])
      rivet(p, -29, 7, gold, 2.55)
      p.l('M-16 -7L-16 -3', w, 2)
      if (light) gleam(p, 18, -19, 0.65)
      break
    case 'ts':
      p.p('M-25 -11L-32 -17L-20 -14L-8 -11L-15 -7Z M15 -9L29 -17L24 -8L19 -6Z', t[3], k, 1.5)
      for (const x of [-8, 15]) {
        p.e(x, 1, 11, 11, null, gold[2], 1.2)
        p.l('M' + (x - 9) + ' -2l4 -5l4 -1', w, 1.65)
      }
      p.p('M-23 6L-16 13L-9 18L-18 16L-17 19L-24 14Z', t[3])
      p.l('M-3 15L4 19L11 15', t[1], 1.7)
      p.l('M-23 -17L-17 -13M19 -15L23 -19', a, 2.3)
      if (light) gleam(p, 19, -8, 0.85)
      break
    case 'c':
      p.p('M-26 -5L-22 -16L-12 -21L-9 -11L-16 -2L-17 12L-25 9Z', cool[1], k, 2)
      p.p('M-25 -7L-22 -14L-12 -19L-11 -13L-18 -5L-20 8L-24 6Z', cool[3])
      p.l('M-23 -8L-14 -15', w, 1.6)
      rivet(p, -21, 4, cool, 3)
      p.p('M-11 -21L-4 -26L6 -24L12 -19L8 -10L-8 -10Z', cool[1], k, 1.5)
      p.l(s.flipped ? 'M-6 -19L2 -19V-13H-6' : 'M4 -19H-4V-13H4', w, 2.2)
      p.l('M20 2L29 5M24 -4L31 0', gold[0], 1.5)
      p.l('M-14 12L-9 17L2 20', cool[3], 1.7)
      p.r(-9, 8, 4, 2, y)
      p.r(-7, 11, 4, 2, y)
      break
    case 'cs':
      for (let d of [-1, 1])
        p.group(
          0,
          0,
          0,
          () => {
            p.p('M21 -6L33 -19L40 -20L31 -8L40 -8L29 -1L35 2L23 5Z', t[1], k, 1.8)
            p.l('M23 -3L33 -13M25 0L34 -5', t[4], 1.7)
            p.l('M19 -18L24 -15M22 -22L26 -20', gold[0], 1.6)
          },
          d,
          1,
        )
      p.l('M-16 6L-10 9L-17 11', t[4], 1.7)
      jewel(p, -25, 6, 3.6, 5.1, gold)
      p.p('M-15 -11L-21 -15L-20 -8L-15 -6Z', t[3])
      break
    case 'swift':
      p.p('M-31 -17L-10 -12L-4 -9L-16 -9Z M-19 -24L-5 -19L1 -14L-9 -15Z', gold[3])
      p.l('M-26 -12L-16 -9M-6 -16L7 -15', w, 1.8)
      p.p('M-23 1L-10 3L-17 4L-11 7L-23 6Z', t[1])
      p.p('M5 6L11 4L21 7L10 7Z', gold[4])
      p.l('M-12 -4L-19 -5M-10 0L-16 0', t[0], 1.7)
      p.p('M-13 12L-7 10L-4 15L-7 20L-14 16Z', gold[2], k, 1.3)
      break
    case 'kotlin':
      p.p('M-26 -17L-16 -12L-23 -9Z M19 -23L14 -15L18 -11Z', '#ffb2ba')
      p.l('M-16 -10L-11 -15L1 -15M5 -10L13 -17', '#ffc2cd', 1.7)
      p.l('M-19 1L-14 5L-19 6M22 2L17 5', red[2], 1.9)
      p.l('M-26 -11L-26 0L-29 7', gold[2], 2)
      jewel(p, -29, 10, 3.6, 6, P.elixir)
      if (light) gleam(p, -28, 8, 0.71)
      break
    case 'php':
      for (let d of [-1, 1])
        p.group(
          0,
          0,
          0.05 * s.wave,
          () => {
            p.l('M28 -15Q37 -8 34 7', pearl[3], 1.9)
            p.l('M31 -6L29 3L26 6', t[0], 1.65)
            p.l('M34 7Q43 12 34 16L30 13', gold[3], 2.1)
          },
          d,
          1,
        )
      p.p('M-24 -12L-18 -21L-2 -26L15 -22L23 -13L10 -16L1 -9L-11 -15Z', gold[1], k, 2)
      p.l('M-20 -16L-11 -19L-1 -14L13 -18L20 -15', gold[3], 2.5)
      jewel(p, 0, -20, 7, 8, P.elixir)
      p.l('M10 24L14 19M15 25L20 20', gold[3], 1.7)
      p.r(-17, 5, 3, 2, '#f7acd2')
      break
    case 'ruby':
      p.p('M-20 -16L-15 -13L-19 -8Z M21 -21L17 -13L20 -8Z', '#ff94ae')
      p.l('M-17 -10L-12 -8L-9 -5M14 -7L21 -12', gold[2], 1.75)
      p.p('M-19 6L-8 10L-14 11L-13 15Z M15 8L21 5L17 14L13 13Z', t[3])
      p.l('M-5 -21L-2 -15L2 -10L5 -15L2 -21M-7 -15H9', t[0], 1.4)
      p.l('M-5 -20H5', w, 1.8)
      gleam(p, -5, -20, light ? 0.85 : 0.48)
      p.e(-24, -5, 3.2, 3.8, null, gold[3], 1.8)
      break
    case 'lua':
      p.p('M-18 -16L-15 -22L3 -21L16 -19L18 -15L-1 -14Z', cool[0], k, 1.3)
      p.l('M-18 -16L-7 -15L16 -16', gold[2], 1.7)
      jewel(p, -11, -18, 4, 4, P.dart)
      p.p('M-27 -10L-14 -12L-13 -10L6 -9L0 -8Z', t[4])
      gleam(p, -7, -28, 0.55)
      p.l('M-29 -10L-32 -3L-32 3', gold[2], 1.35)
      gleam(p, -32, 4, 0.85, light ? w : y)
      p.l('M-12 10L-9 12M11 13L15 10', '#bb7afa', 1.65)
      break
    case 'zig':
      p.p('M-23 -13L-28 -9L-27 4L-21 10L-16 7L-17 -9Z', cool[2], k, 2)
      p.e(-23, -1, 5, 7, t[1], k, 1.7)
      p.l('M-24 -5L-22 2L-25 4', t[4], 1.9)
      p.p('M-16 -5H-10L-16 1Z M16 -6L22 -5L19 -1L13 -1Z', '#7da4bd')
      p.l('M-13 7L4 9L21 6', t[4], 1.6)
      p.l('M-9 12L-5 15M13 12L10 15', t[0], 1.6)
      break
    case 'dart':
      p.p('M-16 -17Q-15 -23 -8 -20L-7 -17Z M10 -18L15 -21L19 -17Z', w)
      p.p('M-14 -11L0 -17L13 -11L7 -8L-3 -7Z', cool[1], k, 1.7)
      p.p('M-7 -12L3 -16L6 -10L-4 -10Z', a, k, 1.4)
      p.r(-17, 4, 3, 2, t[0])
      p.r(-14, 1, 2, 2, t[1])
      p.r(19, 1, 2, 2, t[0])
      p.l('M-14 9L-10 11M14 10L18 8', t[2], 1.65)
      break
    case 'scala':
      // Swept horns and fluted crown give the fire dragon a different outline from C#.
      for (const d of [-1, 1])
        p.group(
          0,
          0,
          0,
          () => {
            p.p('M17 -14L25 -29L34 -35L31 -21L42 -24L38 -14L24 -9Z', gold[0], k, 2)
            p.p('M20 -15L28 -29L32 -32L28 -19L39 -22L27 -14Z', gold[3])
            p.l('M22 -22L28 -18M23 -17L26 -15', red[0], 2)
            p.p('M19 2L33 -2L27 5L30 10L18 8Z', t[2], k, 1.45)
          },
          d,
          1,
        )
      p.p('M-14 -15L-20 -26L-9 -23L0 -35L9 -23L16 -26L11 -16L-1 -20Z', t[1], k, 1.6)
      p.p('M-8 -21L1 -31L3 -23L9 -20L-2 -21Z', t[3])
      p.l('M-13 3L-9 7M14 5L18 3', gold[2], 1.75)
      break
    case 'elixir':
      p.p('M-22 -1Q-31 -5 -28 -18L-21 -11L-22 -24L-11 -13L-18 -10L-12 -7Z', t[1], k, 2)
      p.p('M-24 -8L-25 -14L-19 -9L-19 -17L-14 -13Z', t[3])
      p.l('M-8 -15L-4 -22L1 -27 M15 -11L18 -9L21 -6', t[4], 2)
      p.p('M-10 11Q-3 18 12 11L8 16H-4Z', t[4])
      jewel(p, 3, -6, 4.6, 6.3, P.dart)
      p.e(21, -28 + 4 * s.wave, 3, 5, t[3], k, 1.4, 0.35)
      gleam(p, 20, -30 + 4 * s.wave, 0.44)
      break
    case 'haskell':
      for (const d of [-1, 1])
        p.group(
          0,
          0,
          0,
          () => {
            p.l('M20 -12C33 -22 41 4 30 11Q22 16 20 7', gold[1], 6)
            p.l('M21 -13C33 -21 40 4 29 9Q24 13 21 6', gold[3], 3)
            p.l('M24 -18L26 -11 M32 -13L28 -9 M36 -5L30 -4 M36 4L31 3 M30 12L28 7', gold[0], 1.75)
            p.l('M17 -15L23 -19', w, 2)
          },
          d,
          1,
        )
      p.p('M-10 16L3 21L12 17L9 23L5 24L3 28L-3 23L-7 24Z', pearl[2], k, 1.8)
      p.l('M-2 21L3 25L6 22', w, 1.8)
      p.l('M-15 -12L-9 -10L-4 -13M10 -10L16 -12', pearl[1], 1.55)
      break
    case 'r':
      p.l('M-22 -7L-14 -14L-8 -15M-22 -9L-23 -14', cool[4], 1.9)
      p.p('M-24 5L-33 2L-25 10L-30 10L-16 15L-9 11Z', pearl[2], k, 1.6)
      p.e(-8, 1, 10, 9, null, k, 3)
      p.e(-8, 1, 10, 9, '#00bfff22', '#76daff', 1.8)
      p.l('M-14 -2L-9 -6M-17 4L-18 12L-23 14', '#ffd052', 1.5)
      p.l('M10 9L16 11L21 9', cool[3], 1.4)
      gleam(p, -13, -5, 0.55)
      break
    case 'julia':
      for (let i = 0; i < 8; i++)
        p.group(0, 0, (i * Math.PI) / 4 + s.wave * 0.08, () => {
          p.p('M-6 -21Q-6 -27 0 -29L5 -24L2 -26L0 -22L-3 -25Z', i % 2 ? w : t[4])
          p.l('M-3 -23L0 -21L3 -23', t[1], 1.1)
        })
      for (const [x, col] of [
        [-13, red[2]],
        [16, v],
      ]) {
        p.l('M' + x + ' 5l2 3 M' + (x + 4) + ' 5l2 3', col, 1.4)
      }
      gleam(p, -8, -16, light ? 0.85 : 0.53)
      break
    case 'ocaml':
      p.p('M-24 -4Q-30 -20 -16 -27Q0 -34 16 -21L21 -10L14 -12L1 -15L-15 -11L-17 -2Z', red[0], k, 2.5)
      p.p('M-22 -7Q-27 -19 -14 -25L1 -26L13 -19L-8 -18L-20 -8Z', red[2])
      p.p('M-20 -20L-12 -25L12 -20L18 -12L4 -15L-3 -18Z', red[3])
      p.l('M-23 -14L-5 -21L11 -15', gold[3], 2.6)
      p.l('M-18 -10L-7 -14L5 -16', gold[1], 1.9)
      jewel(p, 3, -18, 5, 6, P.dart)
      p.l('M-20 -9L-22 0L-26 5', y, 2)
      p.p('M-27 1L-21 6L-28 13L-31 10Z', P.dart[2], k, 1.55)
      p.e(24, 8, 3.3, 3.4, null, gold[1], 1.65)
      break
    case 'bash':
      p.p('M-36 -10L-27 -16L-24 -9L-24 8L-29 13L-36 8Z', t[1], k, 2)
      p.l('M-33 -7L-28 -9M-33 -2L-28 -4M-33 3L-28 1', t[4], 1.6)
      p.l('M-14 -10H10 M-15 8H-8', t[2], 1.35)
      for (let i = 0; i < 5; i++) p.r(-16, -7 + i * 3, 38, 1, '#43ff941b')
      p.p('M-16 -9L-9 -11L-12 -6L-17 -4Z', '#acfff979')
      for (const x of [-22, -17, -12]) p.r(x, -18, 2, 2, x === -22 ? red[2] : x === -17 ? y : a)
      rivet(p, 21, -15, cool, 2)
      rivet(p, 20, 14, cool, 2)
      if (light) gleam(p, -20, -31, 0.86, a)
      break
  }
}
