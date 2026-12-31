// Tiny drawing primitives. Complex sprites are sampled at the centre of each
// logical pixel and cached as real, low-resolution frames.
export function surface(w, h) {
  const c = document.createElement('canvas')
  c.width = w
  c.height = h
  return c
}

let scratch
export function raster(w, h, painter) {
  const dest = surface(w, h)
  const out = dest.getContext('2d')
  out.imageSmoothingEnabled = false
  const n = 3
  if (!scratch || scratch.width < w * n || scratch.height < h * n)
    scratch = surface(Math.max(640, w * n), Math.max(420, h * n))
  const c = scratch.getContext('2d')
  c.clearRect(0, 0, w * n, h * n)
  c.save()
  c.scale(n, n)
  c.lineCap = 'round'
  c.lineJoin = 'round'
  painter(new Pen(c))
  c.restore()
  out.drawImage(scratch, 0, 0, w * n, h * n, 0, 0, w, h)
  return dest
}

export class Pen {
  constructor(c) {
    this.c = c
  }
  shape(path, fill, stroke, width = 2) {
    const c = this.c
    if (fill) {
      c.fillStyle = fill
      c.fill(path)
    }
    if (stroke) {
      c.lineWidth = width
      c.strokeStyle = stroke
      c.stroke(path)
    }
  }
  p(path, fill, stroke, width) {
    this.shape(new Path2D(path), fill, stroke, width)
  }
  l(path, stroke, width) {
    this.p(path, null, stroke, width)
  }
  e(x, y, rx, ry, fill, stroke, width, angle = 0) {
    const p = new Path2D()
    p.ellipse(x, y, rx, ry, angle, 0, 2 * Math.PI)
    this.shape(p, fill, stroke, width)
  }
  r(x, y, w, h, fill) {
    const c = this.c
    c.fillStyle = fill
    c.fillRect(x, y, w, h)
  }
  group(x, y, a, fn, sx = 1, sy = 1) {
    const c = this.c
    c.save()
    c.translate(x, y)
    if (a) c.rotate(a)
    c.scale(sx, sy)
    fn(this)
    c.restore()
  }
}

export function box(ctx, x, y, w, h, color) {
  ctx.fillStyle = color
  ctx.fillRect(Math.round(x), Math.round(y), Math.round(w), Math.round(h))
}
export function stamp(ctx, img, x, y, scale = 1, flip = 1) {
  if (!img) return
  ctx.save()
  ctx.translate(Math.round(x), Math.round(y))
  ctx.scale(flip * scale, scale)
  ctx.drawImage(img, 0, 0)
  ctx.restore()
}

export function spark(c, x, y, size = 2, col = '#97ffb3', diamond = false) {
  box(c, x - size, y, size * 2 + 1, 1, col)
  box(c, x, y - size, 1, size * 2 + 1, col)
  if (size >= 3 && diamond) box(c, x - 1, y - 1, 3, 3, col)
  if (size >= 4 && diamond) box(c, x, y, 1, 1, '#ffffed')
}

export function seeded(seed) {
  return () => {
    seed = (Math.imul(1664525, seed) + 1013904223) >>> 0
    return seed / 4294967296
  }
}

// Seven-row arcade lettering, stored as columns of filled cells per row.
const glyphs = {
  A: [14, 31, 27, 27, 31, 27, 27],
  B: [30, 27, 27, 30, 27, 27, 30],
  C: [15, 27, 24, 24, 24, 27, 15],
  D: [30, 27, 27, 27, 27, 27, 30],
  E: [31, 24, 24, 30, 24, 24, 31],
  F: [31, 24, 24, 30, 24, 24, 24],
  G: [15, 27, 24, 31, 27, 27, 15],
  H: [27, 27, 27, 31, 27, 27, 27],
  I: [15, 6, 6, 6, 6, 6, 15],
  J: [7, 3, 3, 3, 3, 27, 14],
  K: [27, 27, 30, 28, 30, 27, 27],
  L: [24, 24, 24, 24, 24, 24, 31],
  M: [99, 119, 127, 107, 99, 99, 99],
  N: [51, 59, 59, 63, 55, 55, 51],
  O: [14, 27, 27, 27, 27, 27, 14],
  P: [30, 27, 27, 30, 24, 24, 24],
  Q: [14, 27, 27, 27, 27, 30, 15],
  R: [30, 27, 27, 30, 30, 27, 27],
  S: [15, 27, 24, 14, 3, 27, 30],
  T: [63, 63, 12, 12, 12, 12, 12],
  U: [27, 27, 27, 27, 27, 27, 14],
  V: [51, 51, 51, 51, 30, 30, 12],
  W: [99, 99, 99, 107, 127, 119, 99],
  X: [27, 27, 27, 14, 27, 27, 27],
  Y: [51, 51, 51, 30, 12, 12, 12],
  Z: [31, 3, 6, 12, 24, 24, 31],
  0: [14, 27, 27, 27, 27, 27, 14],
  1: [6, 14, 6, 6, 6, 6, 15],
  2: [14, 27, 3, 6, 12, 24, 31],
  3: [30, 3, 3, 14, 3, 3, 30],
  4: [3, 7, 15, 27, 31, 3, 3],
  5: [31, 24, 24, 30, 3, 27, 14],
  6: [14, 24, 24, 30, 27, 27, 14],
  7: [31, 27, 3, 6, 12, 12, 12],
  8: [14, 27, 27, 14, 27, 27, 14],
  9: [14, 27, 27, 15, 3, 3, 14],
  '+': [0, 0, 4, 31, 4, 0, 0],
  '-': [0, 0, 0, 15, 0, 0, 0],
  '!': [3, 3, 3, 3, 3, 0, 3],
  '.': [0, 0, 0, 0, 0, 3, 3],
  '?': [14, 27, 3, 6, 4, 0, 4],
  '/': [1, 1, 2, 2, 4, 4, 8],
  '#': [10, 10, 31, 10, 31, 10, 10],
  ' ': [0, 0, 0, 0, 0, 0, 0],
  '(': [1, 2, 4, 4, 4, 2, 1],
  ')': [4, 2, 1, 1, 1, 2, 4],
  '*': [0, 4, 21, 14, 21, 4, 0],
  '|': [3, 3, 3, 3, 3, 3, 3],
  '=': [0, 0, 31, 0, 31, 0, 0],
  _: [0, 0, 0, 0, 0, 0, 31],
  '<': [0, 3, 6, 12, 6, 3, 0],
  '>': [0, 12, 6, 3, 6, 12, 0],
  ':': [0, 3, 3, 0, 3, 3, 0],
}
const widthOf = (ch) =>
  ch === ' ' ? 3 : Math.ceil(Math.log2(Math.max(...(glyphs[ch] || glyphs['?'])) + 1))
export const textWidth = (str, gap = 1) =>
  [...str.toUpperCase()].reduce((v, ch) => v + widthOf(ch) + gap, -gap)
export function letters(c, str, x, y, size = 1, fill = '#fffbe1', align = 'left', slant = 0, space = 1) {
  const start = Math.round(x - textWidth(str, space) * size * { left: 0, center: 0.5, right: 1 }[align])
  let dx = 0
  for (const ch of str.toUpperCase()) {
    const rows = glyphs[ch] || glyphs['?'],
      w = widthOf(ch)
    for (let j = 0; j < 7; j++) {
      const offset = Math.round((6 - j) * size * slant)
      for (let k = 0; k < w; k++)
        if (rows[j] & (1 << (w - k - 1)))
          box(
            c,
            start + (dx + k) * size + offset,
            y + j * size,
            size,
            size,
            typeof fill === 'function' ? fill(j) : fill,
          )
    }
    dx += w + space
  }
}

export function label(text, col = '#fffadd', shadow = '#007c60', scale = 2) {
  const a = surface(textWidth(text) * scale + scale * 2, 9 * scale + 1),
    c = a.getContext('2d')
  letters(c, text, scale, 2 * scale, scale, '#001911')
  letters(c, text, scale, scale, scale, shadow)
  letters(c, text, scale, 0, scale, col)
  return a
}

export function floodOutline(img, r, color, dy = 0) {
  const a = surface(img.width, img.height),
    c = a.getContext('2d')
  for (let i = -r; i <= r; i++)
    for (let j = -r; j <= r; j++)
      if (Math.abs(i) + Math.abs(j) <= r + Math.floor(r / 2)) c.drawImage(img, i, j + dy)
  c.globalCompositeOperation = 'source-in'
  box(c, 0, 0, a.width, a.height, color)
  return a
}

// Rasterize Han at the font's native 12px grid, then scale by whole pixels
// to match the seven-row arcade lettering. Leave room for the outline.
export function hanSprite(text, scale, color, shade = color, lean = 0) {
  const glyph = surface(1, 16)
  const ctx = glyph.getContext('2d')
  ctx.font = '12px Pixel, sans-serif'
  glyph.width = Math.ceil(ctx.measureText(text).width) + 4
  ctx.font = '12px Pixel, sans-serif'
  ctx.textBaseline = 'middle'
  ctx.fillStyle = color
  ctx.fillText(text, 2, 8)
  if (shade !== color) {
    ctx.globalCompositeOperation = 'source-atop'
    box(ctx, 0, 0, glyph.width, 4, '#ffffe5')
    box(ctx, 0, 11, glyph.width, 5, shade)
  }
  const art = surface((glyph.width + 4) * scale, glyph.height * scale)
  const g = art.getContext('2d')
  g.imageSmoothingEnabled = false
  for (let y = 0; y < glyph.height; y++) {
    const x = Math.round((2 + (8 - y) * lean) * scale)
    g.drawImage(glyph, 0, y, glyph.width, 1, x, y * scale, glyph.width * scale, scale)
  }
  return art
}
