import { seeded, box, spark } from './pixels.js'
import { Planes, haze, deck, foreground } from './depth.js'
import { polygon, disk } from './effects.js'

import { makeStage } from './stages.js'

const TAU = Math.PI * 2
const sin = Math.sin,
  floor = Math.floor,
  round = Math.round,
  abs = Math.abs

function glow(c, x, y, r, color) {
  const g = c.createRadialGradient(x, y, 0, x, y, r)
  g.addColorStop(0, color)
  g.addColorStop(1, 'transparent')
  box(c, x - r, y - r, r * 2, r * 2, g)
}

function tree(c, x, y, h, col, lit, seed = 0) {
  const rng = seeded(751 + x * 97 + seed)
  h = round(h)
  const thick = Math.max(1, round(h / 28))
  box(c, x - thick, y - h, thick * 2, h, col)
  const layers = h > 40 ? 5 : 3
  for (let j = 0; j < layers; j++) {
    const cy = y - h + floor((h * (j + 0.01)) / (layers + 1))
    const w = floor(h * (0.148 + (0.2 * j) / layers)),
      b = 2 + floor(h * 0.226)
    for (let line = 0; line < b; line += 2) {
      const r = floor((line / b) ** 1.12 * w + rng() * 1.8 + 0.2)
      box(c, x - r, cy + line, 2 * r + 1, 2, col)
      if (lit && line < b - 2 && line > 2) {
        const lw = 1 + floor(rng() * r * 0.6)
        box(c, x - r, cy + line, lw, 2, lit)
        if (rng() < 0.3) box(c, x + r - 2, cy + line, 2, 2, lit)
      }
    }
    const tail = round(w * 1.7)
    if (tail > 2)
      for (let t = 0; t < 5; t++) {
        box(c, x + round(tail * (rng() - 0.5)), cy + b - 1, thick, 1 + floor(thick * rng() * 2), col)
      }
  }
}

function mountains(c, w, y, scale, seed, colors) {
  const rng = seeded(seed)
  let vertices = [[-50, y - 25]]
  let last = -50
  while (last < w + 50) {
    const v = vertices.length
    last += 25 + floor(rng() * 49)
    vertices.push([last, y - ((v % 2 ? 41 : 15) + floor(rng() * 26)) * scale])
  }
  const a = []
  let k = 1
  for (let x = 0; x < w; x += 2) {
    while (vertices[k][0] < x) k++
    const [x1, y1] = vertices[k - 1],
      [x2, y2] = vertices[k]
    const u = (x - x1) / (x2 - x1)
    const height = y1 + (y2 - y1) * u + scale * (2 * sin(x * 0.125) + 1.2 * sin(x * 0.29) + rng() * 2)
    const q = 2 * round(height / 2)
    a.push(q)
    box(c, x, q, 2, Math.max(2, y - q + 1), colors[0])
    let ledge = 2 + floor(rng() * 2) * 2
    if (y2 < y1) {
      ledge += floor(scale * (2 + sin(0.25 * x) * 1.5 + sin(x * 0.037) * 3))
      box(c, x, q, 2, ledge + 4, colors[1])
      if (rng() > 0.45) box(c, x, q + ledge + 4 + floor(rng() * 6), 2, 4, colors[1])
      if (rng() > 0.28) box(c, x, q, 2, 2, colors[2])
    } else {
      box(c, x, q, 2, 2 + (rng() > 0.6 ? 2 : 0), colors[1])
      if (u < 0.4 && rng() > 0.5) box(c, x, q + 2, 2, 4, colors[1])
    }
  }
  return a
}

function puff(c, x, y, w, col) {
  const r = seeded(x * 33 + y)
  box(c, x, y, w, 2, col)
  for (let i = 0; i < 12; i++) {
    const j = r()
    const t = round((1 - abs(0.5 - j) * 2) * w * (0.05 + r() * 0.15))
    box(c, x + round(w * 0.8 * j), y - t, round(w * 0.23), t, col)
  }
  box(c, x - 10, y + 4, w * 0.48, 1, col)
  box(c, x + w * 0.55, y + 2, w * 0.65, 1, col)
}

function grass(c, x, y, col, h) {
  box(c, x - 3, y - 3, 1, 3, col)
  box(c, x - 4, y - 4, 1, 2, col)
  box(c, x - 2, y - 2, 5, 2, col)
  box(c, x, y - h, 1, h, col)
  box(c, x + 1, y - h - 1, 1, 2, col)
  box(c, x + 3, y - 3, 1, 3, col)
  box(c, x + 4, y - 4, 1, 2, col)
}

function terrain(c, w, h, y, rng) {
  let g = c.createLinearGradient(0, y, 0, h)
  g.addColorStop(0, '#083f2f')
  g.addColorStop(0.24, '#022522')
  g.addColorStop(0.57, '#011b19')
  g.addColorStop(1, '#011815')
  box(c, 0, y, w, h - y, g)
  c.save()
  for (let j = 0; j < 6; j++) {
    c.globalAlpha = 0.62 * (1 - j / 6) ** 2
    let x = -32
    while (x < w) {
      const bw = 6 + floor(rng() * 18),
        yy = round(y + 6 + j * 12 + rng() * 7)
      const bh = 4 + floor(rng() * 7)
      const color = rng() > 0.48 ? '#0c5539' : '#001812'
      box(c, x + 3, yy, bw - 6, bh, color)
      box(c, x, yy + 2, bw, bh - 4, color)
      if (rng() > 0.5) box(c, x + 3, yy - 1, bw * 0.46, 2, '#20704e')
      x += bw + floor(rng() * 6)
    }
  }
  c.restore()
  for (let i = 0; i < w / 5; i++) {
    const x = floor(rng() * w),
      rr = floor(rng() * rng() * rng() * 24)
    if (i % 3 === 0) {
      grass(c, x, y - 2, rng() > 0.5 ? '#229348' : '#3ac135', 3 + floor(rng() * 5))
      if (i % 4 === 0) {
        box(c, x - 1, y - 7, 3, 2, '#fff78d')
        box(c, x, y - 8, 1, 4, '#ffd02f')
      }
    }
    if (i % 4 === 0) {
      const len = 4 + floor(rng() * 22)
      box(c, x, y + 2, len, rr * 0.75, '#0b643a')
      box(c, x + 3, y + 5, len * 0.22, rr, '#0b643a')
    }
  }
  for (let x = 0; x < w;) {
    let bw = 3 + floor(rng() * 8),
      bh = 4 + floor(rng() * 6)
    box(c, x, y + 4, bw, bh + 2, '#002f20')
    box(c, x, y + 3, bw, bh, '#168b35')
    box(c, x, y + 2, bw, bh - 2, '#38cc32')
    if (rng() > 0.44) {
      box(c, x + 1, y + 1, 2, 3 + bh, '#32ac3d')
      box(c, x + 1, y + 2, 3, 3, '#62e72f')
    }
    if (rng() > 0.69) box(c, x + 2, y + 14, 2, 3, '#11913d')
    if (rng() > 0.38) box(c, x, y - 2, 3 + rng() * 6, 3, '#65ed39')
    x += bw
  }
  box(c, 0, y, w, 4, '#75ee27')
  box(c, 0, y, w, 2, '#c6ff42')
  box(c, 0, y, w, 1, '#e8ff80')
  for (let i = 0; i < w / 10; i++) {
    const x = rng() * w
    if (i % 3 === 0) {
      box(c, x, y - 2, 1, 2, '#9cfc37')
      box(c, x + 1, y - 3, 2, 2, '#9cfc37')
      box(c, x + 4, y - 1, 2, 1, '#c6ff42')
    }
    if (i % 2) box(c, x, y + 3, 2 + rng() * 7, 1, '#9cff3c')
    if (i % 4 === 0) box(c, x, y + 1, 4 + rng() * 10, 1, '#fbffc3')
  }
}

export class Landscape {
  constructor() {
    this.key = ''
  }
  build(w, h, floorY, stage = 0, menu = true) {
    this.key = [w, h, floorY, stage, menu].join(',')
    this.w = w
    this.h = h
    this.y = floorY
    const s = (this.stack = new Planes(w, h, floorY, menu))
    if (stage) makeStage(stage, s)
    else this.forest(s)
    foreground(s, stage)
    s.finish()
  }
  forest(s) {
    const { span: w, h, y, menu } = s
    let c = s.layer(0)
    const rng = seeded(1009)
    let g = c.createLinearGradient(0, 0, 0, y)
    g.addColorStop(0, '#001b18')
    g.addColorStop(0.42, '#002920')
    g.addColorStop(0.78, '#034739')
    g.addColorStop(1, '#0e7d58')
    box(c, 0, 0, w, h, g)
    glow(c, w / 2, y * 0.92, y * 0.7, '#18786260')
    this.stars = []
    const moonX = s.at(menu ? 0.119 : 0.73),
      moonY = round(y * (menu ? (s.view / h < 1.12 ? 0.414 : 0.265) : 0.31))
    const radius = round(Math.max(7, Math.min(12, y / 18)))
    glow(c, moonX, moonY, radius * 3.5, '#e8ea5d23')
    for (let dy = -radius; dy <= radius; dy++)
      for (let dx = -radius; dx <= radius; dx++) {
        if (
          dx * dx + dy * dy <= radius * radius &&
          (dx - radius * 0.5) ** 2 + (dy + radius * 0.38) ** 2 > (radius * 0.9) ** 2
        )
          box(c, moonX + dx, moonY + dy, 1, 1, dy > radius * 0.65 ? '#ffdf48' : '#fff890')
      }
    for (let i = 0; i < (w * y) / 500; i++) {
      const x = floor(rng() * w),
        yy = 2 + floor(rng() * y * 0.84)
      if (Math.hypot(moonX - x, moonY - yy) < radius + 5) continue
      const r = rng(),
        sz = r > 0.985 ? 3 : r > 0.9 ? 2 : r > 0.79 ? 1 : 0
      const color = ['#9affc8', '#7cecb9', '#8cfab2', '#63e5b4', '#e3ffd4', '#ffe584'][floor(rng() * 6)]
      this.stars.push([x, yy, sz, color, rng() * TAU])
    }
    s.live(0.017, (c, t) => this.drawStars(c, t, w))
    c = s.layer(0.058)
    for (let k = 0; k < 12; k++) {
      const x = floor(rng() * w),
        yy = floor(y - (0.16 + rng() * 0.27) * y)
      puff(c, x, yy, 17 + floor(rng() * 60), k % 2 ? '#0f695235' : '#11806124')
    }
    const v = Math.min(1.25, y / 202)
    c = s.layer(0.098)
    mountains(c, w, y, v * 1.42, 197, ['#0d5c53', '#187664', '#27816b'])
    haze(c, w, y, 99 * v, '#18977b')
    c = s.layer(0.19)
    mountains(c, w, y, v * 1.13, 124, ['#0a5145', '#127259', '#248666'])
    haze(c, w, y, 66 * v, '#25a273')
    valley(s, v)
    c = s.layer(0.365)
    mountains(c, w, y, v * 0.61, 141, ['#054339', '#0c624c', '#15835a'])
    c = s.layer(0.445)
    for (let x = -8; x < w + 16; x += 8 + floor(rng() * 12)) {
      const z = 1.5 + 0.5 * sin(x * 0.024)
      const th = v * (10 + rng() * 10) * z
      tree(c, x, y - 7, th, '#063528', '#085035', 1)
    }
    haze(c, w, y, 36 * v, '#078461')
    c = s.layer(0.565)
    for (let x = -3; x < w + 12; x += 10 + floor(rng() * 14)) {
      const th = v * (13 + rng() * 17) * (1.1 + 0.4 * sin(x * 0.053 + 1.2))
      tree(c, x, y, th, '#00241f', rng() > 0.62 ? '#043524' : null, 42)
    }
    c = s.layer(0.74)
    for (let i = 0; i < 2; i++) {
      const point = (dx) => (i ? w - dx - s.pad : dx + s.pad)
      tree(c, point(-24), y, v * 113, '#012823', '#074433', 9)
      tree(c, point(-4), y, v * 93, '#001c1b', '#06432d', 7)
      for (let j = 0; j < 4; j++)
        tree(c, point(-44 - j * 24), y, v * (45 + rng() * 55), '#00241f', '#054d37', j)
      tree(c, point(8), y, v * 68, '#00251e', '#043d28', 3)
      tree(c, point(31), y, v * 44, '#034329', '#0c7631', 5)
      tree(c, point(17), y, v * 35, '#00271b', '#055725', 7)
      for (let j = 0; j < 12; j++) {
        const x = point(round(rng() * s.view * 0.18)),
          h1 = round(3 + rng() * 10)
        c.fillStyle = rng() < 0.5 ? '#0a6532' : '#116232'
        box(c, x, y - h1, 6, h1, c.fillStyle)
        box(c, x - 4, y - h1 + 3, 14, h1, c.fillStyle)
        box(c, x - 1, y - h1 + 1, 4, 2, '#208244')
      }
    }
    for (let x = 0; x < w; x += 6) {
      if (rng() > 0.36) grass(c, x, y, rng() > 0.7 ? '#0d6836' : '#064928', floor(rng() * 6) + 2)
    }
    c = s.layer(0.86)
    for (let i = 0; i < 15; i++) {
      const x = round(rng() * w),
        yy = y - 14
      const a = i % 3 === 0 ? '#a2f366' : '#28a079'
      glow(c, x, yy - 3, 11, '#46f76833')
      box(c, x - 1, yy - 3, 2, 6, '#84db9e')
      disk(c, x, yy - 4, 4, a, 0.57)
      box(c, x - 2, yy - 5, 2, 1, '#ebffb7')
      box(c, x + 3, yy - 2, 5, 2, '#074e37')
    }
    c = s.layer(1)
    terrain(c, w, h + 36, y + (menu ? 4 : 6), rng)
    deck(c, w, y, 0, menu)
    s.live(0.81, (c, t) => this.drawMotes(c, t, y))
    this.motes = Array.from({ length: Math.floor(w / 18) }, () => [rng() * w, rng() * 36, rng() * TAU])
  }
  draw(c, time, floorY, stage = 0, menu = true, camera = {}) {
    const w = c.canvas.width,
      h = c.canvas.height
    if (this.key !== [w, h, floorY, stage, menu].join(',')) this.build(w, h, floorY, stage, menu)
    this.stack.draw(c, time, camera)
    if (menu) this.stack.draw(c, time, camera, true)
  }
  foreground(c, time, camera) {
    this.stack.draw(c, time, camera, true)
  }
  drawStars(c, time, w) {
    for (const [x, y, s, col, phase] of this.stars) {
      const k = sin(time * 1.8 + phase)
      c.globalAlpha = 0.66 + k * 0.3
      if (s > 0) spark(c, x, y, k < -0.86 && s > 0 ? s - 1 : s, col, s > 2)
      else box(c, x, y, 1, 1, col)
    }
    const flight = (time + 3) % 9
    if (flight < 0.9) {
      for (let i = 0; i < 19; i++) {
        c.globalAlpha = (1 - i / 19) * sin((flight / 0.9) * Math.PI) * 0.97
        box(c, w * 0.94 - 163 * flight + i, 8 + flight * 53 - i / 3, i ? 1 : 2, i ? 1 : 2, '#8fffcd')
      }
    }
  }
  drawMotes(c, time, floorY) {
    for (const [x, y, t] of this.motes) {
      c.globalAlpha = 0.5 + 0.47 * sin(t + time * 2.4)
      const px = round(x + sin(time * 0.7 + t) * 6),
        py = round(floorY - y + sin(time + t) * 3 - 4)
      if (y < 20) box(c, px - 1, py - 1, 3, 3, '#ddff4340')
      box(c, px, py, 1, 1, t < 2 ? '#7fffa1' : '#e4ff49')
    }
    c.globalAlpha = 1
  }
}

export function shadow(c, x, y, r = 32, dist = 0) {
  const size = Math.max(0.46, 1 - dist / 220)
  for (let i = 0; i < 4; i++) {
    let w = (r - i * i * 2) * size
    box(c, x - w, y - 1 + i, w * 2, 1, i === 0 ? '#000b1699' : '#00130994')
  }
}

// A lit watchtower and a hanging valley mark the middle distance. The water
// has its own falling highlights beneath a short wooden suspension bridge.
function valley(s, v) {
  const { span: w, y } = s
  const c = s.layer(0.265)
  const x = s.at(0.54),
    top = round(y - 69 * v),
    shore = round(y - 13 * v)
  const r = seeded(331)
  for (let i = -66; i < 66; i += 4) {
    const yy = top + round(Math.abs(i) * 0.23) - round(5 * r())
    box(c, x + i, yy, 4, y - yy, '#096052')
    box(c, x + i, yy, 4, 4, '#148461')
    if (r() > 0.42) box(c, x + i, yy + 4, 2, r() * 24, '#07483e')
  }
  const tx = x - 30
  for (let d = 0; d < 4; d++) {
    const yy = top + 9 - d * 7,
      k = 9 - d * 1.45
    box(c, tx - k * 0.58, yy - 7, k * 1.16, 8, '#0a4b42')
    if (d) for (let a = -1; a <= 1; a++) box(c, tx - 1 + a * 3, yy - 4, 1, 2, '#ffc666')
    polygon(
      c,
      [
        tx - k - 2,
        yy - 5,
        tx - k + 3,
        yy - 6,
        tx,
        yy - 10,
        tx + k - 3,
        yy - 6,
        tx + k + 2,
        yy - 5,
        tx + k,
        yy - 3,
        tx - k,
        yy - 3,
      ],
      '#0b413b',
    )
    box(c, tx - k, yy - 5, 2 * k, 1, '#22926d')
  }
  box(c, tx, top - 26, 1, 7, '#0d5947')
  box(c, tx + 1, top - 25, 5, 2, '#ee9f54')
  glow(c, tx, top - 6, 13, '#ffdd612c')
  for (let i = 0; i < 5; i++) {
    tree(c, x + 18 + i * 6, top + 11, 8 + round(r() * 15), '#094c40', '#0e8057', 336)
  }
  for (let i = -12; i <= 12; i++) {
    const left = i < -5,
      right = i > 6
    const color = left || right ? '#178075' : i % 3 ? '#29a886' : '#429e80'
    box(c, x + i, top, 1, shore - top, color)
    if (i % 4 === 0) box(c, x + i, top - 1, 1, round(r() * 24), '#61c799')
  }
  box(c, x - 13, top, 26, 2, '#7cddb4')
  haze(c, w, y, 59, '#249679')
  s.live(0.265, (c, t) => {
    for (let i = 0; i < 19; i++) {
      const z = (t * 41 + i * 13.63) % (shore - top - 8)
      box(c, x - 10 + ((i * 13) % 22), top + z + 1, 1, 2 + (i % 6), i % 2 ? '#64d4ac' : '#3cbb92')
    }
    for (let i = 0; i < 7; i++)
      disk(c, x - 15 + i * 5, shore - 5 + sin(t * 3 + i) * 2, 6, '#6adcaf73', 0.62)
  })
  const bridge = s.layer(0.328),
    yy = top + round(26 * v)
  for (let i = -53; i <= 53; i++) {
    const hang = (1 - (i / 53) ** 2) * 9
    const color = '#063b34'
    box(bridge, x + i, yy + hang * 0.57, 1, 2, color)
    box(bridge, x + i, yy + hang - 12, 1, 1, color)
    if (i % 7 === 0) box(bridge, x + i, yy + hang - 12, 1, 13 - hang * 0.43, color)
    if (i % 52 === 0) {
      box(bridge, x + i - 1, yy - 16, 3, 38, color)
      glow(bridge, x + i, yy - 16, 6, '#ffd95d80')
      box(bridge, x + i - 1, yy - 17, 3, 4, '#ffbe4c')
      box(bridge, x + i, yy - 16, 1, 2, '#fffacc')
    }
  }
}
