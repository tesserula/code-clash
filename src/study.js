import { language, t as tr } from './i18n.js'
import { Match, animation, keys } from './combat.js'
import { battleMix } from './cues.js'
import { drawFighter } from './fighters.js'
import { Effects, polygon, disk } from './effects.js'
import { box, surface, letters, seeded, spark, hanSprite } from './pixels.js'
import { shadow } from './landscape.js'

const ink = '#041820',
  cream = '#fffeed'
const reach = { dash: 149, ram: 138, zig: 145, blink: 145, upper: 93, slash: 103, steam: 88, steps: 103 }
const round = Math.round

function pedestal(c, x, y, w, tint) {
  disk(c, x, y + 5, w, '#011010', 0.112)
  disk(c, x, y + 2, w, tint, 0.105)
  disk(c, x, y + 1, w, '#03232a', 0.105)
  disk(c, x, y, w - 2, tint, 0.098)
  disk(c, x, y, w - 6, '#082633', 0.094)
  disk(c, x, y, w - 9, tint + '3a', 0.08)
  for (let n = 0; n < 9; n++) {
    const a = (n * Math.PI) / 8
    box(c, x + Math.cos(a) * w - 1, y + 3 + Math.sin(a) * w * 0.1, 2, 2, ink)
  }
}
function theatre(f, number) {
  const layer = surface(216, 122),
    c = layer.getContext('2d')
  const t = f.color,
    rng = seeded(number * 445)
  box(c, 0, 0, 216, 122, '#031a21')
  const grad = c.createRadialGradient(107, 66, 2, 107, 66, 119)
  grad.addColorStop(0, t + 'd4')
  grad.addColorStop(0.54, t + '41')
  grad.addColorStop(1, t + '08')
  box(c, 0, 0, 216, 122, grad)
  // Diamond cut halo with a half-tone edge rather than anti-aliased circles.
  for (let y = 0; y < 103; y += 3)
    for (let x = y % 2; x < 216; x += 3) {
      const dist = Math.hypot(x - 108, y - 60)
      if (dist > 49 && rng() > 0.25) box(c, x, y, rng() < 0.42 ? 2 : 1, 1, t + '1f')
    }
  for (let j = 0; j < 26; j++) {
    const x = rng() * 230,
      y = 8 + rng() * 88
    box(c, x, y, 5 + rng() * 38, 1, t + '21')
  }
  for (let j = 0; j < 34; j++) {
    const angle = (j * Math.PI) / 17
    const z = (a, r) => [108 + Math.cos(a) * r, 60 + Math.sin(a) * r]
    polygon(c, [...z(angle, 22), ...z(angle - 0.03, 49), ...z(angle + 0.04, 49)], t + '32')
  }
  for (let r of [46, 49])
    for (let j = 0; j < 365; j++) {
      const a = j * 0.01745
      if (j % 30 > 25 || (j > 62 && j < 117)) continue
      box(c, 108 + r * Math.cos(a), 60 + r * Math.sin(a), 1, 1, r === 46 ? t + '66' : t + '36')
    }
  box(c, 0, 99, 216, 23, '#041825b8')
  for (let i = 0; i < 14; i++)
    polygon(c, [i * 19 - 21, 99, i * 19 - 20, 99, i * 28 - 78, 122, i * 28 - 79, 122], t + '30')
  for (const y of [99, 103, 110, 119]) box(c, 0, y, 216, 1, t + '34')
  for (let d of [-1, 1]) {
    box(c, d > 0 ? 201 : 6, 6, 9, 1, t)
    box(c, d > 0 ? 209 : 6, 6, 1, 9, t)
    box(c, d > 0 ? 201 : 6, 115, 9, 1, t)
    box(c, d > 0 ? 209 : 6, 107, 1, 9, t)
  }
  letters(c, '#' + String(number).padStart(2, '0'), 12, 11, 1, t)
  return layer
}
function target(c, b, color, t) {
  c.save()
  c.translate(round(b.x), round(-b.y - 33))
  const bright = b.flash ? cream : color
  const wobble = b.stun ? Math.sin(t) * 0.1 : Math.sin(t * 0.1) * 0.04
  c.globalAlpha = b.stun || b.down ? 1 : 0.74
  disk(c, 0, 0, 24, ink)
  disk(c, 0, 0, 22, bright)
  disk(c, 0, 0, 20, ink)
  disk(c, 0, 0, 15, bright)
  disk(c, 0, 0, 10, ink)
  disk(c, 0, 0, 6, cream)
  for (let i = 0; i < 4; i++) {
    c.rotate(Math.PI * 0.5)
    box(c, round(wobble * 22) - 2, -29, 4, 10, bright)
  }
  c.restore()
}

// A private match against a practice target runs the exact same skill timing,
// hit boxes, projectiles, and impact frames used on the full stage.
export class Study {
  constructor(canvas, ref, idx, sound) {
    this.canvas = canvas
    this.ctx = canvas.getContext('2d', { alpha: false })
    this.ctx.imageSmoothingEnabled = false
    this.bg = theatre(ref, idx + 1)
    this.ref = ref
    this.sound = sound
    this.clock = 0
    this.reduce = matchMedia('(prefers-reduced-motion: reduce)').matches
    this.render()
  }
  play(ex = false) {
    const m = (this.match = new Match({
      first: this.ref.id,
      second: 'bash',
      mode: 'versus',
      skipIntro: true,
    }))
    m.drain()
    m.trainingTarget = true
    const [a, b] = m.players
    a.x = 122
    b.x = 122 + (reach[this.ref.style] || 153)
    a.meter = 100
    this.age = 0
    this.ex = ex
    this.fx = new Effects()
    this.arena ??= surface(576, 288)
    this.sound.play(ex ? 'confirm' : 'select', 1.06, 0.72)
    this.canvas.parentElement.dataset.move = ex ? 'ex' : 'skill'
  }
  update(dt) {
    const last = Math.floor(this.clock)
    this.clock += dt * 60
    const frames = Math.floor(this.clock) - last
    if (!frames) return
    if (this.match) {
      const m = this.match
      for (let i = 0; i < frames; i++) {
        m.tick(this.age === 9 ? (this.ex ? keys.super : keys.skill) : 0)
        this.fx.update(m)
        for (const e of m.drain()) {
          if (e.type !== 'super') this.fx.add(e, m)
          battleMix(e, this.sound, 0.72)
        }
        this.age++
      }
      if (this.age > (this.ex ? 150 : 118)) {
        this.match = null
        this.fx = null
        delete this.canvas.parentElement.dataset.move
      }
    } else if (this.reduce || Math.floor(this.clock / 3) === Math.floor(last / 3)) return
    this.render()
  }
  render() {
    const c = this.ctx,
      t = this.reduce ? 0 : this.clock,
      col = this.ref.color
    c.drawImage(this.bg, 0, 0)
    for (let i = 0; i < 10; i++) {
      const x = 22 + ((i * 37) % 172),
        y = (((132 + i * 47 - t * 0.37) % 107) + 107) % 107
      if (y < 0 || (x > 69 && x < 156)) continue
      const k = (1 + Math.sin(i + t * 0.07)) * 0.5
      c.globalAlpha = 0.2 + 0.8 * k
      spark(c, x, y, k > 0.85 ? 2 : 1, i % 2 ? cream : col)
    }
    c.globalAlpha = 1
    if (!this.match) {
      pedestal(c, 108, 106, 65, col)
      shadow(c, 108, 106, 43)
      const a = this.ref.id
      const dx =
        { moonbit: 9, swift: 3, python: 6, cpp: 4, lua: 5, zig: 5, go: 5, ts: 5, kotlin: 5, bash: 4 }[a] ||
        0
      drawFighter(c, a, t % 257 > 249 ? 'blink' : 'idle', Math.floor(t / 8), 108 + dx, 106)
      return
    }
    const m = this.match,
      [a, b] = m.players
    const scale = Math.min(0.77, 191 / (Math.abs(b.x - a.x) + 127))
    const eye = round(108 - (a.x + b.x) * 0.5 * scale)
    const n = this.reduce ? 0 : this.fx.shake
    pedestal(c, 108, 106, 99, col)
    // Draw the entire practice bout at the game's native resolution, then
    // sample it once. This keeps the target, sparks and character on one grid.
    const world = this.arena.getContext('2d')
    world.clearRect(0, 0, this.arena.width, this.arena.height)
    world.save()
    world.translate(48, 216)
    shadow(world, a.x, 0, 37, a.y)
    shadow(world, b.x, 0, 20, b.y)
    this.fx.behind(world, m)
    target(world, b, col, t)
    this.fx.contact(world, a)
    drawFighter(world, a.ref.id, animation(a, m), Math.floor(this.fx.poseTime / 6), a.x, -a.y, 1, a.dir)
    this.fx.front(world, m)
    world.restore()
    c.save()
    c.translate(eye + round(n * Math.cos(t * 3) * 0.4), 106)
    c.scale(scale, scale)
    c.drawImage(this.arena, -48, -216)
    c.restore()
    if (!this.ex && language === 'zh') {
      this.tag ??= hanSprite(tr('skillTag'), 1, cream)
      c.drawImage(this.tag, 174, 7)
    } else letters(c, this.ex ? 'EX' : tr('skillTag'), 201, 11, 1, this.ex ? '#ffe946' : cream, 'right')
  }
}
