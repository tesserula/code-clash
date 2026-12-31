import { byId } from './roster.js'
import { ability, meleeStyles, cast, advanceSpell } from './skills.js'

export const keys = { left: 1, right: 2, jump: 4, guard: 8, light: 16, heavy: 32, skill: 64, super: 128 }
const { left: L, right: R, jump: J, guard: G, light: A, heavy: B, skill: C, super: D } = keys
export const arenaWidth = 480
export const roundFrames = 60 * 60
const clamp = (x, a, b) => Math.min(b, Math.max(a, x))
const face = (a, b) => (a.x <= b.x ? 1 : -1)
// Approach until the cast is in its useful range. The chase and teleport moves
// cover more ground than a stationary strike, even before the EX extension.
const preferredRange = {
  dash: 205,
  ram: 169,
  zig: 193,
  blink: 315,
  upper: 123,
  slash: 128,
  steam: 120,
  tri: 195,
  steps: 234,
  delay: 340,
}
const normals = {
  jab: { start: 5, active: 4, total: 18, reach: 83, power: 6, lift: 0 },
  hook: { start: 6, active: 4, total: 19, reach: 89, power: 7, lift: 0.8 },
  finish: { start: 9, active: 5, total: 30, reach: 96, power: 10, lift: 4.5 },
  heavy: { start: 13, active: 6, total: 36, reach: 98, power: 16, lift: 5.4 },
  air: { start: 6, active: 10, total: 26, reach: 87, power: 8, lift: 1.8 },
  dive: { start: 9, active: 9, total: 32, reach: 90, power: 13, lift: 2.7 },
}
export const initialStats = () => ({ hits: 0, damage: 0, combo: 0, parries: 0, supers: 0, blocks: 0 })
function fighter(name, side) {
  const ref = byId[name],
    max = Math.round(120 * ref.life)
  return {
    ref,
    side,
    x: side ? 356 : 124,
    y: 0,
    vx: 0,
    vy: 0,
    dir: side ? -1 : 1,
    max,
    hp: max,
    damageBar: max,
    meter: 0,
    cool: 0,
    coolMax: 1,
    grit: 100,
    move: null,
    stun: 0,
    blockstun: 0,
    parry: 0,
    parryCool: 0,
    inv: 0,
    guard: false,
    flash: 0,
    armor: 0,
    walk: 0,
    dash: 0,
    dashCool: 0,
    lastTap: -100,
    lastDir: 0,
    chain: 0,
    chainTime: 0,
    combo: 0,
    comboTime: 0,
    comboDamage: 0,
    hitAgo: 100,
    down: 0,
    previous: 0,
    buffer: 0,
    bufTime: 0,
    airAct: false,
    regen: 0,
    riposte: 0,
    bot: { mask: 0, think: 0, wait: 0, action: 0, life: 0 },
  }
}

export class Match {
  constructor({
    first = 'rust',
    second = 'moonbit',
    mode = 'cpu',
    level = 1,
    random = Math.random,
    skipIntro = false,
  } = {}) {
    this.mode = mode
    this.width = arenaWidth
    this.practice = mode === 'training'
    this.goal = mode === 'arcade' ? 1 : 2
    this.dummy = 0
    this.level = level
    this.random = random
    this.picks = [first, second]
    this.wins = [0, 0]
    this.stats = [initialStats(), initialStats()]
    this.round = 0
    this.frame = 0
    this.events = []
    this.newRound(skipIntro)
  }
  newRound(skip = false) {
    this.round++
    this.players = this.picks.map(fighter)
    if (this.practice) for (const p of this.players) p.meter = 100
    this.bolts = []
    this.contacts = []
    this.left = roundFrames
    this.freeze = 0
    this.end = 0
    this.winner = null
    this.reason = ''
    this.phase = skip ? 'fight' : 'intro'
    this.countdown = this.practice ? 42 : 99
    this.intro = this.countdown
    this.charge = null
    this.chargeTime = 0
    this.tell('ready', this.players[0])
  }
  tell(type, p, more = {}) {
    this.events.push({ type, side: p.side, x: p.x, y: p.y + 31, dir: p.dir, ...more })
  }
  drain() {
    const events = this.events
    this.events = []
    return events
  }
  skipIntro() {
    if (this.phase !== 'intro') return
    this.phase = 'fight'
    this.countdown = 0
    this.tell('start', this.players[0])
  }
  ai(a, b) {
    const s = a.bot,
      r = this.random,
      lvl = this.level
    const d = Math.abs(a.x - b.x),
      toward = face(a, b) > 0 ? R : L,
      away = toward === R ? L : R
    if (s.wait > 0) s.wait--
    if (a.stun > 0 || a.down > 0) {
      s.mask = 0
      s.think = Math.min(s.think, 5)
      return 0
    }
    if (s.think-- > 0) return s.mask
    s.think = [15, 9, 5][lvl] + Math.floor(r() * [12, 10, 7][lvl])
    s.mask = 0
    const hit = b.move,
      meleeDanger = d < 115 && hit && hit.f <= hit.start + hit.active
    const shotDanger = this.bolts.find(
      (p) =>
        p.owner === b.side &&
        p.delay < 10 &&
        Math.abs(p.x - a.x) - p.r < [35, 55, 68][lvl] &&
        Math.abs(p.y + Math.min(0, p.vy) * 4 - a.y - 32) < p.h + 35,
    )
    if ((meleeDanger || shotDanger) && !a.move && r() < [0.16, 0.42, 0.69][lvl] && a.grit > 20) {
      if (shotDanger && shotDanger.vy > -3 && r() < 0.37) {
        s.mask = toward
        return s.mask | J
      }
      return (s.mask = G)
    }
    if (a.move) {
      if (a.move.style === 'dash' && a.move.hit && !a.move.ultimate && r() < [0.1, 0.38, 0.8][lvl]) return B
      if (a.move.hit && ['jab', 'hook'].includes(a.move.kind) && r() < [0.23, 0.64, 0.91][lvl]) {
        s.think = 6
        if (d < 91) return r() < 0.29 ? B : A
      }
      s.think = Math.min(4, s.think)
      return 0
    }
    if (
      b.move &&
      d < 111 &&
      b.move.f >= b.move.start + b.move.active &&
      s.wait <= 0 &&
      r() < [0.2, 0.5, 0.83][lvl]
    ) {
      s.wait = [44, 32, 20][lvl]
      return d <= 80 ? A : B
    }
    const style = a.ref.style
    const close = meleeStyles.has(style)
    const reach = preferredRange[style] ?? 370
    if (a.meter >= 100 && d < (close ? reach + 12 : Math.min(330, reach)) && r() < 0.74) return D
    if (s.wait <= 0) {
      if (!a.cool && d < reach && d > (close ? 22 : 68) && r() < [0.32, 0.58, 0.81][lvl]) {
        s.wait = [39, 28, 19][lvl]
        return C
      }
      if (d < 90 + (lvl === 2 ? 5 : 0) && Math.abs(a.y - b.y) < 70) {
        s.wait = [40, 28, 17][lvl] + Math.floor(r() * [28, 22, 11][lvl])
        if (r() < [0.63, 0.84, 0.97][lvl]) return d > 79 || r() < 0.33 ? B : A
      }
    }
    if (d > 78) {
      if (r() < [0.72, 0.91, 0.98][lvl]) s.mask = toward
      if (d > 120 && d < 240 && !a.y && r() < 0.14) return s.mask | J
    } else if (r() < 0.39 && a.x > 66 && a.x < 414) s.mask = away
    else if (r() < [0.06, 0.25, 0.39][lvl]) s.mask = G
    return s.mask
  }
  tick(leftMask = 0, rightMask = 0) {
    if (this.phase === 'done') return
    this.frame++
    if (this.chargeTime > 0) {
      if (--this.chargeTime === 0) this.charge = null
      return
    }
    if (this.freeze > 0) {
      this.freeze--
      return
    }
    if (this.phase === 'intro') {
      if (--this.countdown <= 0) this.skipIntro()
      else if (this.countdown === 33) this.tell('bell', this.players[0])
      return
    }
    if (this.phase === 'ko') {
      this.end++
      for (const p of this.players) {
        if (this.end > 9) p.damageBar = Math.max(p.hp, p.damageBar - 3)
        if (p.hp <= 0) {
          p.flash = 0
          // The first few frames of the launch play at half speed after a knockout.
          if (this.end > 14 || this.end % 2) this.motion(p)
        } else {
          p.y = Math.max(0, p.y - 5)
          p.flash = 0
        }
      }
      if (this.end >= 112) {
        if (this.wins.some((n) => n >= this.goal)) {
          this.phase = 'done'
          this.tell('done', this.players[this.winner])
        } else this.newRound()
      }
      return
    }
    const [one, two] = this.players
    if (this.practice) rightMask = this.dummy === 1 ? G : this.dummy === 2 ? this.ai(two, one) : rightMask
    else if (this.mode !== 'versus') rightMask = this.ai(two, one)
    this.contacts.length = 0
    this.control(one, two, leftMask)
    this.control(two, one, rightMask)
    this.moveStep(one, two)
    this.moveStep(two, one)
    this.motion(one)
    this.motion(two)
    this.separate(one, two)
    this.melee(one, two)
    this.melee(two, one)
    this.bolts = this.bolts.filter((p) => advanceSpell(this, p))
    for (const [source, target, hit] of this.contacts) this.resolve(source, target, hit)
    if (this.practice) {
      for (const p of this.players) {
        p.meter = 100
        if (p.hp <= 0 || p.hitAgo >= 105) {
          p.hp = p.max
          p.damageBar = p.max
        }
      }
    } else {
      this.left--
      if (one.hp <= 0 || two.hp <= 0 || this.left <= 0) this.conclude()
    }
  }
  conclude() {
    const [a, b] = this.players
    for (const p of this.players) {
      p.finishPose = animation(p, this)
      p.finishMove = p.move ? { ...p.move } : null
    }
    this.phase = 'ko'
    this.end = 0
    this.reason = a.hp <= 0 || b.hp <= 0 ? 'ko' : 'timeout'
    const diff = a.hp * b.max - b.hp * a.max
    this.winner = diff > 0 ? 0 : diff < 0 ? 1 : -1
    if (this.winner >= 0) this.wins[this.winner]++
    this.bolts.length = 0
    this.freeze = Math.max(this.freeze, this.reason === 'ko' ? 13 : 7)
    this.charge = null
    this.chargeTime = 0
    for (const p of this.players) {
      p.move = null
      p.guard = false
      p.walk = 0
      p.stun = 0
      p.inv = 0
      p.down = 0
      p.vx = 0
      if (p.hp <= 0) {
        p.vy = 6.5
        p.vx = -p.dir * 4.6
      }
    }
    this.tell('ko', this.players[Math.max(this.winner, 0)], { reason: this.reason })
  }
  control(p, b, mask) {
    for (const key of [
      'stun',
      'blockstun',
      'flash',
      'inv',
      'dashCool',
      'cool',
      'parryCool',
      'parry',
      'chainTime',
      'comboTime',
      'bufTime',
      'down',
      'riposte',
    ])
      if (p[key] > 0) p[key]--
    if (!p.comboTime) {
      p.combo = 0
      p.comboDamage = 0
    }
    if (!p.chainTime) p.chain = 0
    if (!p.bufTime) p.buffer = 0
    p.hitAgo++
    if (p.hitAgo > 22) p.damageBar = Math.max(p.hp, p.damageBar - 1.3)
    const edge = mask & ~p.previous
    p.previous = mask
    const want = (mask & R ? 1 : 0) - (mask & L ? 1 : 0)
    const attacks = edge & (J | A | B | C | D)
    if (attacks) {
      p.buffer = attacks & D ? D : attacks & C ? C : attacks & B ? B : attacks & A ? A : J
      p.bufTime = 10
    }
    // Keep one deliberate skill press buffered through recovery while held.
    // begin() consumes it so a long hold cannot refire in training mode.
    if ((p.buffer === D && p.meter >= 100 && mask & D) || (p.buffer === C && !p.cool && mask & C))
      p.bufTime = 10
    p.walk = 0
    if (p.down || p.stun) {
      p.guard = false
      return
    }
    if (p.blockstun) {
      p.guard = true
      return
    }
    if (!p.move && !p.dash) p.dir = face(p, b)
    if (p.dash > 0) {
      if (--p.dash > 0) {
        p.vx = p.lastDir * 6.5
        return
      }
      p.vx *= 0.48
    }
    if (p.move) {
      const m = p.move
      // MoonBit can turn a clean kick into a chasing heavy while the opponent is in the air.
      if (
        m.style === 'dash' &&
        m.kind === 'skill' &&
        m.hit &&
        p.buffer === B &&
        !p.y &&
        m.f >= m.hitFrame + 2 &&
        m.f <= m.hitFrame + 8
      ) {
        this.begin(p, 'heavy')
        Object.assign(p.move, { start: 6, total: 29, pursuit: true })
        return
      }
      const cancel = m.hit && m.f >= m.start + 3 && ['jab', 'hook'].includes(m.kind)
      if (!cancel || (!(p.buffer & (A | B | C | D)) && !(mask & A))) return
      if ((p.buffer === D && p.meter < 100) || (p.buffer === C && p.cool)) return
      p.move = null
    }
    p.guard = !!(mask & G) && p.y <= 0
    if (!p.guard) p.grit = Math.min(100, p.grit + 0.43)
    if (p.guard) {
      if (edge & G && !p.parryCool) {
        p.parry = 6
        p.parryCool = 30
      }
      p.buffer = 0
      return
    }
    if (p.buffer === J && !p.y) {
      p.vy = 8.6
      p.airAct = false
      p.buffer = 0
      this.tell('jump', p, { y: 0 })
    }
    if (!p.airAct) {
      let action = p.buffer || (mask & A && p.chain ? A : 0)
      if (action === C && p.cool > 0) {
        if (edge & C) this.tell('locked', p, { seconds: Math.ceil(p.cool / 60) })
        if (p.cool > 9) p.buffer = 0
        action = 0
      }
      if (action === D && p.meter < 100) {
        this.tell('low', p)
        p.buffer = 0
        action = 0
      }
      if (action & (A | B | C | D)) {
        const airborne = p.y > 0 || p.vy > 0
        const kind =
          action === D
            ? 'super'
            : action === C
              ? 'skill'
              : airborne
                ? action === B
                  ? 'dive'
                  : 'air'
                : action === B
                  ? 'heavy'
                  : ['jab', 'hook', 'finish'][p.chain]
        this.begin(p, kind)
        if (airborne) p.airAct = true
        return
      }
    }
    if (want) {
      if (edge & (L | R) && p.y === 0 && p.vy <= 0) {
        if (p.lastDir === want && this.frame - p.lastTap <= 13 && !p.dashCool) {
          p.dash = 10
          p.dashCool = 31
          p.vx = want * 6.5
          p.inv = 4
          this.tell('dash', p)
          p.lastTap = -100
          return
        }
        p.lastTap = this.frame
        p.lastDir = want
      }
      p.walk = want
      const speed = (p.y > 0 ? 2.67 : 2.55) * p.ref.speed * (want !== p.dir ? 0.84 : 1)
      p.vx = want * speed
    }
  }
  begin(p, kind) {
    const spec = normals[kind] || ability(p.ref.style, kind === 'super')
    p.move = { kind, ...spec, f: 0, hit: false, struck: false, count: 0 }
    p.buffer = 0
    p.guard = false
    p.parry = 0
    if (!p.y) p.vx *= 0.2
    if (p.riposte && !p.y && kind === 'jab') p.vx = p.dir * 3.25
    if (kind === 'skill') {
      p.coolMax = p.cool = this.practice ? 30 : spec.cool
      if (spec.style === 'ram') p.armor = 1
    }
    if (kind === 'super') {
      p.meter = 0
      p.inv = spec.start + 4
      this.chargeTime = 27
      this.charge = p.side
      this.stats[p.side].supers++
      this.tell('super', p)
    }
  }
  moveStep(p, b) {
    const m = p.move
    if (!m) return
    m.f++
    if (m.f > m.total) {
      p.move = null
      p.armor = 0
      return
    }
    if (!m.style) {
      if (m.f === m.start) {
        this.tell('swing', p, { kind: m.kind })
        if (!p.y) p.vx = p.dir * (m.kind === 'heavy' ? 3.8 : 2)
        if (m.kind === 'dive') p.vy = Math.min(-4, p.vy)
      }
      if (m.pursuit && m.f <= m.start) p.vx = p.dir * clamp((b.x - p.x) * p.dir - 63, 0, 8.6)
      return
    }
    if (m.f === m.start) {
      this.tell('cast', p, { style: m.style, ex: m.ultimate })
      if (!meleeStyles.has(m.style)) cast(this, p, b, m)
      if (m.style === 'upper') p.vy = 6.8
      if (m.style === 'zig') p.vy = 6.93
      if (m.style === 'blink') {
        const behind = b.x + p.dir * 59
        this.tell('dash', p)
        p.x = behind > 32 && behind < this.width - 32 ? behind : b.x - p.dir * 57
        p.dir = face(p, b)
      }
    }
    if (m.f >= m.start && m.f < m.start + m.active && m.drive) {
      if (m.style === 'steam' && m.f > m.start && (m.f - m.start) % 6 === 0) m.struck = false
      p.vx = m.struck ? 0.45 * p.dir : m.drive * p.dir * (m.ultimate ? 1.33 : 1)
      if (m.style === 'zig' && m.f - m.start === 8) p.vy = -6.25
    }
  }
  motion(p) {
    const projected = p.x + p.vx
    p.x = clamp(projected, 32, this.width - 32)
    if (p.x !== projected && p.y > 3 && (p.hp <= 0 || p.stun) && Math.abs(p.vx) > 2.6 && !p.wall) {
      p.wall = true
      this.tell('wall', p, {
        x: p.x === 32 ? 4 : this.width - 4,
        dir: p.x === 32 ? 1 : -1,
        speed: Math.abs(p.vx),
      })
    }
    p.vx *= p.y > 0 ? 0.938 : p.stun ? 0.84 : 0.72
    if (Math.abs(p.vx) < 0.1) p.vx = 0
    if (p.y > 0 || p.vy) {
      p.y += p.vy
      p.vy -= 0.415
      if (p.y <= 0) {
        const speed = Math.abs(p.vy)
        p.y = 0
        p.vy = 0
        p.wall = false
        p.airAct = false
        if (p.stun > 2 && p.hp > 0) {
          p.down = 9
          p.inv = 14
          p.stun = 0
        }
        this.tell('land', p, { y: 0, speed, slam: !!p.down || !p.hp || !!p.launched })
        p.launched = false
      }
    }
  }
  separate(a, b) {
    const gap = 49
    const dx = b.x - a.x
    if (Math.abs(dx) >= gap || Math.abs(a.y - b.y) > 60) return
    const d = dx < 0 ? -1 : 1,
      center = clamp((a.x + b.x) / 2, 32 + gap / 2, this.width - 32 - gap / 2)
    a.x = center - (d * gap) / 2
    b.x = center + (d * gap) / 2
  }
  melee(a, b) {
    const m = a.move
    if (!m || !m.reach || m.struck || m.f < m.start || m.f >= m.start + m.active || b.inv) return
    const dx = (b.x - a.x) * a.dir
    const vert = b.y - a.y
    const maxUp = m.style === 'steam' ? 102 : m.style === 'upper' || m.kind === 'heavy' ? 80 : 52
    if (dx < -12 || dx > m.reach || vert > maxUp || vert < -53) return
    const light = m.kind === 'jab' || m.kind === 'hook'
    m.struck = true
    m.count++
    this.contact(a, b, {
      damage: m.power * (m.ultimate ? (m.style === 'steam' ? 1.72 : 1.94) : 1),
      lift: m.lift + (m.ultimate ? 1.3 : 0),
      knock: light ? 1.7 : m.style === 'steam' ? 1.3 : m.ultimate ? 8 : 5.4,
      stun: light ? 16 : m.style === 'steam' ? 10 : 21,
      skill: !!m.style,
      ex: m.ultimate,
      dir: a.dir,
      light,
      move: m,
    })
  }
  contact(a, b, hit) {
    this.contacts.push([a, b, hit])
  }
  resolve(a, b, hit) {
    if (b.inv || b.hp <= 0) return
    const d = hit.dir
    const pos = { x: b.x - d * 20, y: b.y + 34, dir: d, projectile: !!hit.projectile }
    if (b.guard && b.parry > 0) {
      b.parry = 0
      b.meter = Math.min(100, b.meter + 22)
      b.grit = Math.min(100, b.grit + 25)
      b.riposte = 25
      if (!hit.projectile) {
        a.stun = 20
        a.vx = -d * 1.55
        a.move = null
        a.armor = 0
      }
      this.freeze = Math.max(this.freeze, 6)
      b.inv = 6
      this.stats[b.side].parries++
      this.tell('parry', b, pos)
      return
    }
    if (b.guard) {
      b.grit -= hit.ex ? 53 : hit.light ? 13 : hit.skill ? 24 : 31
      if (b.grit > 0) {
        b.vx = d * hit.knock * 0.63
        b.blockstun = hit.light ? 7 : 11
        const chip = hit.skill ? Math.floor(hit.damage * 0.14) : 0
        b.hp = Math.max(1, b.hp - chip)
        b.meter = Math.min(100, b.meter + 6)
        a.meter = Math.min(100, a.meter + 3)
        b.hitAgo = 0
        this.stats[b.side].blocks++
        this.freeze = Math.max(this.freeze, 3)
        this.tell('block', b, pos)
        return
      }
      b.guard = false
      b.grit = 68
      hit.stun = 34
      this.tell('break', b, pos)
    }
    const armor = b.armor > 0 && !hit.ex
    if (armor) b.armor--
    else {
      b.armor = 0
      b.move = null
      b.dash = 0
      b.chain = 0
      b.stun = hit.stun
      b.walk = 0
      b.vx = d * hit.knock
      if (!b.y && hit.lift < 1) b.vy = 0
      else {
        b.vy = Math.max(hit.lift, b.y > 0 ? 1.2 : 0)
        b.launched = true
      }
    }
    const factor = Math.max(0.53, 1 - a.combo * 0.081)
    const damage = Math.min(
      b.hp,
      Math.max(
        1,
        Math.round(hit.damage * a.ref.power * factor * (a.riposte ? 1.25 : 1) * (armor ? 0.47 : 1)),
      ),
    )
    a.riposte = 0
    b.hp -= damage
    b.flash = 6
    b.hitAgo = 0
    b.combo = 0
    b.comboTime = 0
    b.comboDamage = 0
    if (hit.move) {
      hit.move.hit = true
      hit.move.hitFrame = hit.move.f
      a.chain = hit.move.kind === 'jab' ? 1 : hit.move.kind === 'hook' ? 2 : 0
      a.chainTime = 28
    }
    if (a.ref.style === 'drain' && hit.skill) a.hp = Math.min(a.max, a.hp + Math.round(damage * 0.42))
    a.meter = Math.min(100, a.meter + (hit.ex ? 0 : damage * 1.22 + 3))
    b.meter = Math.min(100, b.meter + damage * 0.73 + 1)
    a.combo++
    a.comboTime = 40
    a.comboDamage += damage
    const stats = this.stats[a.side]
    stats.damage += damage
    stats.hits++
    stats.combo = Math.max(stats.combo, a.combo)
    this.freeze = Math.max(this.freeze, hit.ex ? 10 : hit.light ? 4 : hit.damage < 9 ? 3 : 7)
    this.tell('hit', a, {
      ...pos,
      kind: hit.move?.kind,
      style: hit.move?.style,
      lift: hit.lift,
      final: !this.practice && b.hp <= 0,
      damage,
      light: hit.light,
      skill: hit.skill,
      ex: hit.ex,
      armor,
      combo: a.combo,
    })
  }
}

export function animation(p, match) {
  if (match.phase === 'ko' || match.phase === 'done') {
    if (match.reason === 'ko' && match.end < 7 && p.hp > 0) return p.finishPose || 'idle'
    if (match.winner === p.side) return match.reason === 'ko' && match.end < 13 ? 'recover' : 'win'
    if (p.hp <= 0) return p.y > 0 || match.end < 3 ? 'hurt' : 'ko'
    return 'guard'
  }
  if (p.down) return 'ko'
  if (p.stun) return 'hurt'
  if (p.guard) return 'guard'
  if (p.dash) return 'dash'
  const m = p.move
  if (m) {
    if (m.f < m.start) {
      if (m.ultimate) return 'charge'
      if (m.start >= 8 && m.f < 4) return 'wind'
      return m.kind === 'heavy' || m.kind === 'finish' || m.style ? 'coil' : 'wind'
    }
    if (m.f < m.start + m.active + 3) {
      if (m.style) return m.drive ? 'rush' : 'cast'
      return { jab: 'punch', hook: 'hook', heavy: 'smash', finish: 'smash', dive: 'kick', air: 'kick' }[
        m.kind
      ]
    }
    if (!p.y) {
      if (m.f < m.start + m.active + 7) return 'follow'
      if (m.f <= m.total - 2) return 'recover'
    }
  }
  if (p.y > 0) return p.vy > 0 ? 'jump' : 'fall'
  if (p.walk) return 'walk'
  return (match.frame + p.side * 53) % 239 > 232 ? 'blink' : 'idle'
}
