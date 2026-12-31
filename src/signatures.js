// The three non-humanoid costumes use independent shell, ear and coil joints.
import { black as ink, bone, mint, tints } from './art-kit.js'
import { jewel, cog, gleam, rivet } from './armory.js'
const t = tints.rust,
  hot = tints.moonbit
const brass = ['#8b3c1e', '#cc601b', '#ffad28', '#ffdf62', '#ffffbb']
const deep = '#29243d'
export function clawTips(p, closed) {
  if (closed) {
    p.p('M-14 -1L-8 -4L-5 -1L-3 5L6 6L9 10L3 13L-7 11Z', t[1])
    p.l('M-10 3L-6 7L0 8', t[3], 2)
    p.l('M2 -12L6 -7M-4 -13L0 -7', t[0], 1.65)
    p.l('M3 -11L7 -7', t[4], 1.5)
  } else {
    p.p('M-14 -10L-6 -18L-5 -10L-8 -12L-12 -7Z M9 -17L14 -10L10 -9L8 -11Z', brass[3])
    p.p('M-9 -15L-6 -18L-6 -14Z M9 -16L11 -13L9 -12Z', bone)
    p.p('M-11 8L-7 6L0 9L7 7L11 2L14 3L10 9L1 13L-8 10Z', t[0])
    p.l('M-9 4L-5 6L-2 6M7 3L12 -4', t[3], 1.7)
    p.l('M-12 -6L-10 -4M-13 -2L-10 0', t[1], 1.65)
  }
  p.p('M-11 10Q0 15 11 9L8 17Q0 21 -8 17Z', deep, ink, 2)
  p.l('M-7 12L-4 16M-1 14L2 17M5 13L8 15', brass[3], 2.4)
  cog(p, -6, 7, 6.8)
}
export function shell(p, s) {
  p.p('M-32 7L-24 10L-14 11L-7 14L6 14L15 11L25 11L27 11L17 16L6 18L-10 18L-22 14Z', t[1])
  p.l('M-15 13L-9 15M11 15L15 14', t[3], 1.9)
  for (const d of [-1, 1])
    p.group(
      0,
      0,
      0,
      () => {
        p.p('M28 -6L36 -8L34 1L39 4L30 9L23 7L27 1Z', t[0], ink, 1.65)
        p.p('M29 -6L34 -7L32 1L35 3L30 6L26 6Z', t[1])
        p.l('M29 -4L33 -5', t[4], 1.55)
        rivet(p, 31, 3, brass, 2.35)
      },
      d,
      1,
    )
  p.l('M-21 -7L-18 -10M-18 -5L-14 -9', t[4], 1.8)
  p.r(-24, 2, 3, 2, brass[3])
  p.r(-21, 5, 2, 2, t[0])
  p.r(-17, 2, 2, 2, t[0])
  p.l('M-8 14L-6 18M0 15V19M8 14L7 18', t[0], 1.45)
  if (!s.hurt && s.wave > 0.61) gleam(p, -23, -10, 0.68)
}
export function jacket(p, s) {
  p.p('M-16 -10L-9 -13L11 -11L16 -6L13 9L8 14L-14 12L-17 3Z', deep, ink, 2)
  p.p('M-16 -8L-11 -11L-7 -5L-10 11L-15 9Z M12 -8L15 -6L12 8L10 10Z', hot[1])
  p.l('M-9 -6L-13 5M12 -4L10 6', hot[3], 1.7)
  p.p('M3 -4Q-4 4 2 7Q7 9 9 3Q9 13 -1 11Q-12 4 3 -4Z', mint)
  gleam(p, 6, 2, 0.72)
  p.l('M-11 11L-4 13L6 13', hot[3], 2)
}
export function rabbitEars(p, s) {
  p.p('M-28 -10Q-40 -4 -54 -11L-47 -7L-40 -6L-45 -1Q-36 0 -27 -5Z', hot[0])
  p.l('M-29 -12L-33 -6 M-32 -13L-37 -7', hot[4], 1.65)
  p.l('M-22 -8L-25 -4', hot[3], 1.7)
  p.p('M-46 -19L-43 -17L-45 -2L-49 0L-49 -6Z', deep, ink, 1)
  p.l('M-47 -15L-48 -7', mint, 2.1)
  p.e(-44, -1, 3.7, 4, null, ink, 3.7)
  p.e(-44, -1, 3.7, 4, null, mint, 1.65)
  if (!s.hurt && s.wave > 0.7) gleam(p, -43, 1, 0.74)
}
export function rabbitFace(p, s) {
  p.l('M-19 7L-16 10M-14 8L-11 11', hot[4], 1.9)
  p.l('M17 -12L19 -10', hot[3], 2)
  p.p('M-23 -3L-24 3L-31 0L-30 -5Z', deep, ink, 1.8)
  rivet(p, -27, -1, tints.cs, 2.6)
  p.p('M-16 12L-12 15L-23 18Z', mint, ink, 1.25)
  if (!s.hurt && s.wave < -0.65) gleam(p, 24, -9, 0.95)
}
export function flyingShoe(p) {
  p.p('M44 -38L52 -38L54 -24L45 -25Z', deep, ink, 1.45)
  p.l('M46 -35L51 -35 M47 -31L51 -31', mint, 1.6)
  p.p('M55 -26L66 -27L70 -32L71 -27L66 -23L57 -22Z', mint)
  p.l('M59 -39L57 -34 M64 -40L62 -35', hot[0], 1.6)
  p.l('M26 -31L37 -32L33 -29L42 -30', hot[4], 1.55)
}

export function cobraHood(p, s, t) {
  p.p('M-19 23Q-39 15 -43 -7Q-47 -31 -22 -29Q-4 -27 4 -16L0 12Z', t[0], ink, 2.5)
  p.p('M-19 20Q-37 11 -41 -9Q-42 -29 -22 -27L-11 -21Z', brass[1])
  p.p('M-24 15Q-38 7 -39 -12Q-37 -27 -22 -25L-17 -17Z', brass[3])
  p.p('M-21 11L-35 -10L-29 -7L-32 -21L-19 -11Z', t[1], ink, 1.7)
  p.l('M-29 -17L-24 -10 M-35 -3L-25 7', t[3], 1.6)
  p.l('M-36 -14L-31 -21L-26 -22', bone, 2)
}
export function cobraCrown(p, s, t) {
  p.p('M-24 -1L-23 -11L-13 -20L1 -22L20 -14L12 -11L4 -13L-5 -11L-14 -14Z', t[0], ink, 1.7)
  p.l('M-21 -7L-13 -16L-3 -13L4 -17L16 -13', brass[2], 3)
  p.l('M-21 -9L-14 -16L-8 -16', brass[4], 1.4)
  jewel(p, 0, -17, 6, 7, tints.dart)
  p.l('M-17 -1L-20 3L-16 6M-11 2L-13 5', t[3], 2)
  p.l('M-9 7L-3 7M20 14L14 17', brass[4], 1.5)
  if (!s.hurt && s.wave > 0.55) gleam(p, -2, -20, 0.8)
}
export function scales(p, s, t, x, top) {
  for (let i = 0; i < 5; i++)
    p.group(-36 + i * 13, -10 + (i % 2) * 1.25, -0.18, () => {
      p.p('M-3 -2L2 -4L6 -1L2 2Z', i % 2 ? t[0] : t[3])
      p.l('M-1 -2L2 -3', t[4], 1.3)
    })
  p.l('M-34 -7L-26 -5M10 -6L17 -6M26 -11L29 -12', t[3], 1.6)
  p.l('M-27 -21L-20 -23M4 -19L13 -20M20 -22L28 -23', brass[4], 1.8)
  p.p('M-24 -20L-17 -24L-12 -18L-20 -17Z M13 -18L16 -24L22 -23L20 -18Z', t[1])
}
export function snakePendant(p, x, top, s, t) {
  const dx = x * 0.48 - 10
  p.group(dx, top + 20, s.tilt * 0.4, () => {
    p.p('M-10 -3L0 1L11 -2L9 2L2 8L-8 6Z', brass[1], ink, 1.8)
    p.l('M-9 0L1 4L10 -1', brass[3], 2)
    jewel(p, 3, 5, 5.6, 6, tints.dart)
  })
}
