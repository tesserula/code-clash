// Timing is in 60 Hz frames, coordinates in arena pixels, Y positive upwards.
export const meleeStyles = new Set(['dash', 'ram', 'zig', 'blink', 'upper', 'slash', 'steam'])
const melee = {
  //                      windup, active, recovery, range, damage, launch, drive
  dash: [8, 16, 14, 92, 17, 3.1, 7.8],
  ram: [15, 21, 17, 73, 18, 4.9, 6.6],
  zig: [7, 18, 13, 82, 18, 4.6, 8.3],
  blink: [14, 7, 15, 85, 17, 4.1, 1.1],
  upper: [6, 15, 14, 85, 19, 7.6, 3.65],
  slash: [13, 8, 17, 117, 18, 6, 1.4],
  steam: [7, 18, 12, 105, 5.8, 2.5, 1.68],
}
export function ability(style, ultimate) {
  const [start, active, recovery, reach, power, lift, drive] = melee[style] || [12, 1, 18, 0, 0, 0, 0]
  return {
    start: start + (ultimate ? 3 : 0),
    active: active + (ultimate && drive ? 7 : 0),
    total: start + active + recovery + (ultimate ? (drive ? 10 : 3) : 0),
    reach: reach + (ultimate && reach ? 20 : 0),
    power,
    lift,
    drive,
    style,
    ultimate,
    cool:
      {
        ram: 204,
        blink: 202,
        clone: 214,
        wheel: 207,
        homing: 202,
        drain: 183,
        meteor: 196,
        sand: 187,
        quake: 183,
      }[style] || 170,
  }
}

// A projectile keeps its owner, colour and behaviour even after a side switch.
// Offsets for delayed shots are measured from the original position of the cast.
export function cast(game, a, foe, move) {
  const { style, ultimate: ex } = move
  const dir = a.dir,
    startX = a.x + dir * 28,
    startY = a.y + 34
  const target = foe.x
  const add = (cfg = {}) => {
    const p = {
      owner: a.side,
      ex,
      style,
      x: startX,
      y: startY,
      vx: dir * 5.4,
      vy: 0,
      ax: 0,
      ay: 0,
      dir,
      age: 0,
      delay: 0,
      ttl: 126,
      r: 9,
      h: 10,
      power: 14,
      lift: 3.3,
      trail: [],
      pierce: false,
      canHit: 0,
      tag: 0,
      ...cfg,
    }
    if (ex) {
      p.r *= 1.26
      p.h *= 1.28
      p.lift += 0.65
      p.power *= 1.65
    }
    game.bolts.push(p)
  }
  switch (style) {
    case 'wheel':
      add({ vx: dir * 6.6, r: 14, h: 14, power: 9, ttl: 93, pierce: true })
      if (ex)
        add({
          vx: dir * 7.2,
          y: startY + 11,
          r: 12,
          h: 12,
          power: 3.85,
          ttl: 87,
          pierce: true,
          delay: 13,
          tag: 1,
        })
      break
    case 'fangs':
      add({ vx: dir * 6, y: startY - 8, power: 9.7, lift: 1.8 })
      add({ vx: dir * 7.4, y: startY + 11, power: 9, delay: 16 })
      if (ex) add({ vx: dir * 8, y: startY + 3, power: 6, delay: 29, tag: 1 })
      break
    case 'delay':
      add({ x: target, y: 75, vx: 0, delay: 22, ttl: 9, r: ex ? 34 : 24, h: 75, power: 19, lift: 5 })
      if (ex)
        for (const d of [-1, 1])
          add({ x: target + d * 52, y: 75, vx: 0, delay: 35, ttl: 9, r: 21, h: 75, power: 8, tag: 1 })
      break
    case 'clone':
      for (let i = 0; i < (ex ? 3 : 2); i++)
        add({
          vx: dir * (5.2 + i * 0.4),
          y: 23,
          r: 15,
          h: 21,
          power: i === 2 ? 5 : 9,
          lift: 2.1 + i,
          delay: i * 16,
          tag: i,
        })
      break
    case 'homing':
      add({ y: startY + 8, vx: dir * 4.1, vy: 2.4, r: 10, h: 8, power: 15 })
      if (ex) add({ y: startY + 13, vx: dir * 4, vy: 4.3, power: 9, delay: 18, tag: 1 })
      break
    case 'bounce':
      add({ vx: dir * 5.6, vy: -2.5, ay: -0.22, power: 16, r: 12, h: 12 })
      if (ex) add({ vx: dir * 6.5, vy: 3.1, ay: -0.25, power: 9, delay: 12, tag: 1 })
      break
    case 'quake':
      add({ vx: dir * 5.9, y: 11, r: 19, h: 12, power: 16, lift: 6 })
      if (ex) add({ vx: dir * 7, y: 24, r: 18, h: 24, power: 8, lift: 5, delay: 20, tag: 1 })
      break
    case 'drain':
      add({ vx: dir * 5.6, vy: 0.5, power: 14, lift: 3.4, r: 13, h: 12 })
      if (ex) add({ vx: dir * 6.2, power: 8, delay: 15, tag: 1 })
      break
    case 'meteor':
      add({
        x: target - dir * 75,
        y: 174,
        vx: dir * 3.6,
        vy: -6.3,
        ay: -0.18,
        r: 19,
        h: 20,
        power: 15,
        lift: 5.2,
      })
      if (ex)
        add({
          x: target - dir * 30,
          y: 175,
          vx: dir * 2,
          vy: -8.7,
          power: 9,
          r: 24,
          h: 24,
          delay: 13,
          tag: 1,
        })
      break
    case 'tri':
      for (let i = -1; i < 2; i++) add({ vx: dir * 6.4, vy: 1.86 * i, power: 7.6, r: 9, h: 7, tag: i })
      break
    case 'steps':
      for (let i = 0; i < (ex ? 4 : 3); i++)
        add({
          x: a.x + (56 + i * 64) * dir,
          y: 32 + i * 5,
          vx: 0,
          h: 32 + i * 5,
          r: 22,
          delay: 2 + i * 10,
          ttl: 11,
          power: 8.5,
          lift: 4.5,
          tag: i,
        })
      break
    case 'portal': {
      let d = target + dir * 98
      add({ x: d, y: 34, vx: -dir * 6.2, dir: -dir, delay: 13, power: 15, r: 12, h: 12 })
      if (ex) add({ delay: 16, power: 8, tag: 1 })
      break
    }
    case 'lazy':
      add({ vx: dir * 0.24, r: 15, h: 15, power: 15, lift: 3.7, ttl: 145 })
      if (ex) add({ vx: dir * 0.45, y: startY + 16, delay: 13, power: 10, r: 12, h: 12, tag: 1 })
      break
    case 'arc': {
      const dist = Math.abs(target - a.x)
      const speed = Math.max(2.4, Math.min(7, (dist - 18) / 36))
      add({ vx: dir * speed, vy: 5.1, ay: -0.32, power: 10, lift: 4 })
      add({ vx: dir * (speed + 0.6), vy: 4, ay: -0.32, power: 9, lift: 3, delay: 13, tag: 1 })
      if (ex) add({ vx: dir * 6.5, y: 22, power: 6, r: 12, h: 11, delay: 25, tag: 2 })
      break
    }
    case 'spread':
      for (let i = 0; i < 3; i++)
        add({
          vx: dir * (5.4 + 0.4 * i),
          y: startY + [0, -11, 14][i],
          delay: i * 10,
          r: 8,
          h: 8,
          power: 7,
          lift: 2 + i,
          tag: i,
        })
      break
    case 'sand':
      add({ vx: dir * 3.8, y: 36, h: 34, r: 15, power: 5.8, lift: 3.4, pierce: true, ttl: 136 })
      break
    case 'beam':
      add({
        x: a.x + dir * 232,
        y: a.y + 36,
        vx: 0,
        r: 215,
        h: ex ? 22 : 11,
        power: 16.8,
        delay: 13,
        ttl: 9,
        source: a.x,
      })
      break
  }
}

export function advanceSpell(game, p) {
  const a = game.players[p.owner],
    b = game.players[1 - p.owner]
  if (p.delay > 0) {
    p.delay--
    return true
  }
  if (++p.age > p.ttl) return false
  if (p.age === 1 && (p.style === 'beam' || p.style === 'delay' || p.style === 'meteor'))
    game.tell('release', a, { x: p.x, y: p.y, style: p.style })
  if (p.style === 'wheel') {
    if (!p.returning && (p.age > 37 || p.x > game.width + 7 || p.x < -7)) {
      p.returning = true
      p.power *= 0.87
      p.canHit = Math.min(p.canHit, p.age + 3)
    }
    if (p.returning) {
      p.vx = (a.x > p.x ? 1 : -1) * 7
      p.vy = Math.max(-4, Math.min(4, (a.y + 35 - p.y) * 0.08))
      if (Math.abs(a.x - p.x) < 12) return false
    }
  }
  if (p.style === 'homing') p.vy = Math.max(-4, Math.min(4, (b.y + 34 - p.y) * 0.125))
  if (p.style === 'lazy' && p.age >= 20) p.vx = p.dir * Math.min(9, Math.abs(p.vx) + 0.53)
  if (p.style === 'drain') p.vy = Math.cos(p.age * 0.15) * 1.3
  if (p.style === 'bounce' && p.y <= 11 && p.vy < 0) {
    p.vy = 4.8
    p.y = 11
  }
  p.vx += p.ax
  p.vy += p.ay
  p.x += p.vx
  p.y += p.vy
  if (p.y < -p.h) return false
  if (p.style !== 'beam' && (p.x < -150 || p.x > game.width + 150)) return false
  if (
    p.age >= p.canHit &&
    Math.abs(p.x - b.x) < p.r + 18 &&
    Math.abs(p.y - b.y - 33) < p.h + 29 &&
    b.inv <= 0
  ) {
    game.contact(a, b, {
      damage: p.power,
      lift: p.lift,
      knock: p.style === 'sand' ? 2.1 : 3.65,
      stun: p.style === 'sand' ? 11 : 17,
      skill: true,
      ex: p.ex,
      projectile: p,
      dir: p.dir,
    })
    if (!p.pierce) return false
    if (p.style === 'wheel') p.canHit = p.returning ? Infinity : p.age + 55
    else {
      p.canHit = p.age + 10
      if (++p.tag >= (p.ex ? 4 : 3)) return false
    }
  }
  return true
}
