import { surface, box, seeded } from './pixels.js'
import { polygon, disk } from './effects.js'
const round = Math.round,
  sin = Math.sin,
  cos = Math.cos
const clamp = (x, lo, hi) => Math.max(lo, Math.min(x, hi))

// Distances are fractions of the movement of a point on the fighting plane.
// The extended canvas lets the camera follow a corner without stretching the art.
export class Planes {
  constructor(w, h, y, menu) {
    this.view = w
    this.h = h
    this.y = y
    this.menu = menu
    this.pad = menu ? 30 : 138
    this.span = w + 2 * this.pad
    this.layers = []
  }
  at(u) {
    return this.pad + round(u * this.view)
  }
  layer(z) {
    const bitmap = surface(this.span, this.h + 36)
    this.layers.push({ z, bitmap })
    return bitmap.getContext('2d')
  }
  live(z, paint) {
    this.layers.push({ z, paint })
  }
  finish() {
    this.layers.sort((a, b) => a.z - b.z)
  }
  draw(c, t, camera = {}, front = false) {
    const { view: w, y, menu, span } = this
    const { pan = 0, offset = 0, raise = 0, zoom = 1, sx = 0, sy = 0, push = 0, still = false } = camera
    const drift = menu ? sin(t * 0.31) * 13 + sin(t * 0.75) * 3 : 0
    const scale = clamp(zoom - 1, -0.16, 0.16)
    for (const { z, bitmap, paint } of this.layers) {
      if (front !== z > 1.01) continue
      const near = z >= 0.95
      const shift = near ? offset : pan + drift
      // Snap screen coordinates to pixels. Changing the camera never resamples
      // the silhouettes through bilinear filtering.
      const amount = still ? 0 : round((scale * (near ? 0.7 : 0.48) + push) * z * 100) / 100
      const k = 1 + amount
      const dx = still
        ? 0
        : clamp(shift * z + sx * (0.18 + 0.82 * z), -(span * k - w) / 2 + 1, (span * k - w) / 2 - 1)
      const lift = near ? 0 : raise * 4 * z * (1 - z)
      const dy = still || !z ? 0 : lift + sy * (0.25 + z * 0.75)
      c.save()
      c.translate(round(w / 2 - (span / 2) * k + dx), round(dy - y * amount))
      if (amount) c.scale(k, k)
      if (bitmap) c.drawImage(bitmap, 0, 0)
      else paint(c, t)
      c.restore()
    }
  }
}

const surfaces = [
  ['#0c583b', '#198543', '#6acf27', '#aafa43', '#073d2e', '#9cff54'],
  ['#252050', '#322867', '#493771', '#bf509a', '#171034', '#7ddef8'],
  ['#6a2e41', '#9a473d', '#c76544', '#ee9550', '#361b33', '#ffb461'],
  ['#4ba9cf', '#6fd3e3', '#97e3f8', '#cdf7ff', '#377baf', '#e6ffff'],
  ['#502131', '#6a2731', '#863139', '#d95826', '#2a1321', '#ffab41'],
]

// Tops of the five arenas share a single perspective grid. Each material has
// its own joints, glints and edge treatments. Foot level is y, not the lip.
export function deck(c, w, y, stage, menu) {
  const [far, mid, near, lip, gap, hi] = surfaces[stage]
  const back = y - (menu ? 8 : 12),
    front = y + (menu ? 4 : 6),
    rng = seeded(stage * 830 + 145)
  const center = w / 2
  box(c, 0, back - 2, w, 3, gap)
  box(c, 0, back - 1, w, 1, lip)
  const g = c.createLinearGradient(0, back, 0, front)
  g.addColorStop(0, far)
  g.addColorStop(0.57, mid)
  g.addColorStop(1, near)
  box(c, 0, back, w, front - back, g)
  if (stage === 1 || stage === 2 || stage === 4) {
    const spacing = [0, 47, 35, 0, 49][stage]
    for (let x = -spacing; x < w + spacing; x += spacing) {
      const dx = (center - x) * 0.16
      const start = x + dx
      polygon(c, [start, back, start + 1, back, x + 2, front, x, front], gap)
      polygon(c, [start + 1, back, start + 2, back, x + 3, front, x + 2, front], lip + '9e')
      if (stage === 1) {
        box(c, x + dx * 0.71 + 4, back + 3, 9, 1, hi)
        box(c, x + dx * 0.1 + 6, front - 3, 4, 2, gap)
        box(c, x + dx * 0.1 + 6, front - 3, 3, 1, hi)
        box(c, x + dx * 0.06 + 17, front - 2, 18, 1, lip)
      } else if (stage === 2) {
        for (let i = 0; i < 3; i++) box(c, x + 6 + dx * 0.29 + i * 6, front - 4, 2, 1, gap)
        box(c, start + 6, back + 1, 2, 1, lip)
      } else {
        box(c, x + 4 + dx * 0.54, back + 7, 10, 1, '#ff8428')
        box(c, x + 14 + dx * 0.54, back + 6, 7, 1, '#ffb73b')
        if (x % 2) box(c, x + dx * 0.75, back + 1, 4, 4, lip)
      }
    }
    if (stage !== 4)
      for (const v of [0.18, 0.48]) {
        box(c, 0, back + (front - back) * v, w, 1, gap + 'd0')
        box(c, 0, back + (front - back) * v + 1, w, 1, lip + '75')
      }
  }
  for (let i = 0; i < w * 0.76; i++) {
    const y0 = round(back + rng() * (front - back - 1)),
      x = rng() * w
    const len = rng() * (stage === 2 || stage === 3 ? 18 : 6) + 1
    box(c, x, y0, len, 1, (rng() > 0.53 ? hi : gap) + (stage === 0 ? '54' : '45'))
    if (stage === 3 && i % 11 === 0) box(c, x + 3, y0 - 1, 2, 2, hi)
  }
  if (stage === 0) {
    for (let i = 0; i < w; i += 3) {
      const h = round(1 + rng() * 4)
      box(c, i, back - h, 2, h, rng() > 0.75 ? '#5ebe31' : '#156537')
      if (i % 5 === 0) box(c, i + 1, back - h, 1, 2, hi)
      if (i % 3 === 0 && rng() > 0.72) box(c, i, front - 2, 3, 2, lip)
    }
  }
  if (stage === 3)
    for (let x = 0; x < w; x += 15 + round(rng() * 24)) {
      polygon(c, [x, back + 1, x + 10, back + 1, x - 8, front - 1, x - 23, front - 1], hi + '50')
    }
  box(c, 0, front - 1, w, 1, lip)
}
export function haze(c, w, y, h, col) {
  const g = c.createLinearGradient(0, y - h, 0, y)
  g.addColorStop(0, col + '00')
  g.addColorStop(0.78, col + '9c')
  g.addColorStop(1, col + 'b5')
  box(c, 0, y - h, w, h, g)
}

// These foreground elements sit in front of the platform and stay below
// the fighters' ankles, even when the camera pans into a corner.
export function foreground(s, stage) {
  const w = s.span,
    y = s.y + (s.menu ? 4 : 6),
    r = seeded(stage * 53 + 251)
  const c = s.layer(1.16)
  for (let j = 0; j < 2; j++) {
    c.save()
    if (j) {
      c.translate(w, 0)
      c.scale(-1, 1)
    }
    const max = s.pad + (s.menu ? 43 : 78)
    for (let x = -5; x < max; x += 5 + round(r() * 11)) {
      const edge = 1 - Math.max(0, (x - s.pad) / (max - s.pad))
      const h = round((7 + 13 * r()) * edge),
        yy = y + 27 - h
      if (stage === 0) {
        disk(c, x, yy + 11, 14, '#001c19', 0.97)
        for (let n = 0; n < 4; n++) {
          const d = n % 2 ? 1 : -1,
            k = (7 + r() * 14) * edge
          polygon(c, [x, yy + 14, x - 2, yy + 3, x + d * k, yy + 8 - k, x + 4, yy + 12], '#064332')
          polygon(c, [x, yy + 9, x - 2, yy + 1, x + d * k, yy + 8 - k], '#0f7144')
        }
        box(c, x - 1, yy + 7, 6, 13, '#002520')
      } else if (stage === 1) {
        if (x % 3) continue
        box(c, x, yy, 32, 45, '#0a0c24')
        box(c, x + 3, yy, 28, 2, '#784790')
        for (let k = 0; k < 4; k++) box(c, x + 6 + k * 4, yy + 5, 2, 12, k % 2 ? '#272453' : '#514b90')
        box(c, x + 24, yy + 5, 4, 2, '#e85e96')
      } else if (stage === 2) {
        if (x % 4) continue
        box(c, x - 6, yy, 14, 42, '#180f29')
        box(c, x - 5, yy, 3, 20, '#552236')
        disk(c, x + 1, yy, 8, '#b65340', 0.25)
        for (let k = 0; k < 3; k++) box(c, x - 8, yy + 4 + 3 * k, 18, 2, '#793845')
      } else {
        const ice = stage === 3
        polygon(c, [x - 12, y + 38, x, yy - 5, x + 8, yy - 1, x + 11, y + 38], ice ? '#143160' : '#170c1d')
        polygon(c, [x - 12, y + 38, x, yy - 5, x + 2, yy + 4, x - 3, y + 38], ice ? '#1d629a' : '#441525')
        polygon(c, [x - 3, yy + 4, x, yy - 5, x + 8, yy - 1], ice ? '#76d2ee' : '#bb4026')
      }
    }
    c.restore()
  }
  if (s.menu) return
  const specks = Array.from({ length: stage === 3 ? 20 : 9 }, () => [r() * w, r() * s.y, r() * 28])
  s.live(1.12, (c, t) => {
    for (const [x, a, m] of specks) {
      if (stage === 3) {
        const px = (x + t * 18 + sin(m + t) * 10) % w,
          py = (a + t * (26 + m)) % s.y
        box(c, px, py, 2, 2, '#ecffffb0')
        box(c, px - 1, py - 1, 2, 2, '#abebff7f')
      } else if (stage === 4 || stage === 0) {
        const px = x + sin(t * 1.5 + m) * 9,
          py = y - ((a + t * (12 + m * 0.4)) % (stage ? 186 : 92))
        c.globalAlpha = 0.28 + 0.25 * cos(t * 2 + m)
        box(c, px, py, 2, 3, stage ? '#ffc94e' : '#e1ff62')
        box(c, px + 1, py + 3, 3, 1, stage ? '#ff7946' : '#64ffa9')
      }
    }
  })
}
