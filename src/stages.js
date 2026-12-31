import { box, letters, seeded, spark } from './pixels.js'
import { disk, polygon } from './effects.js'
import { haze, deck } from './depth.js'

export const stageNames = ['forest', 'neon', 'pier', 'ice', 'magma']
const rnd = Math.round,
  floor = Math.floor,
  cos = Math.cos,
  sin = Math.sin,
  abs = Math.abs
function gradient(c, w, y0, y1, colors) {
  const sky = c.createLinearGradient(0, y0, 0, y1)
  colors.forEach((v, i) => sky.addColorStop(i / (colors.length - 1), v))
  box(c, 0, y0, w, y1 - y0, sky)
}
function halo(c, x, y, r, tone) {
  const g = c.createRadialGradient(x, y, 0, x, y, r)
  g.addColorStop(0, tone)
  g.addColorStop(1, 'transparent')
  box(c, x - r, y - r, r * 2, r * 2, g)
}
function flecks(w, y, seed, n, top = 0) {
  const random = seeded(seed)
  return Array.from({ length: n }, () => [rnd(w * random()), rnd(top + y * random()), random() * 16])
}
function skyDots(c, w, y, colors, seed) {
  const r = seeded(seed)
  for (let i = 0; i < (w * y) / 395; i++) {
    const x = floor(r() * w),
      py = floor(r() * y),
      s = r()
    spark(c, x, py, s > 0.975 ? 2 : s > 0.95 ? 1 : 0, colors[i % colors.length], false)
  }
}
function beam(c, x, y, a, b, k, col) {
  const d = Math.max(abs(x - a), abs(y - b))
  for (let i = 0; i < d; i++) box(c, x + ((a - x) * i) / d, y + ((b - y) * i) / d, k, k, col)
}
function platform(s, rng, pal, type, stage) {
  const { span: w, menu } = s,
    h = s.h + 36,
    y = s.y + (menu ? 4 : 6)
  const c = s.layer(1)
  const [hi, mid, edge, dark, lo, bg] = pal
  gradient(c, w, y, h, [lo, bg, bg])
  box(c, 0, y, w, 5, edge)
  box(c, 0, y, w, 3, mid)
  box(c, 0, y, w, 1, hi)
  if (type === 'metal') {
    box(c, 0, y + 6, w, 6, dark)
    for (let x = -6; x < w; x += 20) {
      polygon(c, [x, y + 7, x + 10, y + 7, x + 5, y + 12, x - 5, y + 12], lo)
      box(c, x + 10, y + 1, 2, 4, lo)
      box(c, x + 2, y + 3, 2, 1, hi)
    }
    box(c, 0, y + 13, w, 1, edge)
    for (let x = 0; x < w; x += 64) {
      box(c, x + 2, y + 18, 59, 16, dark)
      for (let j = 0; j < 4; j++) box(c, x + 13 + j * 7, y + 21, 3, 8, bg)
      box(c, x + 47, y + 22, 7, 2, edge)
    }
  } else if (type === 'wood') {
    for (let x = 0; x < w; x += 35) {
      box(c, x, y, 2, 6, dark)
      box(c, x + 1, y + 6, 33, 5, dark)
      box(c, x + 5, y + 6, 25, 1, edge)
      box(c, x + 22, y + 3, 3, 2, lo)
    }
    for (let x = 18; x < w; x += 57) {
      box(c, x, y + 11, 14, 32, bg)
      box(c, x, y + 11, 2, 18, dark)
      beam(c, x, y + 12, x + 22, y + 39, 3, bg)
    }
  } else {
    for (let x = 0; x < w;) {
      const dx = 3 + floor(rng() * 13),
        dy = 3 + floor(rng() * 5)
      box(c, x, y + 3, dx, dy, edge)
      box(c, x, y + 2, dx, dy - 2, mid)
      box(c, x, y + 1, dx * 0.45, 3, hi)
      if (rng() < 0.36) {
        polygon(c, [x + 1, y + 3, x + dx - 1, y + 3, x + dx / 2, y + 8 + rng() * 10], edge)
        box(c, x + dx / 2, y + 6, 1, dy, mid)
      }
      if (type === 'ice' && rng() > 0.72) {
        box(c, x, y - 1, dx, 2, mid)
        box(c, x + 3, y - 2, dx * 0.5, 2, hi)
      }
      x += dx
    }
    for (let i = 0; i < w / 4; i++) {
      const x = floor(rng() * w),
        yy = y + 9 + floor(rng() * rng() * 40)
      const col = rng() > 0.6 ? dark : bg
      box(c, x, yy, 4 + rng() * 13, 3 + rng() * 6, col)
    }
    if (type === 'lava') {
      for (let x = 1; x < w; x += 6 + floor(rng() * 22)) {
        box(c, x, y, 3 + rng() * 14, 4, dark)
        box(c, x + 4, y - 1, 4, 2, edge)
        box(c, x + 1, y + 5, 6 + rng() * 12, 5, dark)
      }
    }
  }
  deck(c, w, s.y, stage, menu)
}

function city(c, w, h, y, rng, s) {
  gradient(c, w, 0, y, ['#0b0e2b', '#27155d', '#64369c', '#fb548e'])
  skyDots(c, w, y * 0.75, ['#8b93ec', '#d5b1ff', '#8290ca'], 247)
  const moonX = s.at(0.765),
    moonY = rnd(y * 0.4)
  halo(c, moonX, moonY, 72, '#e46eff42')
  disk(c, moonX, moonY, 23, '#ff83bc')
  for (let i = 0; i < 7; i++) box(c, moonX - 24, moonY + i * 4, 48, 1 + floor(i / 3), '#773489')
  cityTraffic(s)
  for (let n = 0; n < 3; n++) {
    const z = [0.104, 0.205, 0.332][n],
      lights = []
    c = s.layer(z)
    s.live(z, (c, t) => {
      for (const [x, yy] of lights) box(c, x, yy, 1, 2, sin(t * 4 + x) > 0.25 ? '#ff5797' : '#7f477b')
    })
    let x = -8
    const base = ['#4c357d', '#2a2260', '#141435'][n]
    const edge = ['#764991', '#443277', '#2b1f5b'][n]
    while (x < w) {
      const bw = 8 + floor(rng() * (n === 0 ? 16 : 27)),
        bottom = y - 3
      const bh = 18 + (1 - n * 0.28) * (40 + floor(rng() * y * 0.27)),
        top = rnd(bottom - bh)
      if (rng() > 0.45) {
        box(c, x + bw * 0.28, top - 6, bw * 0.6, 6, base)
        box(c, x + bw * 0.53, top - 17, 1, 13, base)
        lights.push([rnd(x + bw * 0.53), top - 17])
      }
      box(c, x, top, bw, bh, base)
      box(c, x, top, bw, 1, edge)
      box(c, x, top, floor(bw * 0.27), bh, edge)
      if (rng() > 0.6) box(c, x + bw - 3, top + 4, 1, bh * 0.63, n === 2 ? '#fc52b2' : '#864ca4')
      for (let i = 0; i < bw - 5; i += 5)
        for (let j = 4; j < bh; j += 6) {
          if (rng() > 0.63) continue
          const col =
            n === 0
              ? '#915aa5'
              : n === 1
                ? rng() > 0.5
                  ? '#6978cf'
                  : '#9f67b0'
                : rng() > 0.87
                  ? '#fda768'
                  : rng() > 0.55
                    ? '#3a7fb3'
                    : '#493a83'
          box(c, x + i + 2, top + j, 2, 2, col)
        }
      x += bw + floor(rng() * 3)
    }
    if (n < 2) haze(c, w, y, 96 - n * 12, n ? '#9e55ac' : '#bc67ac')
  }
  c = s.layer(0.587)
  for (let side = 0; side < 2; side++) {
    c.save()
    if (side) {
      c.translate(w, 0)
      c.scale(-1, 1)
    }
    c.translate(s.pad, 0)
    box(c, -s.pad, y - 108, s.pad, 108, '#131132')
    const ink = '#0d112c'
    box(c, 0, y - 107, 31, 107, ink)
    box(c, 0, y - 109, 29, 3, '#b046a7')
    box(c, 0, y - 92, 18, 86, '#292054')
    box(c, 3, y - 101, 42, 35, '#110d35')
    box(c, 6, y - 98, 36, 29, side ? '#2789a5' : '#d24084')
    box(c, 8, y - 96, 32, 25, '#201648')
    for (let j = 0; j < 7; j++) box(c, 3, y - 62 + j * 7, 10, 3, j % 2 ? '#8063b9' : '#733886')
    if (side) {
      c.translate(48, 0)
      c.scale(-1, 1)
    }
    letters(c, side ? 'GO' : '</>', 24, y - 90, side ? 2 : 1.5, side ? '#71fcfe' : '#fe7fcc', 'center')
    c.restore()
  }
  c = s.layer(0.49)
  const rail = y - 48
  box(c, 0, rail + 14, w, 6, '#0e102c')
  box(c, 0, rail + 15, w, 1, '#3a3377')
  for (let x = 24; x < w; x += 68) {
    box(c, x, rail + 19, 7, 19, '#100e2b')
    box(c, x - 4, rail + 18, 15, 2, '#0c0b27')
  }
  c = s.layer(0.745)
  for (let x = 4; x < w; x += 26) {
    box(c, x, y - 24, 2, 24, '#070f27')
    box(c, x, y - 25, 2, 2, '#a352aa')
  }
  box(c, 0, y - 24, w, 2, '#17112c')
  box(c, 0, y - 18, w, 1, '#291345')
  box(c, 0, y - 13, w, 2, '#070f27')
  box(c, 0, y - 7, w, 1, '#100f32')
  platform(s, rng, ['#fff8f7', '#ff6dca', '#a03492', '#20123e', '#472269', '#0c0d27'], 'metal', 1)
  return (c, t) => {
    const position = rnd(w + 10 - ((t * 49 + s.pad + 85) % (w + 305)))
    for (let j = 0; j < 6; j++) {
      const x = position + j * 46
      box(c, x, rail + 1, 44, 13, '#3a2963')
      box(c, x + 3, rail, 38, 1, '#6463b2')
      box(c, x, rail + 10, 44, 2, '#be407e')
      for (let n = 0; n < 6; n++) box(c, x + 3 + n * 7, rail + 3, 5, 4, n === 4 ? '#2d255a' : '#7c9fbd')
      if (j === 0) {
        halo(c, x - 3, rail + 9, 11, '#ffdf7788')
        box(c, x - 3, rail + 9, 4, 2, '#ffde81')
        polygon(c, [x - 1, rail + 8, x - 33, rail + 5, x - 38, rail + 13, x - 1, rail + 10], '#feddaa36')
      }
    }
  }
}

function crane(c, x, y, scale, ink) {
  c.save()
  c.translate(x, y)
  c.scale(scale, scale)
  box(c, -4, -73, 8, 73, ink)
  box(c, -9, -76, 18, 9, ink)
  box(c, -11, -75, 58, 4, ink)
  beam(c, -1, -92, 43, -76, 2, ink)
  beam(c, 0, -93, -10, -73, 2, ink)
  beam(c, 0, -93, 2, -73, 2, ink)
  box(c, 27, -71, 1, 33, ink)
  box(c, 34, -71, 1, 33, ink)
  box(c, 22, -39, 19, 11, ink)
  beam(c, -3, -57, 25, -1, 3, ink)
  beam(c, -3, -32, -20, -1, 5, ink)
  c.restore()
}
function harbor(c, w, h, y, rng, s) {
  const water = rnd(y * 0.785),
    sunX = s.at(0.51),
    sunY = water - 32
  gradient(c, w, 0, water + 6, ['#202053', '#6f306a', '#e95d67', '#ffb456'])
  halo(c, sunX, sunY, 120, '#ffbf5677')
  disk(c, sunX, sunY, 39, '#fff2a5')
  for (let j = 0; j < 8; j++) box(c, sunX - 43, sunY + j * 5, 86, 1 + rnd(j * 0.4), '#ff9957')
  c = s.layer(0.05)
  for (let i = 0; i < 40; i++) {
    const x = floor(rng() * w),
      yy = floor(rng() * water * 0.64 + water * 0.17),
      len = floor(10 + rng() * 59)
    const q = yy > water * 0.55 ? '#fd9963' : '#ca537380'
    box(c, x, yy, len, 2, q)
    box(c, x + len * 0.2, yy - 3, len * 0.48, 3, q)
    box(c, x + len * 0.36, yy - 5, len * 0.18, 3, q)
    box(c, x - 9, yy + 4, len * 0.71, 1, q)
  }
  c = s.layer(0.111)
  for (let i = 0; i < w / 7; i++) {
    const x = floor(rng() * w),
      bh = floor(5 + (abs(x - sunX) / w) * 62 * rng())
    box(c, x, water - bh, 6 + rng() * 20, bh, '#9d4165')
  }
  crane(c, s.at(0.22), water, 0.64, '#77375e')
  crane(c, s.at(0.82), water, 0.72, '#83325b')
  haze(c, w, water, 32, '#f98356')
  c = s.layer(0.16)
  gradient(c, w, water, y + 14, ['#bd5161', '#8d3959', '#48294c'])
  box(c, 0, water, w, 1, '#ffab6c')
  for (let i = 0; i < 95; i++) {
    const x = floor(rng() * w),
      yy = water + floor(rng() * (y - water))
    box(c, x, yy, floor(rng() * 20 + 4), 1, rng() > 0.5 ? '#ff906467' : '#49254981')
  }
  // A container ship and two gantry cranes frame the sunset.
  c = s.layer(0.276)
  const boat = s.at(0.634)
  polygon(
    c,
    [boat - 50, water - 6, boat + 46, water - 6, boat + 35, water + 5, boat - 39, water + 5],
    '#46234b',
  )
  box(c, boat - 37, water - 16, 12, 12, '#602452')
  box(c, boat - 33, water - 25, 2, 12, '#46234b')
  box(c, boat - 39, water - 16, 17, 3, '#46234b')
  for (let j = 0; j < 5; j++)
    box(c, boat - 20 + j * 12, water - 12 - (j % 3) * 2, 11, 6 + (j % 3) * 2, j % 2 ? '#72294e' : '#4f2144')
  for (let j = 0; j < 7; j++) box(c, boat - 39 + j * 10, water - 3, 3, 1, '#ee975a')
  box(c, boat - 35, water - 22, 2, 2, '#fffaae')
  s.live(0.276, (c, t) => {
    for (let j = 0; j < 10; j++) {
      const k = cos(j + t * 1.7)
      box(c, boat - 32 + k * 3 + (j % 3) * 15, water + 5 + j * 2, 57 - j * 4, 1, '#58204085')
    }
  })
  dockPosts(s)
  c = s.layer(0.445)
  crane(c, s.pad + 21, y, 1.16, '#351a3c')
  c.save()
  c.translate(w, 0)
  c.scale(-1, 1)
  crane(c, s.pad + 36, y, 1.28, '#2a1938')
  c.restore()
  for (let i = 0; i < 2; i++) {
    const q = i ? w - s.pad - 57 : s.pad
    box(c, i ? w - s.pad : q - s.pad, y - 24, s.pad, 24, '#301936')
    box(c, q, y - 17, 57, 17, '#301936')
    for (let j = 0; j < 5; j++) box(c, q + 2 + j * 11, y - 13, 6, 13, '#522140')
    box(c, q, y - 20, 57, 3, '#702144')
  }
  platform(s, rng, ['#ffce72', '#f79752', '#b54d38', '#592039', '#351933', '#1d142b'], 'wood', 2)
  const sparks = flecks(76, y - water, 450, 39)
  return (c, t) => {
    for (let j = 0; j < 6; j++) {
      const x = rnd((t * (5 + j * 0.4) + j * 69 + 36) % w),
        yy = rnd(sunY - 23 - 9 * sin(j * 74 + t * 0.7))
      const dy = rnd(2 * cos(t * 4 + j) - 1)
      beam(c, x - 4, yy + dy, x, yy, 1, '#662451')
      beam(c, x, yy, x + 4, yy + dy, 1, '#662451')
    }
    for (const [x, yy, d] of sparks)
      box(
        c,
        sunX + x - 36 + 4 * sin(d + t),
        water + yy,
        2 + d * 0.46,
        1,
        d % 2 > 0.92 ? '#ffa65d' : '#ffe78a',
      )
  }
}

function snowTree(c, x, y, h) {
  box(c, x - 2, y - h, 4, h, '#122953')
  for (let i = 0; i < 4; i++) {
    const yy = rnd(y - h + i * h * 0.175),
      r = rnd(h * (0.12 + 0.04 * i)),
      bt = rnd(yy + 0.34 * h)
    polygon(c, [x, yy, x + r, bt, x - r, bt], '#143c69')
    polygon(c, [x, yy, x + r * 0.66, bt - 3, x, bt - 6, x - r, bt], '#1a6184')
    polygon(c, [x, yy, x + r * 0.65, bt - 5, x, bt - 10, x - r * 0.73, bt - 4], '#a2deea')
  }
}
function arctic(c, w, h, y, rng, s) {
  gradient(c, w, 0, y, ['#0a133b', '#10245c', '#3f70af', '#309ab7'])
  for (let i = 0; i < w; i += 2) {
    const f = (i - s.pad) / s.view
    let t = 24 + sin(f * 7) * 16 + cos(f * 4) * 22
    let b = rnd(y * 0.415 + t)
    let a = floor(24 + 12 * cos(f * 7) + 28 * rng())
    const g = c.createLinearGradient(0, b - a * 1.55, 0, b)
    g.addColorStop(0, '#30ffdd00')
    g.addColorStop(0.7, '#28f3bc48')
    g.addColorStop(1, '#2cf2b782')
    box(c, i, b - a * 1.55, 2, a * 1.55, g)
    box(c, i, b, 2, 2, '#54fcba58')
  }
  skyDots(c, w, y * 0.76, ['#83baff', '#d4ffff', '#6485cc'], 90)
  const moonX = s.at(0.19),
    moonY = y * 0.357
  halo(c, moonX, moonY, 54, '#bfeeff9a')
  disk(c, moonX, moonY, 19, '#dcfffd')
  disk(c, moonX - 5, moonY - 6, 4, '#b5e1f2')
  disk(c, moonX - 10, moonY + 4, 3, '#b5e1f2')
  aurora(s)
  for (let j = 0; j < 2; j++) {
    c = s.layer(j ? 0.238 : 0.117)
    let i = -55
    while (i < w + 90) {
      const m = 48 + floor(rng() * 52),
        start = y - (1 - j * 0.32) * (73 + rng() * 45)
      polygon(c, [i - m, y, i, start, i + m, y], j ? '#19416e' : '#355898')
      polygon(c, [i, start, i - 8, y, i + m, y], j ? '#255786' : '#5980b8')
      polygon(
        c,
        [
          i,
          start,
          i - m * 0.42,
          start + (y - start) * 0.42,
          i - 8,
          start + 24,
          i - 2,
          start + 33,
          i + 6,
          start + 17,
          i + m * 0.39,
          start + (y - start) * 0.39,
        ],
        j ? '#85cde7' : '#b0e1fa',
      )
      i += m + floor(rng() * 34)
    }
    haze(c, w, y, j ? 78 : 105, j ? '#68bbec' : '#4984db')
  }
  c = s.layer(0.37)
  for (let i = 0; i < w; i += 6 + rng() * 13) snowTree(c, i, y - 3, 22 + floor(rng() * 28))
  c = s.layer(0.482)
  const house = s.at(0.62)
  box(c, house - 21, y - 34, 42, 34, '#1a284a')
  box(c, house + 7, y - 56, 7, 23, '#1a2541')
  polygon(c, [house - 29, y - 25, house, y - 55, house + 29, y - 25], '#0f2346')
  beam(c, house - 29, y - 31, house - 2, y - 57, 5, '#8bcade')
  beam(c, house - 2, y - 57, house + 24, y - 31, 5, '#ccfff1')
  for (const d of [-1, 1]) {
    const x = house + d * 12
    halo(c, x, y - 19, 16, '#ffa5468f')
    box(c, x - 5, y - 24, 10, 11, '#ffcb65')
    box(c, x - 1, y - 24, 1, 11, '#894d38')
    box(c, x - 5, y - 19, 10, 1, '#c1743f')
  }
  s.live(0.482, (c, t) => {
    for (let i = 0; i < 6; i++) {
      const dy = (t * 9 + i * 7) % 42
      c.globalAlpha = 0.61 - dy * 0.014
      disk(c, house + 11 + dy * 0.5 + sin(i + t) * 4, y - 60 - dy, 3 + dy * 0.12, '#c2dbff')
    }
  })
  c = s.layer(0.666)
  for (let i = 0; i < 2; i++) {
    snowTree(c, i ? w - s.pad - 26 : s.pad + 22, y, 98)
    snowTree(c, i ? w - s.pad - 6 : s.pad + 2, y, 76)
    snowTree(c, i ? w - s.pad - 52 : s.pad + 54, y, 49)
  }
  for (let x = 0; x < w; x += 9 + floor(rng() * 12)) disk(c, x, y - 9, 10 + rng() * 12, '#8bd3ed', 0.34)
  platform(s, rng, ['#f0fffe', '#88f4ff', '#3cb6ed', '#175b9c', '#0c477c', '#081836'], 'ice', 3)
  const snow = flecks(w, y, 473, 80)
  return (c, t) => {
    for (const [x, yy, n] of snow) {
      const snowX = (x + t * 6 + 5 * cos(t * 2 + n)) % w,
        snowY = (yy + t * (8 + n * 0.64)) % y
      box(c, snowX, snowY, 1 + n / 24, 1 + n / 25, n < 6 ? '#82bce3' : '#cdfffc')
    }
  }
}

function core(c, w, h, y, rng, s) {
  gradient(c, w, 0, y, ['#190f26', '#421428', '#8f242a', '#fb6317'])
  skyDots(c, w, y * 0.59, ['#d66b54', '#fb9d65', '#993a37'], 741)
  const cx = rnd(w * 0.5),
    summit = rnd(y * 0.5)
  halo(c, cx, summit, 116, '#ff63189a')
  c = s.layer(0.09)
  const far = seeded(903)
  for (let x = 0; x < w; x += 12) {
    const z = rnd(51 + 22 * far() + 28 * sin(x * 0.04))
    polygon(c, [x - 45, y, x - 6, y - z, x + 4, y - z + 7, x + 61, y], '#632033')
    polygon(c, [x - 46, y, x - 6, y - z, x - 18, y - z + 41], '#872636')
  }
  haze(c, w, y, 96, '#e43927')
  c = s.layer(0.175)
  for (let i = 0; i < 22; i++) {
    const u = rng() * Math.PI,
      v = rng() * 72
    disk(
      c,
      cx + v * cos(u),
      summit - v * sin(u) * 0.65,
      8 + v * 0.15,
      rng() > 0.45 ? '#411625' : '#521728',
      0.69,
    )
  }
  for (let i = 0; i < 24; i++) {
    const x = rnd(cx - 28 + rng() * 57),
      yy = rnd(summit - 22 * rng() * rng())
    box(c, x, yy, 3 + floor(rng() * 11), summit - yy + 3, rng() > 0.4 ? '#f95122' : '#ff9f32')
  }
  polygon(
    c,
    [
      cx - 160,
      y,
      cx - 59,
      summit + 35,
      cx - 32,
      summit,
      cx + 33,
      summit + 2,
      cx + 85,
      summit + 60,
      cx + 185,
      y,
    ],
    '#311126',
  )
  for (let i = 0; i < 10; i++) {
    const x = rnd(cx - 30 + i * 7),
      run = (x - cx) * 1.65,
      width = i % 2 ? 5 : 10
    let dx = x
    for (let yy = summit; yy < y; yy++) {
      dx += run / (y - summit) + rng() * 1.4 - 0.7
      box(c, dx, yy, width, 1, '#811e25')
      if (i % 3) {
        box(c, dx + 1, yy, width * 0.7, 1, '#f84516')
        box(c, dx + 2, yy, 2, 1, '#ffb527')
      }
    }
  }
  box(c, cx - 32, summit, 66, 4, '#ffb42e')
  box(c, cx - 25, summit, 49, 2, '#fff28e')
  haze(c, w, y, 67, '#ad281b')
  volcano(s, cx, summit)
  c = s.layer(0.316)
  for (let i = 0; i < w; i += 3) {
    const height = rnd(25 + sin(i * 0.048) * 14 + rng() * 7)
    box(c, i, y - height, 3, height, '#2e1322')
    box(c, i, y - height, 3, 2, '#811c26')
  }
  c = s.layer(0.427)
  gradient(c, w, y - 31, y, ['#d04126', '#fb6821', '#ffbe34'])
  box(c, 0, y - 31, w, 1, '#ff9333')
  c = s.layer(0.563)
  for (let i = 0; i < 2; i++) {
    c.save()
    if (i) {
      c.translate(w, 0)
      c.scale(-1, 1)
    }
    c.translate(s.pad, 0)
    box(c, -s.pad, y - 145, s.pad, 145, '#220d20')
    for (let j = 0; j < 3; j++) {
      const x = [-4, 41, 80][j],
        barY = y - [123, 89, 64][j],
        width = 34 - j * 5
      box(c, x, barY, width, y - barY, '#210f1f')
      box(c, x - 3, barY - 4, width + 6, 6, '#3a1c28')
      box(c, x + 2, barY + 7, width - 4, 4, '#7b2433')
      box(c, x + width - 3, barY + 2, 3, y - barY, '#6e1924')
      for (let k = 0; k < 3; k++) {
        box(c, x + 6 + k * 5, barY + 19, 2, 14, '#a82522')
        box(c, x + 6 + k * 5, barY + 22, 2, 8, '#ff8f28')
      }
    }
    polygon(c, [0, y - 40, 45, y - 18, 96, y - 14, 136, y, 0, y], '#130d19')
    c.restore()
  }
  platform(s, rng, ['#ffd966', '#ff9117', '#cd4317', '#421c27', '#24101b', '#130e20'], 'lava', 4)
  s.live(0.427, (c, t) => {
    for (let i = 0; i < 64; i++) {
      const p = (i * 47 + t * ((i % 6) + 1) * 1.6) % w
      box(c, p, y - 30 + (i % 17), 4 + abs(9 * cos(i + t)), (i % 2) + 1, i % 4 ? '#ff9b24' : '#ffde62')
    }
  })
  const embers = flecks(w, y, 383, 77)
  return (c, t) => {
    for (const [x, yy, n] of embers) {
      const y0 = y - ((y - yy + t * (7 + n)) % y)
      box(c, x + 5 * sin(t + n), y0, n > 12 ? 2 : 1, n > 10 ? 3 : 1, n > 11 ? '#ffbc45' : '#f34822')
    }
  }
}

export function makeStage(index, s) {
  const build = [null, city, harbor, arctic, core][index]
  const motion = build(s.layer(0), s.span, s.h, s.y, seeded(790 + index), s)
  if (motion) s.live([0, 0.49, 0.16, 0.8, 0.74][index], motion)
}

// An air lane high above the express train. The grouped lights recede behind
// the roof antennas; nearer cables remain in front of the buildings.
function cityTraffic(s) {
  const { span: w, y, pad } = s
  s.live(0.074, (c, t) => {
    for (let j = 0; j < 5; j++) {
      const d = j % 2 ? 1 : -1,
        u = (t * (14 + 5 * j) + j * 91 + 13) % (w + 36)
      const x = d === 1 ? u : w - u,
        yy = y * 0.37 + j * 7 + sin(t * 0.5 + j) * 2
      box(c, x, yy, -d * 22, 1, '#cc82ff42')
      box(c, x, yy, -d * 9, 2, '#9781c6')
      box(c, x - d, yy, 2, 1, '#ffffbd')
      box(c, x - d * 8, yy, 1, 1, '#ff6483')
    }
  })
  const c = s.layer(0.53)
  for (let j = 0; j < 2; j++) {
    c.save()
    if (j) {
      c.translate(w, 0)
      c.scale(-1, 1)
    }
    for (let a = 0; a < 2; a++) {
      for (let i = 0; i < 113; i++) {
        box(c, pad - 4 + i, y - 105 - a * 3 + sin(i / 36) * 16 + i * (0.34 + a * 0.08), 1, 1, '#150d2d')
      }
    }
    box(c, pad + 105, y - 73, 3, 59, '#1b1038')
    box(c, pad + 105, y - 74, 3, 2, '#ff7993')
    box(c, pad + 100, y - 69, 13, 2, '#20143c')
    c.restore()
  }
}
function dockPosts(s) {
  const { span: w, pad, y } = s
  const c = s.layer(0.702)
  for (let side = 0; side < 2; side++) {
    c.save()
    if (side) {
      c.translate(w, 0)
      c.scale(-1, 1)
    }
    c.translate(pad, 0)
    for (let i = 0; i < 2; i++) {
      const x = i ? 66 : 4,
        yy = y - 42 + i * 7
      box(c, x, yy, 6, 46, '#271935')
      box(c, x, yy, 2, 46, '#71333d')
      for (let j = 0; j < 3; j++) box(c, x - 2, yy + j * 2, 10, 1, '#ac684f')
      if (i) {
        box(c, x - 1, yy - 11, 8, 10, '#291731')
        halo(c, x + 3, yy - 6, 16, '#ff994d77')
        box(c, x + 1, yy - 9, 4, 6, '#ffb36a')
        box(c, x + 2, yy - 8, 2, 4, '#fff299')
      }
    }
    for (let i = 0; i < 61; i++) {
      const yy = y - 39 + i * 0.11 + 11 * sin(i / 19.42)
      box(c, i + 6, yy, 1, 2, '#281731')
      if (i % 3 === 0) box(c, i + 6, yy, 1, 1, '#a0563c')
    }
    c.restore()
  }
  const far = s.layer(0.19)
  for (let i = 0; i < 2; i++) {
    const x = s.at(i ? 0.87 : 0.36),
      yy = rnd(y * 0.79) + 3
    polygon(far, [x - 11, yy, x + 12, yy, x + 6, yy + 4, x - 6, yy + 4], '#78315d')
    polygon(far, [x - 9, yy - 1, x, yy - 16, x, yy - 1], '#ffe0ab')
    polygon(far, [x + 2, yy - 16, x + 10, yy - 2, x + 2, yy - 1], '#cd6761')
    box(far, x, yy - 18, 1, 20, '#722d4b')
  }
}

function aurora(s) {
  const { span: w, y } = s
  // An independent ribbon with a travelling crest crosses the static curtain.
  s.live(0.054, (c, t) => {
    for (let i = 0; i < w; i += 3) {
      const u = (i - s.pad) / s.view
      const a = y * 0.385 + sin(u * 8 - t * 0.38) * 8 + sin(u * 4 + 2.8) * 18
      const len = 11 + 8 * sin(i * 0.048 + t * 0.52) + 7 * (1 + cos(i * 0.2))
      c.globalAlpha = 0.46 + 0.24 * sin(i * 0.04 - t * 0.87) + 0.13 * sin(u * 7 + t)
      box(c, i, a - len, 3, len, '#52ece923')
      box(c, i, a - len * 0.41, 3, len * 0.41, '#4fecee24')
      box(c, i, a, 3, 1, '#acfff785')
    }
  })
  const c = s.layer(0.745)
  for (let i = 0; i < 2; i++) {
    c.save()
    c.translate(i ? w - s.pad : s.pad, y - 12)
    if (i) c.scale(-1, 1)
    for (let j = 0; j < 4; j++) {
      const dx = 15 * j - 9,
        h = [33, 18, 11, 9][j]
      polygon(c, [dx - 8, 0, dx - 8, -h + 6, dx + 2, -h, dx + 11, -6, dx + 5, 2], '#2466a1')
      polygon(c, [dx, -3, dx + 2, -h, dx + 11, -6, dx + 5, 2], '#64c9de')
      polygon(c, [dx - 8, -h + 6, dx + 2, -h, dx + 4, -h + 5, dx - 3, -h + 10], '#c1f5fc')
    }
    c.restore()
  }
}
function volcano(s, x, y) {
  const debris = flecks(55, 20, 47, 32)
  s.live(0.175, (c, t) => {
    halo(c, x, y - 10, 56 + 3 * sin(t * 4), '#ff5b1764')
    for (const [u, v, k] of debris) {
      const q = (t * (0.72 + v * 0.013) + k) % 1
      const yy = y - 4 * q * (1 - q) * (13 + v)
      box(
        c,
        x + u - 28 + (u - 29) * 0.63 * q,
        yy,
        1 + k * 0.1,
        1 + v * 0.12,
        q < 0.43 ? '#ffed65' : '#ff7725',
      )
    }
  })
  const c = s.layer(0.763)
  for (let j = 0; j < 2; j++) {
    c.save()
    if (j) {
      c.translate(s.span, 0)
      c.scale(-1, 1)
    }
    for (let i = 0; i < 11; i++) {
      const x = s.pad - 57 + i * 12,
        yy = s.y - 83 + 4 * i + sin(i * 3.4 + 1.4) * 9
      polygon(c, [x - 4, s.y, x, yy + 2, x + 9, yy, x + 15, yy + 4, x + 14, s.y], '#230e21')
      polygon(c, [x + 9, yy, x + 15, yy + 4, x + 14, s.y, x + 8, s.y], '#591624')
      box(c, x + 2, yy, 11, 2, '#99241b')
      box(c, x + 12, yy + 4, 2, 14, '#aa3319')
    }
    c.restore()
  }
}
