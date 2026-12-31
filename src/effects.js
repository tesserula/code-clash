import { box, seeded, spark, letters, raster } from './pixels.js'
import { drawFighter } from './fighters.js'
import { impulse, weight, response } from './impulse.js'
const round = Math.round,
  abs = Math.abs,
  sin = Math.sin,
  cos = Math.cos,
  PI = Math.PI
const tau = PI * 2
export const white = '#fffdec',
  yellow = '#fff445',
  hot = '#ff7624',
  violet = '#ca68ff',
  aqua = '#5affe2',
  acid = '#ceff29',
  ink = '#001916'

// Scanline fills keep moving diagonals and hit sparks aligned to the pixel grid.
export function polygon(c, points, color) {
  let top = Infinity,
    bottom = -Infinity
  for (let i = 1; i < points.length; i += 2) {
    top = Math.min(top, points[i])
    bottom = Math.max(bottom, points[i])
  }
  c.fillStyle = color
  for (let y = round(top); y < round(bottom); y++) {
    let cuts = []
    for (let i = 0, j = points.length - 2; i < points.length; j = i, i += 2) {
      let a = points[i + 1],
        b = points[j + 1]
      if ((a <= y && b > y) || (a > y && b <= y))
        cuts.push(points[i] + ((points[j] - points[i]) * (y - a)) / (b - a))
    }
    for (let i = 0; i < cuts.length; i += 2) {
      if (cuts.length > 2 && i === 0) cuts.sort((a, b) => a - b)
      const p = round(cuts[i])
      c.fillRect(p, y, round(cuts[i + 1]) - p, 1)
    }
  }
}
function ray(c, x, y, a, start, end, width, color) {
  const dx = cos(a),
    dy = sin(a)
  polygon(
    c,
    [
      x + dx * end,
      y + dy * end,
      x + dx * start + dy * width,
      y + dy * start - dx * width,
      x + dx * start - dy * width,
      y + dy * start + dx * width,
    ],
    color,
  )
}
export function disk(c, x, y, r, col, ratio = 1) {
  const h = round(r * ratio)
  if (h < 1) {
    box(c, x - r, y, 2 * r + 1, 1, col)
    return
  }
  for (let i = -h; i <= h; i++) {
    const width = round(r * Math.sqrt(Math.max(0, 1 - (i * i) / (h * h))))
    box(c, x - width, y + i, 2 * width + 1, 1, col)
  }
}
function ring(c, x, y, r, col, width = 1) {
  for (let i = 0; i < r * 5; i++) {
    const a = (tau * i) / (r * 5)
    box(c, x + cos(a) * r, y + sin(a) * r, width, width, col)
  }
}

export function swoosh(c, x, y, d, size, t, color, kind = 'flat') {
  const alpha = c.globalAlpha
  c.save()
  c.translate(round(x), round(y))
  c.scale(d, 1)
  const high = kind === 'upper'
  for (let k = 0; k < 3; k++) {
    c.globalAlpha = alpha * (1 - t * 0.54)
    const p = []
    const radius = (size - k * 5) * (1 + t * 0.08)
    for (let i = 0; i <= 18; i++) {
      const f = i / 18
      const a = high ? 1.8 - t * 1.9 - f * 1.68 : -1.34 + t * 1.1 + f * 1.72
      const r = radius + 0.08 * radius * sin(f * PI)
      p.push(r * cos(a), r * sin(a) * (sin(a) > 0 ? (size > 90 ? 0.375 : 0.52) : high ? 0.94 : 0.68))
    }
    for (let i = 18; i >= 0; i--) {
      const f = i / 18
      const a = high ? 1.8 - t * 1.9 - f * 1.68 : -1.34 + t * 1.1 + f * 1.72
      const r = radius + (0.08 * radius - [3, 7, 3][k]) * sin(f * PI)
      p.push(r * cos(a), r * sin(a) * (sin(a) > 0 ? (size > 90 ? 0.375 : 0.52) : high ? 0.94 : 0.68))
    }
    polygon(c, p, [yellow, color, white][k])
  }
  c.restore()
}

// The contact star is drawn over the fighters. The wave, streaks and
// silhouette accents are drawn behind them so a kick stays legible.
function pressure(c, e, t) {
  const shield = e.type === 'parry' || e.type === 'block'
  const r = seeded(e.seed + 413),
    power = weight(e)
  const x = e.x,
    y = -e.y,
    d = e.dir
  const radius = (0.65 + power * 0.38) * (19 + 88 * (1 - (1 - t) ** 2))
  const tint = shield ? aqua : e.final ? hot : e.color
  c.save()
  c.translate(round(x), round(y))
  c.scale(d, 1)
  if (t < 0.44 && power > 0.39) {
    c.globalAlpha = Math.min(1, 0.8 - t * 1.76)
    const q = 1 - t * 2
    for (let i = 0; i < 11; i++) {
      const a = (r() - 0.5) * 2.41
      const start = 20 + 36 * t
      ray(c, 0, 0, a, start, start + (r() * 47 + 21) * power * q, (2 + 3 * r()) * q, i % 4 ? tint : white)
    }
  }
  if (power > 0.52) {
    c.globalAlpha = (1 - t) ** 1.45 * (shield ? 1 : 0.94)
    for (let j = 0; j < 2; j++) {
      const x1 = radius * (j ? 0.39 : 0.68)
      const height = radius * (j ? 0.75 : 0.81)
      const w = Math.max(1, round((1 - t) * (j ? 2 : 4)))
      for (let i = -0.9; i <= 0.9; i += 1 / height) {
        const xx = round(x1 * Math.sqrt(1 - i * i) + (j ? -11 : 4)),
          yy = round(height * i)
        if (j && Math.sin(yy * 0.21 + t * 7) < 0.48) continue
        box(c, xx, yy, w, 1, j ? white : tint)
        if (!j) box(c, xx + w, yy, 1, 1, white)
      }
    }
  }
  c.restore()
}

function impact(c, e, t) {
  const r = seeded(e.seed)
  const shield = e.type === 'parry' || e.type === 'block'
  const s = e.final ? 1.22 : e.light ? 0.65 : e.ex ? 1.18 : e.damage < 9 ? 0.74 : 1
  const color = shield ? aqua : e.armor ? '#ffd159' : yellow
  const x = e.x,
    y = -e.y
  if (shield) {
    const radius = 11 + 36 * (1 - (1 - t) ** 2)
    c.save()
    c.globalAlpha = 1 - t
    const point = (i, r) => [x + cos((i * PI) / 3) * r * 0.78, y + sin((i * PI) / 3) * r]
    for (let j = 0; j < 6; j++)
      polygon(
        c,
        [
          ...point(j, radius),
          ...point(j + 1, radius),
          ...point(j + 1, radius - 3),
          ...point(j, radius - 3),
        ],
        j % 2 ? aqua : white,
      )
    if (e.type === 'parry') ring(c, x, y, radius + 12, white)
    c.restore()
  }
  if (t > 0.59) return
  const spike = (1 - t * 1.6) * s,
    punch = shield ? 0.71 : 1
  for (let i = 0; i < 15; i++) {
    const a = i * 2.4 + 0.18
    const towardFace = sin(a) < -0.22 && cos(a) * e.dir > 0.26
    const base = (22 + r() * 24) * punch * (i % 3 ? 1 : 1.28) * s * (towardFace ? 0.51 : 1)
    const width = spike * (i % 2 ? 5.5 : 7.5)
    const len = (0.91 + Math.min(0.19, t * 1.59)) * base
    const start = base * t * 0.88
    if (!e.light && t < 0.26) ray(c, x, y, a, start, len + 2, width + 1, '#40212c9e')
    ray(c, x, y, a, start, len, width, i % 4 ? color : e.color)
    if (t < 0.37) ray(c, x, y, a, start, len * 0.72, width * 0.67, white)
  }
  if (t < 0.4) {
    disk(c, x, y, 17 * spike, color)
    disk(c, x, y, 13 * spike, white)
    if (e.final || e.ex) ring(c, x, y, 20 + t * 93, white, 2)
  }
}

function sparks(c, e, t) {
  const r = seeded(e.seed + 3159)
  const shield = e.type === 'block' || e.type === 'parry' || e.armor
  const shatter = e.type === 'break'
  const n = shatter ? 23 : e.ex || e.final ? 32 : e.light ? 10 : 21
  const size = e.light ? 0.72 : e.ex ? 1.35 : 1
  const fade = 1 - t
  for (let j = 0; j < n; j++) {
    const a = r() * tau
    const f = 1 - fade ** 1.48
    const dist = (18 + r() * 58) * size * (0.16 + 0.84 * f)
    const drift = e.dir * (shield ? -1 : 1) * ((9 + r() * 21) * f)
    const x = e.x + cos(a) * dist + drift
    let y = -e.y + (sin(a) - 0.33) * dist + 48 * t * t
    const col = (
      shatter
        ? [aqua, '#72baff', white]
        : shield
          ? [aqua, white, e.color]
          : [yellow, white, e.color, hot, aqua]
    )[j % (shatter || shield ? 3 : 5)]
    const width = (2 + r() * 3.1) * Math.sqrt(fade)
    if (y > 0) y = -y * 0.33
    if (width < 0.77) continue
    if (shatter) {
      const k = width * 1.66,
        dx = k * cos(j + t * 7)
      polygon(c, [x, y - k, x + dx, y + k * 0.34, x - dx * 0.66, y + k], col)
    } else if (j % 4 === 0) ray(c, x, y, a, 0, width * 3.4, width * 0.64, col)
    else if (j % 4 === 1 && t > 0.2) spark(c, x, y, round(width * 0.72), col, false)
    else box(c, x, y, width, width, col)
  }
}
const soils = [
  ['#b7ff55', '#69bf3a', '#e3ffad'],
  ['#fc78cb', '#7888f5', '#fbe9ff'],
  ['#ffb062', '#a65837', '#ffe695'],
  ['#dcfaff', '#72c6e2', '#ffffff'],
  ['#ffbf27', '#ff571c', '#fffc95'],
]
function debris(c, e, t) {
  const rng = seeded(e.seed)
  const palette = soils[e.stage] || soils[0]
  const wall = e.type === 'wall'
  const size = e.slam || wall ? 1.46 : e.type === 'dash' ? 1.13 : 0.82
  const dist = 1 - (1 - t) ** 2
  c.save()
  c.translate(round(e.x), wall ? -round(e.y) : 0)
  if (wall) c.rotate(e.dir * PI * 0.5)
  if (e.slam || wall) {
    const r = (15 + dist * 56) * size
    c.globalAlpha = (1 - t) ** 1.46
    for (let k = -1; k <= 1; k += 2) {
      polygon(c, [k * r, 0, k * r * 0.39, 3, k * r * 0.45, 0, k * r * 0.31, -4], palette[2])
      polygon(c, [k * 19, -1, k * (25 + 27 * dist), -21 * dist, k * (27 + 17 * dist), 0], palette[0])
    }
  }
  for (let j = 0; j < (e.slam ? 24 : 11); j++) {
    const d = j % 2 ? 1 : -1
    const x = d * (12 + rng() * 35 * dist * size)
    const h = -(6 + rng() * 20) * 4 * t * (1 - t) * size
    const w = (2 + rng() * 5) * (1 - t)
    c.globalAlpha = 0.9 * (1 - t)
    if (j % 3) box(c, x, h - 2, w, 2 + (j % 3), palette[j % 3])
    else if (t < 0.72) disk(c, x, h * 0.19 - 1, Math.max(1, w * 1.38), palette[2], 0.51)
  }
  c.restore()
}

const gears = [[], []]
function gear(c, x, y, age, ex) {
  const key = Math.floor(age / 2) % 20
  const slots = gears[Number(ex)]
  if (!slots[key]) {
    slots[key] = raster(44, 44, (p) => {
      p.group(22, 22, (key * PI) / 10, () => {
        const color = ex ? acid : white
        for (let i = 0; i < 18; i++) p.group(0, 0, (i * PI) / 9, () => p.p('M-3 -16L0 -21L3 -16Z', color))
        p.e(0, 0, 17, 17, color)
        p.e(0, 0, 14, 14, ink)
        p.p('M-9 -9H4Q12 -9 9 -1L6 1L10 7H6L2 2H-2V5H1V9H-10V5H-7V-5H-9Z', color)
        p.r(-2, -5, 7, 4, ink)
        for (let i = 0; i < 4; i++) p.group(0, 0, i * PI * 0.5, () => p.e(0, -15, 1.5, 1.5, ink))
      })
    })
  }
  c.drawImage(slots[key], -22, -22)
}
function lightning(c, x, y, color, shift) {
  let old = 0
  for (let i = 0; i < 9; i++) {
    const k = i === 8 ? 0 : round(sin(i * 6.43 + shift * 1.4 + i * 4.1) * 11)
    const y0 = y + i * 17
    polygon(c, [x + old - 7, y0, x + old + 6, y0, x + k + 7, y0 + 17, x + k - 6, y0 + 17], color)
    polygon(c, [x + old - 3, y0, x + old + 2, y0, x + k + 3, y0 + 17, x + k - 2, y0 + 17], white)
    old = k
  }
}

export function spell(c, p, game) {
  const player = game.players[p.owner],
    style = p.style,
    color = player.ref.color
  const x = round(p.x),
    y = -round(p.y),
    a = p.age,
    d = p.dir
  if (p.delay > 0) {
    c.save()
    c.globalAlpha = 0.6 + 0.32 * sin(p.delay * 0.65)
    if (style === 'delay' || style === 'steps') {
      const w = round(p.r + 3)
      box(c, x - w, -3, w * 2, 3, color)
      box(c, x - w - 1, -7, 2, 6, white)
      box(c, x + w, -7, 2, 6, white)
      if (style === 'delay') {
        spark(c, x, -111, 5, color, true)
        polygon(c, [x - 6, -32, x + 6, -32, x, -22], yellow)
      }
    }
    if (style === 'beam') box(c, p.source, y, d * 460, 1, color)
    if (style === 'portal') ring(c, x, y, 16, color, 3)
    c.restore()
    return
  }
  c.save()
  c.translate(x, y)
  c.scale(d, 1)
  if (p.ex && style !== 'beam' && style !== 'delay' && style !== 'steps') c.scale(1.2, 1.2)
  if (p.vx && style !== 'meteor') {
    c.save()
    c.globalAlpha = 0.48
    const trail = p.returning ? 1 : -1
    polygon(c, [0, -p.h * 0.76, 0, p.h * 0.75, trail * (p.ex ? 66 : 38), 0], color)
    box(c, trail * 30, -10, trail * 11, 2, color)
    box(c, trail * 21, 9, trail * 17, 1, white)
    c.restore()
  }
  switch (style) {
    case 'wheel':
      gear(c, x, y, a, p.ex)
      break
    case 'clone':
      c.globalAlpha = 0.76
      drawFighter(c, 'go', 'walk', Math.floor(a / 2), 0, 23, 0.6)
      c.globalAlpha = 1
      break
    case 'beam':
      box(c, -215, -p.h, 445, p.h * 2, color)
      box(c, -215, -p.h * 0.5, 445, p.h, white)
      for (let i = 0; i < 14; i++)
        box(c, -205 + ((a * 12 + i * 33) % 427), (i % 2 ? 1 : -1) * (p.h + 4), 17, 2, acid)
      break
    case 'delay':
      for (let i = -1; i <= 1; i++) lightning(c, i * 11, -80, i === 0 ? white : color, a + i)
      disk(c, 0, 68, 28, white, 0.25)
      break
    case 'steps': {
      const h = p.h * 2.45
      const points = [
        -22,
        p.h,
        -17,
        -12,
        -11,
        0,
        -8,
        -h * 0.78,
        0,
        -h * 0.45,
        8,
        -h * 0.65,
        12,
        0,
        19,
        -h * 0.25,
        22,
        p.h,
      ]
      polygon(c, points, color)
      polygon(c, [-15, p.h, -5, -13, 2, 1, 10, -29, 16, p.h], yellow)
      disk(c, 1, p.h - 5, 16, white, 0.45)
      break
    }
    case 'meteor':
      polygon(c, [-41, -54, -19, 0, 14, 5, -9, -46, -14, -23], color)
      disk(c, 0, 0, 19, color)
      disk(c, 0, 0, 15, white)
      disk(c, 7, -5, 13, '#4840b5')
      spark(c, 6, -9, 3, yellow, true)
      break
    case 'quake':
      polygon(c, [-32, 11, 6, -16, 8, -7, 19, -19, 25, 11], color)
      polygon(c, [-20, 10, 16, -10, 17, 10], white)
      box(c, -30, -5, 6, 4, color)
      break
    case 'sand':
      for (let i = 0; i < 12; i++) {
        const w = 10 + i + 4 * sin(a * 0.43 + i * 0.7)
        const q = 4 * cos(a * 0.2 + i * 0.46)
        box(c, -w + q, 28 - i * 5, w * 2, 3, i % 3 ? color : white)
        box(c, q + w + 3, 28 - i * 5, 4, 3, yellow)
      }
      break
    case 'drain':
      polygon(c, [-15, -4, -8, -13, 8, -13, 15, -4, 0, 14], white)
      polygon(c, [-12, -3, -6, -11, 6, -11, 12, -3, 0, 11], color)
      polygon(c, [-8, -4, 0, 9, 3, -4], hot)
      spark(c, 5, -8, 3, white)
      break
    case 'homing':
    case 'tri':
    case 'fangs':
      c.rotate(Math.atan2(p.vy, p.vx * d))
      polygon(c, [-17, -9, 16, 0, -17, 10, -9, 0], color)
      polygon(c, [-10, -4, 14, 0, -10, 4, -5, 0], style === 'fangs' ? yellow : white)
      break
    default: {
      const col = style === 'spread' ? ['#8bfd4f', '#ff4756', '#cb59ff'][p.tag] : color
      const r = p.r + (a % 4 === 0 ? 2 : 0)
      disk(c, 0, 0, r, col)
      disk(c, 2, 0, r * 0.62, white)
      if (style === 'bounce') {
        c.rotate(a * 0.32)
        box(c, -6, -1, 12, 3, ink)
        box(c, -1, -6, 3, 12, ink)
      }
      if (style === 'lazy' || style === 'portal') ring(c, 0, 0, r + 4, col, 1)
      break
    }
  }
  c.restore()
}

function moonTrail(c, x, y, d, t) {
  c.save()
  c.translate(round(x), round(y))
  c.scale(d, 1)
  const tail = t * 14
  c.translate(round(tail), 0)
  polygon(
    c,
    [
      0, -2, -42, -1, -86, -7, -119, -19, -138, -33, -128, -46, -103, -54, -68, -54, -89, -52, -110, -45,
      -117, -35, -108, -27, -65, -14,
    ],
    aqua,
  )
  polygon(
    c,
    [-37, -6, -94, -10, -118, -19, -131, -27, -133, -35, -124, -41, -126, -33, -113, -26, -96, -20],
    yellow,
  )
  polygon(
    c,
    [
      4, -6, -36, -8, -79, -20, -99, -31, -104, -38, -98, -44, -82, -46, -91, -40, -90, -34, -69, -22, -25,
      -10,
    ],
    yellow,
  )
  polygon(c, [3, 0, -43, -3, -101, -20, -113, -26, -108, -20, -76, -10, -40, -2], white)
  polygon(c, [-63, -27, -75, -36, -105, -37, -83, -33], aqua)
  for (let i = 0; i < 8; i++)
    box(c, -74 - i * 8, -4 - (i % 3) * 13 - i * 4, 11, 1, i % 3 === 0 ? white : '#ff4792')
  c.restore()
}
function sword(c, x, y, d, t, color) {
  c.save()
  c.translate(round(x), round(y))
  c.scale(d, 1)
  c.rotate(-1.35 + t * 1.92)
  polygon(
    c,
    [
      28, -4, 47, -5, 47, -16, 54, -16, 57, -10, 92, -9, 114, 0, 92, 9, 57, 10, 54, 16, 47, 16, 47, 4, 28,
      4,
    ],
    ink,
  )
  polygon(c, [50, -7, 91, -7, 109, 0, 91, 7, 50, 7], white)
  polygon(c, [52, -3, 91, -5, 109, 0, 90, 4, 51, 6], color)
  box(c, 29, -2, 19, 5, yellow)
  box(c, 49, -14, 5, 28, hot)
  box(c, 51, -13, 3, 26, yellow)
  for (let i = 0; i < 2; i++) {
    box(c, 60 + i * 10, -1, 7, 2, white)
    box(c, 62 + i * 10, -3, 2, 7, white)
  }
  c.restore()
}
export class Effects {
  constructor() {
    this.list = []
    this.shake = 0
    this.light = 0
    this.tick = 0
    this.poseTime = 0
    this.pulse = null
    this.ghosts = []
  }
  add(e, match) {
    const color = match.players[e.side].ref.color
    const impact = ['hit', 'parry', 'block', 'break'].includes(e.type)
    if (!match.trainingTarget && e.type === 'hit' && !e.light && !e.armor && e.damage > 9) {
      const target = match.players[1 - e.side]
      this.list.push({
        type: 'emblem',
        id: target.ref.id,
        text: target.ref.short,
        color: target.ref.color,
        x: target.x,
        y: target.y + (target.ref.id === 'rust' ? 64 : 83),
        dir: e.dir,
        remaining: 31,
        life: 31,
      })
    }
    if (impact || e.type === 'wall' || e.slam) {
      const pulse = impulse(e, this.tick)
      if (!this.pulse || this.pulse.tick !== this.tick || pulse.force >= this.pulse.force)
        this.pulse = pulse
      this.shake = Math.max(this.shake, weight(e) * 3.1)
      this.light = impact ? (e.final ? 0.12 : e.ex ? 0.16 : e.light ? 0.028 : 0.064) : 0
    }
    const life = impact
      ? e.final
        ? 29
        : e.ex
          ? 26
          : e.light
            ? 15
            : 21
      : e.type === 'super'
        ? 27
        : e.slam
          ? 25
          : 17
    if (impact || ['jump', 'land', 'wall', 'dash', 'release', 'super', 'cast'].includes(e.type))
      this.list.push({
        ...e,
        under:
          e.type === 'hit' &&
          !e.projectile &&
          e.style === 'dash' &&
          Math.abs(e.x - match.players[e.side].x) > 50,
        stage: match.stage || 0,
        impact,
        color,
        remaining: life,
        life,
        seed: (this.tick * 313 + e.side * 113 + e.x * 71) >>> 0,
      })
  }
  update(match) {
    this.tick++
    if (!match.freeze) this.poseTime++
    this.shake *= 0.79
    this.light *= 0.57
    this.list = this.list.filter((e) => --e.remaining > 0)
    this.ghosts = this.ghosts.filter((g) => --g.t > 0)
    for (const p of match.players) {
      if (
        this.tick % 3 === 0 &&
        (p.dash || (p.move?.drive && p.move.f >= p.move.start && p.move.f < p.move.start + p.move.active))
      ) {
        this.ghosts.push({
          id: p.ref.id,
          pose: p.dash ? 'dash' : 'rush',
          x: p.x,
          y: p.y,
          dir: p.dir,
          t: 10,
        })
      }
    }
  }
  camera(reduced) {
    return response(this.pulse, this.tick, reduced)
  }
  focus(c, x, y, w, h, burst) {
    if (!burst) return
    const r = seeded(this.pulse.tick * 93)
    c.save()
    c.globalAlpha = burst
    box(c, 0, 0, w, h, '#08061ea6')
    const limit = Math.max(w, h)
    for (let i = 0; i < 43; i++) {
      const a = (i * tau) / 43
      const near = 62 + r() * 91 + (1 - burst) * 123
      const far = limit * 1.26
      ray(c, x, y, a, far, near, r() * 17 + 4, i % 3 ? '#ffae303c' : '#fff58c83')
    }
    c.restore()
  }
  behind(c, match) {
    for (const e of this.list) if (e.impact && e.type !== 'break') pressure(c, e, 1 - e.remaining / e.life)
    for (const p of match.players) {
      const m = match.phase === 'ko' && match.end < 7 ? p.finishMove : p.move
      if (m?.style === 'dash' && m.f >= m.start && m.f < m.start + m.active + 3)
        moonTrail(c, p.x, -p.y, p.dir, (m.f - m.start) / m.active)
    }
    for (const g of this.ghosts) {
      c.globalAlpha = g.t * (g.id === 'moonbit' ? 0.016 : 0.043)
      drawFighter(c, g.id, g.pose, 0, g.x, -g.y, 1, g.dir)
    }
    c.globalAlpha = 1
    for (const p of match.players) {
      if (p.meter >= 100) {
        for (let n = 0; n < 7; n++) {
          const z = (this.tick + n * 19) % 60
          const x = p.x + cos(n * 47 + z * 0.01) * 36
          box(c, x, -p.y - z, 1 + (z % 2), 3, z % 3 === 0 ? white : yellow)
        }
      }
      if (p.guard || p.armor) {
        c.save()
        c.translate(round(p.x), -round(p.y + 31))
        c.scale(p.dir, 1)
        c.globalAlpha = 0.34
        const col = p.armor ? yellow : p.parry ? white : aqua
        polygon(c, [20, -38, 37, -32, 46, -10, 46, 10, 37, 33, 19, 36, 29, 14, 29, -8], col)
        c.globalAlpha = 1
        polygon(
          c,
          [20, -38, 37, -32, 46, -10, 46, 10, 37, 33, 19, 36, 34, 29, 43, 9, 43, -10, 34, -29],
          col,
        )
        c.restore()
      }
    }
  }
  // The leading foot stays sharply outlined against a side-kick's white core.
  contact(c, p) {
    for (const e of this.list) if (e.under && e.side === p.side) impact(c, e, 1 - e.remaining / e.life)
  }
  front(c, match) {
    for (const p of match.players) {
      const m = match.phase === 'ko' && match.end < 7 ? p.finishMove : p.move
      if (!m || m.f < m.start) continue
      const t = (m.f - m.start) / (m.active + 3)
      if (t > 1) continue
      const x = p.x,
        y = -p.y - 35,
        d = p.dir,
        col = p.ref.color
      if (m.style === 'slash') sword(c, x, y, d, t, col)
      if (m.kind === 'heavy' || m.kind === 'finish' || m.style === 'upper' || m.style === 'slash') {
        swoosh(
          c,
          x,
          y,
          d,
          m.style === 'slash' ? 99 : 72,
          t,
          col,
          m.style === 'upper' || m.kind === 'heavy' ? 'upper' : 'flat',
        )
      } else if (m.drive) {
        if (m.style === 'dash') continue
        if (m.style === 'steam') {
          for (let i = 0; i < 11; i++) {
            const z = (m.f * 3 + i * 7) % 64
            c.globalAlpha = 1 - z / 70
            disk(c, x + d * (36 + z * 0.53 + sin(i) * 14), y - z + 9, 7 + z * 0.11, i % 4 ? white : hot)
          }
          c.globalAlpha = 1
        } else {
          swoosh(c, x, y + 2, d, 75, t, col)
          for (let j = 0; j < 4; j++)
            box(c, x - d * (33 + j * 8), y + j * 8, d * 29, 2, j % 2 ? yellow : col)
        }
      } else if (!m.style) {
        box(c, x + 15 * d, y - 3, 31 * d, 2, white)
        box(c, x + 25 * d, y + 5, 25 * d, 1, col)
      }
    }
    for (const p of match.bolts) spell(c, p, match)
    for (const e of this.list) {
      const t = 1 - e.remaining / e.life
      if (e.type === 'emblem') {
        const x = round(e.x + (10 + t * 55) * e.dir),
          y = round(-e.y - 12 - t * 135 + 91 * t * t)
        c.save()
        c.globalAlpha = Math.min(1, (1 - t) * 2.6)
        c.translate(x, y)
        for (let j = 0; j < 3; j++) {
          const offset = (j - 1) * 6
          polygon(
            c,
            [
              -e.dir * 6,
              offset,
              -e.dir * 17,
              offset + 4,
              -e.dir * 31,
              offset + 15,
              -e.dir * 17,
              offset + 2,
            ],
            j === 1 ? aqua : e.color,
          )
        }
        if (e.id === 'rust') {
          gear(c, x, y, round(-e.dir * t * 18 + 36), false)
        } else {
          const w = e.text.length * 6 + 5
          c.rotate(e.dir * (0.3 - t * 0.8))
          box(c, -w / 2 - 1, -7, w + 2, 15, ink)
          box(c, -w / 2, -6, w, 13, e.color)
          letters(c, e.text, 0, -3, 1, ink, 'center')
        }
        c.restore()
      } else if (e.impact) {
        if (!e.under && e.type !== 'break') impact(c, e, t)
        sparks(c, e, t)
      } else if (e.type === 'wall' || e.type === 'land' || e.type === 'jump' || e.type === 'dash') {
        debris(c, e, t)
      } else if (e.type === 'super' || e.type === 'cast') {
        const r = seeded(e.seed)
        if (e.type === 'super') {
          for (let i = 0; i < 18; i++)
            ray(
              c,
              e.x,
              -e.y,
              i * 0.35,
              38 + t * 12,
              59 + r() * t * 63,
              1 + r() * 3,
              i % 2 ? white : e.color,
            )
        } else {
          c.globalAlpha = 1 - t
          ring(c, e.x + e.dir * 30, -e.y, 3 + t * 31, e.color, 2)
          c.globalAlpha = 1
        }
      }
    }
  }
}
