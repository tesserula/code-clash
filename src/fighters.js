import { raster, surface } from './pixels.js'

import { black, bone, rust, pink, mint, tints, joint, glove, boot } from './art-kit.js'
import { beast } from './beasts.js'
import { clawTips, shell, jacket, rabbitEars, rabbitFace, flyingShoe } from './signatures.js'
import { hand, shoe } from './armory.js'

// Poses share a handful of anatomical controls, while the silhouette and
// motion of each part are specific to the species. Positive X faces the foe.
function pose(action, frame) {
  const phase = (Math.PI * frame) / 4
  const wave = Math.sin(phase)
  const step = action === 'walk' ? wave * 6 : 0
  const s = {
    wave,
    step,
    breath: Math.round(Math.sin(phase) * 1.6),
    x: 0,
    y: 0,
    tilt: 0,
    reach: 0,
    up: 0,
    back: 0,
    guard: false,
    air: false,
    hurt: false,
    hit: false,
    wind: false,
    victory: false,
    dead: false,
    blink: action === 'blink',
    skill: false,
  }
  switch (action) {
    case 'walk':
      s.breath = Math.round(-Math.abs(step) * 0.55)
      s.tilt = 0.09
      s.x = 2
      break
    case 'jump':
      s.air = true
      s.tilt = -0.09
      s.breath = 0
      s.up = 6
      break
    case 'fall':
      s.air = true
      s.tilt = 0.11
      s.y = 1
      s.up = 8
      s.back = 5
      break
    case 'guard':
      s.guard = true
      s.y = 7
      s.tilt = 0.1
      s.x = -3
      s.breath = 0
      break
    case 'dash':
      s.tilt = 0.33
      s.x = 9
      s.y = 5
      s.back = -8
      s.breath = 0
      break
    case 'hurt':
      s.hurt = true
      s.x = -6
      s.y = -3
      s.tilt = -0.29
      s.up = -9
      s.breath = 0
      break
    case 'follow':
      s.tilt = 0.18
      s.x = 7
      s.y = 2
      s.reach = 14
      s.up = 6
      s.back = -6
      s.breath = 0
      break
    case 'recover':
      s.tilt = 0.07
      s.x = 1
      s.y = 4
      s.reach = -5
      s.up = -3
      s.back = -1
      s.breath = 0
      break
    case 'ko':
      s.hurt = true
      s.dead = true
      s.breath = 0
      break
    case 'win':
      s.victory = true
      s.tilt = -0.08
      s.y = -2
      s.up = 15
      s.back = 13
      break
    case 'wind':
      s.wind = true
      s.tilt = -0.15
      s.reach = -16
      s.x = -4
      s.y = 3
      s.back = 5
      s.up = -5
      s.breath = 0
      break
    case 'coil':
      s.wind = true
      s.tilt = -0.3
      s.reach = -20
      s.x = -6
      s.y = 5
      s.up = 5
      s.back = 13
      s.breath = 0
      break
    case 'punch':
      s.hit = true
      s.x = 5
      s.tilt = 0.16
      s.reach = 25
      s.up = 1
      s.breath = 0
      break
    case 'hook':
      s.hit = true
      s.x = 7
      s.tilt = 0.23
      s.reach = 29
      s.up = 7
      s.back = -5
      s.breath = 0
      break
    case 'smash':
      s.hit = true
      s.x = 10
      s.tilt = 0.27
      s.reach = 38
      s.up = 13
      s.back = 6
      s.breath = 0
      break
    case 'kick':
      s.air = true
      s.hit = true
      s.x = -3
      s.tilt = -0.28
      s.reach = 30
      s.up = -10
      s.breath = 0
      break
    case 'cast':
      s.hit = true
      s.skill = true
      s.x = 6
      s.tilt = 0.23
      s.reach = 18
      s.up = 2
      s.back = 10
      s.breath = 0
      break
    case 'rush':
      s.hit = true
      s.skill = true
      s.x = 8
      s.tilt = 0.35
      s.reach = 29
      s.up = 9
      s.back = -9
      s.breath = 0
      break
    case 'charge':
      s.y = 6
      s.wind = true
      s.tilt = -0.12
      s.reach = -18
      s.up = -8
      s.back = 4
      s.breath = Math.sign(wave)
      break
  }
  return s
}

function claw(p, angle, closed) {
  p.group(0, 0, angle, () => {
    if (closed) {
      p.p('M-14 0Q-14 -14 -3 -15Q10 -17 15 -7L11 -2L16 1Q15 13 1 14Q-13 14 -14 0Z', rust[0], black, 2.7)
      p.p('M-12 0Q-13 -11 -3 -13Q8 -16 13 -7L8 -3L0 -2L13 1Q8 10 -3 9Q-10 7 -12 0', rust[2])
      p.l('M-8 -6Q-2 -13 7 -10', rust[3], 3)
      p.l('M-6 -8L-2 -10', rust[4], 2)
      p.l('M12 -3L2 -2', black, 2)
    } else {
      p.p(
        'M-3 15Q-18 12 -17 -2Q-16 -14 -5 -20L-4 -6L1 -3L5 -6L8 -19Q20 -11 16 3Q14 15 -3 15Z',
        rust[0],
        black,
        2.8,
      )
      p.p('M-15 2Q-17 -11 -6 -18L-5 -6L0 -1L6 -5L9 -17Q18 -9 15 1L11 8L3 11L-8 10Z', rust[1])
      p.p('M-15 1Q-16 -10 -6 -18L-5 -6L0 -1L6 -5L9 -17Q15 -11 14 -3L10 4Q3 10 -9 6Z', rust[2])
      p.p('M-15 0Q-16 -10 -6 -18L-6 -12Q-11 -7 -12 0Z M9 -16L12 -11L8 -8Z', rust[3])
      p.l('M-12 -8L-8 -13', rust[4], 2.2)
      p.r(-13, -5, 2, 2, rust[3])
    }
    clawTips(p, closed)
  })
}

function crab(p, s) {
  const y = -31 + s.breath + s.y
  // Three pairs of legs alternate independently while walking.
  for (const side of [-1, 1])
    for (let i = 0; i < 3; i++) {
      const root = (23 - i * 8) * side
      const dx = side * (39 - i * 10) + s.step * (i % 2 ? 1 : -1) + (s.air ? side * 3 : 0)
      const dy = -3 - (i % 2) + (s.air ? -7 + i : 0) - Math.max(0, s.step * (i % 2 ? -1 : 1))
      const ky = y + 11 + i * 1.8
      p.p(
        `M${root + s.x} ${y + 6} L${dx} ${ky - 4} L${dx + side * 4} ${ky + 2} L${dx + side * 2} ${dy} L${dx - side * 1} ${dy + 2} L${dx - side * 4} ${ky + 4} L${root} ${y + 16}Z`,
        rust[1],
        black,
        2.5,
      )
      p.l(`M${root} ${y + 10}L${dx} ${ky}L${dx + side} ${dy - 4}`, rust[2], 3)
      p.r(dx - 2, ky - 2, 4, 2, rust[3])
    }
  const lx = -46 - s.back / 2 + (s.guard ? 15 : 0) + s.step * 0.55
  const ly = y - 23 - s.back - s.wave * 2.8 + (s.guard ? -2 : 0) - (s.hurt ? 14 : 0)
  const rx = (s.guard ? 27 : 45) + s.reach * 0.67 + s.x * 0.5
  const ry = y - 12 - s.up - s.wave * 1.5 + (s.guard ? -8 : 0) + (s.hit ? 10 : 0)
  joint(p, `M${-25 + s.x} ${y + 5}L${lx + 4} ${y + 2}L${lx} ${ly}`, rust, 7)
  joint(p, `M${25 + s.x} ${y + 6}L${rx - 5} ${s.hit ? ry + 2 : y + 2}L${rx} ${ry}`, rust, 8)
  if (!s.guard) p.group(lx, ly, 0, () => claw(p, s.hurt ? -0.78 : -0.31 + s.wave * 0.07, false))
  p.group(s.x, y, s.tilt, () => {
    p.p(
      'M-34 0Q-34 -15 -18 -20Q-4 -24 14 -21Q30 -18 34 -4L36 4L31 6L30 11Q21 19 4 20Q-12 22 -25 14L-32 10L-31 6L-36 4Z',
      rust[0],
      black,
      3,
    )
    p.p('M-34 3L-30 -9Q-23 -21 -2 -21Q28 -22 32 -6L34 2L29 5Q26 14 4 16Q-17 17 -30 7L-29 5Z', rust[1])
    p.p('M-31 1L-29 -9Q-21 -20 -1 -21Q25 -22 31 -7L33 1L28 2Q21 12 7 13Q-19 14 -31 1', rust[2])
    p.p('M-30 -5Q-22 -20 -5 -20L7 -19Q-13 -17 -23 -8Z', rust[3])
    p.p('M-29 -2L-23 -5L-22 -1L-27 1Z M-20 -5L-18 -6L-17 -4L-19 -3Z M27 -6L31 -4L31 -1L28 -2Z', rust[3])
    p.l('M-27 -9L-20 -15', rust[4], 2.5)
    p.r(-23, 3, 4, 2, rust[1])
    p.r(-16, 4, 3, 2, rust[3])
    shell(p, s)
    // Eye stalks and expressive brows.
    for (const side of [-1, 1]) {
      const ex = 4 + side * 13
      p.group(ex, -18 - side * 0.7, 0, () => {
        if (s.blink) {
          p.l('M-7 1Q0 -4 8 0', black, 3.8)
          return
        }
        p.e(0, 0, 10, 10.7, bone, black, 2.8)
        p.p('M-8 3Q-1 11 8 3Q0 15 -8 3', '#ffd5a6')
        if (s.dead) {
          p.l('M-4 -4L4 4 M4 -4L-4 4', black, 3)
        } else if (s.victory) {
          p.l('M-4 2Q0 -6 5 1', black, 2.6)
        } else {
          p.e(s.hurt ? 0 : 3, s.hurt ? 0 : 1, s.hurt ? 2.4 : 3.4, 4, black)
          if (!s.hurt) p.r(3, -2, 2, 2, '#ffffff')
          if (!s.hurt) p.l(side === -1 ? 'M-10 -9L8 -4' : 'M-8 -4L9 -10', black, 3.2)
        }
      })
    }
    if (s.hurt || s.hit || s.victory) {
      p.p('M-5 3Q5 -9 16 -2L15 7L6 10L-2 8Z', black, black, 1.8)
      p.p('M0 7Q5 1 12 5L12 7L6 9Z', '#ff5880')
      p.p('M3 -1H12L10 2H4Z', bone)
    } else {
      p.p('M-6 -1Q7 5 18 -3Q15 9 7 9Q-1 8 -6 -1Z', bone, black, 2.2)
      p.l('M1 3L3 6 M12 2L11 5', '#faaf84', 1.2)
    }
    p.r(21, -4, 6, 2, '#ff4625')
    p.r(-14, -4, 6, 2, '#ff4625')
  })
  if (s.guard) p.group(-15, ly + 12, 0.6, () => claw(p, 0.33, true))
  p.group(rx, ry, 0, () =>
    claw(p, s.hit ? -0.06 : s.hurt ? 0.95 : 0.28 - s.wave * 0.06, s.hit || s.wind || s.guard),
  )
}

function bunny(p, s) {
  const flyingKick = s.skill && s.reach === 29
  if (flyingKick) {
    s.x = -13
    s.y = -7
    s.tilt = -0.25
    s.breath = 0
  }
  const y = -34 + s.breath + s.y
  const hip = s.x * 0.4 - 4
  let a = -23 + s.step,
    b = 16 - s.step
  let ay = -4 + (s.air ? -11 : 0) - Math.max(0, s.step),
    by = -4 + (s.air ? -5 : 0) + Math.min(0, s.step)
  if (s.hit && s.air) {
    b = 53
    by = -37
  }
  if (flyingKick) {
    a = -21
    ay = -13
    b = 62
    by = -30
  }
  p.e(-19 + hip, y + 12, 7.5, 7, pink[4], black, 2.5)
  joint(p, `M${hip} ${y + 14}L${a + 6} ${y + 17}L${a} ${ay - 4}`, pink, 10)
  shoe(p, pink, 'moonbit', a, ay, flyingKick ? -0.37 : 0.04, -1)
  if (flyingKick) {
    p.p(
      'M-14 -27L-12 -35Q2 -34 14 -35L49 -39L55 -25L12 -21L-5 -17L-17 -16L-23 -8L-34 -7L-31 -15Z',
      pink[0],
      black,
      3,
    )
    p.p('M-16 -26L-9 -35L8 -32L47 -38L53 -28L4 -22L-14 -22L-27 -12L-30 -14Z', pink[2])
    p.l('M16 -33L44 -36', pink[3], 2)
    p.p('M43 -40L51 -40Q67 -53 72 -39L71 -28Q69 -19 56 -22L51 -24H44Z', pink[0], black, 3)
    p.p('M45 -38H53Q63 -47 70 -40L69 -31Q68 -25 57 -26L45 -28Z', pink[2])
    p.l('M57 -39Q63 -44 67 -38V-33', pink[4], 3.5)
    p.l('M53 -38L53 -29', black, 2)
    flyingShoe(p)
  } else {
    joint(p, `M${hip} ${y + 12}L${b - 1} ${s.hit && s.air ? by : y + 16}L${b} ${by - 5}`, pink, 11)
    shoe(p, pink, 'moonbit', b, by, s.air ? -0.72 : 0, 1)
  }
  const hx = 6 + s.x,
    hy = y - 17
  const fx = flyingKick ? 25 : 31 + s.reach + s.x * 0.6,
    fy = flyingKick ? -48 : y - 4 - s.up + s.wave * 1.5
  joint(p, `M${hx} ${y}L${fx - 9} ${s.hit ? fy + 3 : y + 9}L${fx} ${fy}`, pink, 9)
  p.group(hip, y + 6, s.tilt + 0.22, () => {
    p.p('M-14 11L-13 0L-10 -10Q-7 -17 9 -11L15 -8L12 10Q1 20 -14 11Z', pink[0], black, 2.6)
    p.p('M-13 8L-9 -11L12 -8L10 9Q1 17 -13 8Z', pink[2])
    p.p('M-6 7Q-2 -3 3 -3Q-1 2 2 4Q6 8 10 4Q5 14 -6 7', '#ff88b6')
    jacket(p, s)
  })
  p.group(hx, hy, s.tilt * 0.78 - 0.065, () => {
    p.group(-7, -13, 0.08 + s.wave * 0.054, () => {
      p.p('M-4 3Q-15 -16 -32 -17Q-48 -18 -43 -28Q-39 -37 -23 -32Q-6 -28 4 -4L5 3Z', pink[0], black, 2.7)
      p.p('M-3 1Q-11 -20 -32 -20Q-46 -21 -42 -28Q-38 -35 -25 -31Q-8 -28 3 -3Z', pink[2])
      p.p('M-41 -26Q-36 -35 -22 -28L-21 -26Q-29 -29 -41 -26Z', pink[3])
      p.l('M-36 -29L-29 -30', pink[4], 2.4)
    })
    p.group(-8, -12, -0.07 + s.wave * 0.035, () => {
      p.p(
        'M-1 9Q-15 -4 -31 -1Q-57 5 -61 -6Q-66 -19 -49 -19Q-39 -19 -30 -15Q-6 -14 5 4Z',
        pink[0],
        black,
        2.8,
      )
      p.p('M-1 7Q-16 -8 -35 -4Q-57 1 -60 -9Q-62 -19 -46 -18L-28 -14Q-6 -12 4 5Z', pink[2])
      p.p('M-60 -9Q-61 -20 -44 -17L-32 -14Q-47 -15 -60 -9Z', pink[3])
      p.l('M-54 -14L-47 -16L-42 -15', pink[4], 2.5)
      p.l('M-29 -12L-25 -12', pink[3], 1.6)
      rabbitEars(p, s)
    })
    p.p('M-26 -1Q-24 -20 -3 -20Q16 -21 24 -8Q32 4 20 14Q10 22 -6 19Q-25 17 -26 -1Z', pink[0], black, 3)
    p.p('M-24 -3Q-20 -19 -3 -19Q17 -20 24 -5Q26 8 13 13Q2 18 -12 13Q-24 9 -24 -3', pink[2])
    p.p('M-21 -9Q-12 -21 4 -18L9 -15Q-8 -18 -15 -7Z', pink[3])
    p.l('M9 -16L15 -13', pink[4], 2)
    if (s.hurt) p.e(9, 11, 4, 3, black)
    else if (s.hit || s.victory) p.p('M2 8L17 7Q10 17 2 8Z', bone, black, 2)
    else p.l('M2 10Q8 13 15 8', black, 2.2)
    rabbitFace(p, s)
    p.group(0, s.hurt ? -5 : -1, s.hurt ? -0.2 : 0.02, () => {
      const rim =
        'M-31 -6L-22 -8L-20 -10L2 -8L6 -6L8 -8L29 -10L31 -8L29 2L23 8H12L8 5L5 -1L2 5L-3 7H-15L-21 2L-22 -4L-31 -3Z'
      p.p(rim, mint, black, 2.3)
      p.p('M-18 -7L1 -5L-1 1L-4 4H-14L-18 0Z M10 -5L28 -7L26 1L22 5H14L11 2Z', '#00191b')
      p.p(
        'M-16 -4L-11 -4L-16 1Z M-14 2L-7 -5L-4 -5L-12 3H-14Z M12 -3L16 -4L12 1Z M13 2L20 -5L23 -5L15 3Z',
        '#26edba',
      )
      p.l('M-19 -9L-9 -8 M17 -8L27 -9', '#fffda4', 1.4)
      if (!s.hurt && s.wave >= -0.5) {
        p.p('M-13 -15L-12 -10L-8 -9L-12 -8L-13 -4L-14 -8L-18 -9L-14 -10Z', '#fff')
      }
    })
  })
  const lx = flyingKick ? -34 : s.guard ? -3 : s.x * 0.4 - 20 - s.back * 0.5
  const ly = flyingKick ? -34 : s.guard ? y - 11 : y + 2 - s.back - s.wave * 2
  joint(p, `M${hip - 4} ${y}L${hip - 16} ${y + 12}L${lx} ${ly}`, pink, 8)
  hand(p, s, pink, 'moonbit', lx, ly, s.guard ? 0.25 : -0.19, flyingKick ? 0.82 : 1, -1)
  hand(
    p,
    s,
    pink,
    'moonbit',
    s.guard ? 20 : fx,
    s.guard ? y - 11 : fy,
    flyingKick ? 0.3 : s.hit ? 1.2 : 0.22,
    flyingKick ? 0.82 : s.hit ? 1.24 : 1.02,
    1,
  )
}

const cache = new Map()
const actors = { rust: crab, moonbit: bunny }
export const anchor = { x: 90, y: 124 }
function recolor(img) {
  // A second costume always uses the same mask, including on WebKit without
  // Canvas filters. Preserve lightness by rotating, rather than scaling, RGB.
  const out = surface(img.width, img.height),
    c = out.getContext('2d')
  c.drawImage(img, 0, 0)
  const pixels = c.getImageData(0, 0, out.width, out.height)
  const a = pixels.data
  for (let i = 0; i < a.length; i += 4)
    if (a[i + 3]) {
      const r = a[i]
      a[i] = a[i + 2]
      a[i + 2] = a[i + 1]
      a[i + 1] = r
    }
  c.putImageData(pixels, 0, 0)
  return out
}
const marked = new Set(['js', 'ts', 'c', 'bash', 'r', 'haskell'])
export function sprite(id, action = 'idle', frame = 0, dir = 1, alt = false) {
  frame = action === 'ko' ? 0 : ((frame % 8) + 8) % 8
  const flipped = marked.has(id) && dir < 0
  const key = id + ':' + action + ':' + frame + (flipped ? ':r' : '') + (alt ? ':alt' : '')
  if (cache.has(key)) return cache.get(key)
  if (alt) {
    const img = recolor(sprite(id, action, frame, dir, false))
    cache.set(key, img)
    return img
  }
  const s = pose(action, frame)
  s.flipped = flipped
  let img = raster(200, 130, (p) => {
    p.group(
      s.dead ? (id === 'rust' ? 100 : 119) : anchor.x,
      s.dead ? (id === 'rust' ? 41 : 61) : anchor.y,
      s.dead ? (id === 'rust' ? Math.PI : -1.52) : 0,
      () => {
        ;(actors[id] || beast)(p, s, tints[id], id)
      },
      s.dead && id !== 'rust' ? 0.88 : 1,
      s.dead ? 0.91 : 1,
    )
  })
  if (s.dead) {
    // Anchor the rotated sprite on the floor regardless of ear or claw size.
    const data = img.getContext('2d').getImageData(0, 0, 200, 130).data
    let x0 = 200,
      x1 = 0,
      y1 = 0
    for (let i = 0; i < 200 * 130; i++)
      if (data[i * 4 + 3] > 100) {
        x0 = Math.min(x0, i % 200)
        x1 = Math.max(x1, i % 200)
        y1 = Math.floor(i / 200)
      }
    const aligned = surface(200, 130)
    aligned.getContext('2d').drawImage(img, anchor.x - Math.round((x0 + x1) / 2), anchor.y - y1 - 1)
    img = aligned
  }
  if (cache.size > 750) cache.delete(cache.keys().next().value)
  cache.set(key, img)
  return img
}

export function drawFighter(ctx, id, pose, frame, x, y, size = 1, dir = 1, flash = 0, alt = false) {
  const img = sprite(id, pose, frame, dir, alt)
  ctx.save()
  ctx.translate(Math.round(x), Math.round(y))
  ctx.scale(size * dir, size)
  ctx.drawImage(img, -anchor.x, -anchor.y)
  if (flash > 0) {
    ctx.globalCompositeOperation = 'lighter'
    ctx.globalAlpha = flash
    ctx.drawImage(img, -anchor.x, -anchor.y)
  }
  ctx.restore()
}

const thumbs = new Map()
export function portrait(id, dir = 1, alt = false) {
  const key = id + ':' + dir + ':' + alt
  if (thumbs.has(key)) return thumbs.get(key)
  const a = surface(80, 60),
    c = a.getContext('2d')
  const [x, y, diameter] = {
    rust: [3, -36, 100],
    moonbit: [0, -55, 92],
    python: [0, -51, 93],
    go: [-1, -51, 88],
    swift: [-1, -48, 88],
    scala: [-1, -51, 94],
    dart: [-2, -48, 89],
    cs: [0, -48, 92],
    kotlin: [-2, -49, 90],
    ts: [-2, -49, 85],
    c: [1, -49, 84],
    ocaml: [0, -49, 88],
    ruby: [0, -52, 87],
    lua: [-1, -55, 88],
    java: [-2, -57, 92],
    cpp: [-1, -51, 85],
    php: [1, -47, 91],
    zig: [-1, -56, 88],
    julia: [0, -54, 88],
    bash: [0, -50, 86],
    elixir: [1, -55, 88],
  }[id] || [0, -46, 80]
  const img = sprite(id, 'idle', 0, dir, alt)
  c.imageSmoothingEnabled = false
  if (dir < 0) {
    c.translate(a.width, 0)
    c.scale(-1, 1)
  }
  c.drawImage(
    img,
    anchor.x + x - diameter / 2,
    anchor.y + y - Math.floor(diameter * 0.375),
    diameter,
    Math.floor(diameter * 0.75),
    0,
    0,
    80,
    60,
  )
  thumbs.set(key, a)
  return a
}
