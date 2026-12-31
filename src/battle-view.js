import { t as tr, language } from './i18n.js'
import { letters, box, surface, textWidth, floodOutline, hanSprite } from './pixels.js'
import { Landscape, shadow } from './landscape.js'
import { animation } from './combat.js'
import { drawFighter, portrait } from './fighters.js'
import { Effects, white, yellow, ink, hot, acid, aqua, polygon } from './effects.js'
import { playerColors } from './roster.js'
import { vibrate, weight } from './impulse.js'
import { battleMix } from './cues.js'
import { $, keys } from './menu.js'

const round = Math.round,
  abs = Math.abs,
  max = Math.max,
  min = Math.min
const texts = new Map()
// A player may enter a fight before the web font finishes loading.
if (typeof document !== 'undefined') document.fonts?.addEventListener('loadingdone', () => texts.clear())
function heading(c, text, x, y, size, color, outline = 1, lean = 0.12) {
  const key = [text, size, color, outline, lean].join()
  if (!texts.has(key)) {
    const shade = color === yellow ? '#ff961c' : color === acid ? '#80e122' : '#d0ffd4'
    let art
    if (/\p{Script=Han}/u.test(text)) {
      art = hanSprite(text, max(1, round(size * 0.65)), color, size > 1 ? shade : color, lean)
    } else {
      art = surface((textWidth(text) + 4) * size + 4, 11 * size + 4)
      letters(
        art.getContext('2d'),
        text,
        art.width / 2,
        1 + size,
        size,
        (j) => (j < 1 ? '#ffffe5' : j >= 5 ? shade : color),
        'center',
        lean,
      )
    }
    const under = floodOutline(art, outline, ink)
    const out = surface(art.width, art.height)
    const f = out.getContext('2d')
    f.drawImage(under, 0, size)
    f.drawImage(under, 0, 0)
    f.drawImage(art, 0, 0)
    texts.set(key, out)
    if (texts.size > 120) texts.delete(texts.keys().next().value)
  }
  const a = texts.get(key)
  c.drawImage(a, round(x - a.width / 2), round(y - a.height / 2))
}
function panel(c, x, y, w, h, col, k = 2) {
  box(c, x + k, y, w - k * 2, h, col)
  box(c, x, y + k, w, h - k * 2, col)
}
function meter(c, x, y, w, h, ratio, col1, col2, shine, loss = null, count = 0) {
  polygon(c, [x - 3, y - 2, x + w + 4, y - 2, x + w - 1, y + h + 2, x - 3, y + h + 2], ink)
  polygon(c, [x - 1, y - 1, x + w + 2, y - 1, x + w - 2, y + h + 1, x - 1, y + h + 1], '#316653')
  polygon(c, [x, y, x + w, y, x + w - 4, y + h, x, y + h], '#381f31')
  if (loss !== null && loss > ratio) box(c, x, y, Math.floor((w - 3) * loss), h, '#ff5142')
  for (let j = 0; j < h; j++) {
    const width = max(0, round((w - (j * 4) / h) * ratio))
    box(c, x, y + j, width, 1, j === 0 ? shine : j > h * 0.62 ? col2 : col1)
    if (width > 1 && ratio < 1) box(c, x + width - 1, y + j, 1, 1, white)
  }
  for (let j = 1; j < count; j++) {
    box(c, x + round((j * (w - 3)) / count), y, 1, h, '#00121836')
  }
}
function playerHud(c, p, w, t, match) {
  const right = !!p.side,
    tone = playerColors[p.side]
  const tag = right ? (match.mode === 'versus' ? '2P' : 'CPU') : '1P'
  const length = round(w / 2) - 82
  const barY = 22
  c.save()
  if (right) {
    c.translate(w, 0)
    c.scale(-1, 1)
  }
  panel(c, 7, 6, 41, 41, ink, 4)
  panel(c, 9, 8, 37, 37, tone, 3)
  panel(c, 11, 10, 33, 33, '#0c3831')
  box(c, 12, 25, 31, 16, right ? '#72314e' : '#4e702a')
  const img = portrait(p.ref.id, right ? -1 : 1, right && p.ref.id === match.players[0].ref.id)
  c.save()
  if (right) {
    c.translate(55, 0)
    c.scale(-1, 1)
  }
  c.drawImage(img, 9, 0, 62, 60, 11, 11, 33, 32)
  c.restore()
  const gradient = right ? ['#ff4b8c', '#ce225e', '#ffb0d5'] : ['#bcfa32', '#63ce27', '#f4ffa5']
  meter(c, 49, barY, length + 4, 12, p.hp / p.max, ...gradient, p.damageBar / p.max, 10)
  if (p.hp < p.max * 0.21 && t % 40 < 20)
    box(c, 51, barY + 1, max(0, (length * p.hp) / p.max - 3), 9, '#fff9c759')
  panel(c, 48, 8, tag === 'CPU' ? 21 : 16, 11, tone, 1)
  const winX = length + 44
  for (let i = 0; i < match.goal; i++) {
    const x = winX - i * 10
    polygon(c, [x, 7, x + 5, 13, x, 19, x - 5, 13], ink)
    polygon(c, [x, 9, x + 3, 13, x, 17, x - 3, 13], match.wins[p.side] > i ? yellow : '#36644c')
    if (match.wins[p.side] > i) box(c, x - 1, 11, 2, 2, white)
  }
  const energy = p.meter / 100
  const glow = energy >= 1 && t % 32 < 16
  meter(
    c,
    62,
    40,
    length * 0.64,
    5,
    energy,
    glow ? white : '#ffd22b',
    glow ? yellow : '#e38c1c',
    white,
    null,
    4,
  )
  const start = 67 + round(length * 0.64)
  meter(
    c,
    start,
    40,
    round(length * 0.36) - 19,
    5,
    1 - p.cool / p.coolMax,
    p.cool ? '#50a49f' : aqua,
    '#19958e',
    white,
  )
  if (p.guard) {
    const ratio = p.grit / 100
    box(c, 48, 36, length, 2, ink)
    box(c, 48, 36, ratio * length, 2, ratio > 0.29 ? aqua : hot)
  }
  c.restore()
  const at = (x) => (right ? w - x : x)
  const align = right ? 'right' : 'left'
  letters(c, tag, at(50), 10, 1, ink, align)
  const who = p.ref.name
  const nameStart = tag === 'CPU' ? 73 : 68
  letters(c, who, at(nameStart), 12, 1, ink, align)
  letters(c, who, at(nameStart), 10, 1, white, align)
  letters(c, 'EX', at(47), 39, 1, glow ? white : '#ffd538', align)
  if (p.combo > 1 && p.comboTime > 0) {
    const xx = at(51)
    const z = p.comboTime > 34 ? 3 : 2
    heading(c, tr('hits', { n: p.combo }), xx, 69, z, yellow, 1, 0.12)
    const score = tr('points', { n: p.comboDamage })
    if (language === 'zh') heading(c, score, xx, 87, 1, white, 1, 0)
    else letters(c, score, xx, 79, 1, white, 'center')
  }
}
export function paintHUD(c, m, t, V) {
  const scale = V.H > V.W * 1.12 ? 1.32 : 1
  c.save()
  c.scale(scale, scale)
  c.translate(0, scale > 1 ? 6 : 0)
  const w = round(V.W / scale),
    mid = Math.floor(w / 2)
  playerHud(c, m.players[0], w, t, m)
  playerHud(c, m.players[1], w, t, m)
  polygon(c, [mid - 34, 4, mid + 34, 4, mid + 28, 35, mid, 42, mid - 28, 35], '#001b19')
  box(c, mid - 26, 4, 52, 1, '#558756')
  const clock = String(Math.ceil(m.left / 60)).padStart(2, '0')
  if (!m.practice)
    heading(c, clock, mid, 25, 3, m.left <= 600 && m.frame % 40 < 25 ? '#ff5440' : white, 1, 0)
  else {
    c.fillStyle = acid
    for (let i = 0; i < 120; i++) {
      let a = (i * Math.PI) / 60
      box(c, mid - 2 + Math.cos(a) * 16, 20 + Math.cos(a) * Math.sin(a) * 17, 4, 4, acid)
    }
  }
  const txt = m.practice
    ? tr('trainingHud')
    : m.mode === 'arcade'
      ? tr('stageHud', { n: m.stageNumber || 1 })
      : tr('round', { n: m.round })
  if (language === 'zh') heading(c, txt, mid, 46, 1, yellow, 1, 0)
  else {
    letters(c, txt, mid, 42, 1, ink, 'center')
    letters(c, txt, mid, 41, 1, yellow, 'center')
  }
  c.restore()
}

function notices(c, m, v, time) {
  const { W: w, ground: g } = v
  const mid = w / 2,
    y = round(g * (m.phase === 'ko' ? 0.438 : 0.53))
  if (m.phase === 'intro') {
    const opening = m.countdown > 33 && !m.practice
    const x = round(mid + (opening ? -1 : 1) * max(0, opening ? m.countdown - 87 : m.countdown - 27) * 7)
    if (opening) {
      heading(c, tr('round', { n: m.round }), x, y, 5, white, 3)
      if (m.mode === 'arcade') heading(c, tr('stageNumber', { n: m.stageNumber }), mid, y + 34, 2, acid)
    } else heading(c, tr(m.practice ? 'ready' : 'go'), x, y, 7, acid, 3)
  } else if (m.phase === 'ko' && m.end > 5) {
    const word = m.winner === -1 ? tr('draw') : m.reason === 'ko' ? 'K.O.' : tr('timeout')
    heading(c, word, mid, y, min(7, 4 + Math.floor(m.end * 0.5)), yellow, 4, 0.18)
    if (m.end >= 43 && m.winner >= 0) {
      const perfect = m.players[m.winner].hp === m.players[m.winner].max
      heading(
        c,
        perfect ? tr('perfect') : tr('winner', { name: m.players[m.winner].ref.name }),
        mid,
        y + 39,
        2,
        white,
      )
    }
  }
}

export class BattleView {
  constructor(game) {
    this.game = game
    this.land = new Landscape()
    this.fx = new Effects()
    this.zoom = 1
    this.pan = 0
    this.raise = 0
    this.offset = 0
    this.alerts = []
    this.running = null
    this.calls = [0, 0]
    this.banner = $('banner')
    this.world = surface(800, 332)
    this.reduced = matchMedia('(prefers-reduced-motion: reduce)')
  }
  size(match) {
    const { v, canvas, ctx } = this.game
    const W = max(480, round(v.ratio * 286)),
      H = round(W / v.ratio)
    const touch = this.game.input.touching
    const ground = round(
      H *
        (v.ratio < 0.83
          ? touch && match.mode === 'versus'
            ? 0.56
            : 0.603
          : v.ratio < 1.08
            ? 0.641
            : touch
              ? 0.684
              : 0.768),
    )
    this.layout = { W, H, ground }
    canvas.width = W
    canvas.height = H
    ctx.imageSmoothingEnabled = false
    this.hints(match)
  }
  localize(match) {
    this.hints(match)
    for (const [side, n] of [...this.banner.children].entries()) {
      if (n.dataset.kind) n.textContent = match.players[side].ref[n.dataset.kind]
    }
  }
  hints(match) {
    const hints = $('battle-hints')
    const bindings = [
      [['A', 'D'], ['W'], ['S'], ['J'], ['K'], ['L'], ['I']],
      [['←', '→'], ['↑'], ['↓'], ['1'], ['2'], ['3'], ['4']],
    ]
    hints.innerHTML = match.players
      .slice(0, match.mode === 'versus' ? 2 : 1)
      .map((p, i) => {
        const labels = [tr('move'), tr('jump'), tr('guard'), tr('light'), tr('heavy'), p.ref.move, tr('ex')]
        return (
          '<div class="keyline">' +
          labels
            .map((text, j) => '<span>' + keys(bindings[i][j]) + '<em>' + text + '</em></span>')
            .join('') +
          '</div>'
        )
      })
      .join('')
    if (match.practice) {
      const b = document.createElement('button')
      b.id = 'dummy'
      b.innerHTML = tr('dummy') + ' · ' + tr(['still', 'guard', 'spar'][match.dummy]) + '  [T]'
      b.onclick = () => this.game.dummy()
      hints.append(b)
    }
    if (!this.banner.children.length) this.banner.innerHTML = '<div></div><div></div>'
  }
  event(e, m) {
    const fx = this.fx,
      snd = this.game.sound
    fx.add(e, m)
    if (
      !this.reduced.matches &&
      (e.type === 'hit' || e.type === 'parry' || e.type === 'block' || e.type === 'wall' || e.slam)
    ) {
      const pads = this.game.input.pads
      if (pads)
        for (let i = 0; i < (m.mode === 'versus' ? 2 : 1); i++)
          vibrate(pads[i], weight(e), e.type === 'hit' ? e.side !== i : e.side === i)
    }
    battleMix(e, snd)
    const p = m.players[e.side]
    if (e.type === 'ready') {
      this.alerts.length = 0
      this.fx = new Effects()
      this.zoom = 1
      this.pan = 0
      this.raise = 0
      this.offset = 0
      this.banner.replaceChildren(document.createElement('div'), document.createElement('div'))
      this.calls = [0, 0]
    }
    if (e.type === 'cast' || e.type === 'super') {
      const n = this.banner.children[e.side]
      n.dataset.kind = e.ex || e.type === 'super' ? 'superName' : 'move'
      n.textContent = p.ref[n.dataset.kind]
      n.style.setProperty('--tint', e.ex || e.type === 'super' ? yellow : playerColors[e.side])
      n.className = 'call'
      this.calls[e.side] = e.type === 'super' ? 76 : 52
    }
    if (e.type === 'low' || e.type === 'locked' || e.type === 'parry' || e.type === 'break' || e.armor) {
      const type = e.armor ? 'armor' : e.type
      if (!this.alerts.some((f) => f.side === e.side && f.type === type && f.seconds === e.seconds))
        this.alerts.push({ side: e.side, type, seconds: e.seconds, life: 40 })
    }
  }
  advance(m) {
    this.fx.update(m)
    this.alerts = this.alerts.filter((f) => --f.life > 0)
    for (let i = 0; i < 2; i++)
      if (this.calls[i] > 0 && --this.calls[i] === 0) this.banner.children[i].className = ''
    for (const e of m.drain()) this.event(e, m)
    const [a, b] = m.players,
      { W, ground: g } = this.layout
    const dist = abs(a.x - b.x),
      lim = g - 53
    const close = g > 360 ? 1.74 : 1.16
    const ideal = min(
      (W - 8) / (dist + 150),
      max(0.89, lim / (max(a.y, b.y) + 96)),
      min(close, 1.1 + (W - 480) / 700 + (g - 220) / 480),
    )
    this.zoom += (ideal - this.zoom) * (ideal > this.zoom ? 0.041 : 0.15)
    const z = this.zoom
    const slack = max(0, (480 * z - W) / 2)
    const target = max(-slack, min(slack, (240 - (a.x + b.x) * 0.5) * z))
    this.offset += (target - this.offset) * 0.165
    this.pan += (max(-114, min(114, (240 - (a.x + b.x) * 0.5) * 0.84)) - this.pan) * 0.092
    this.raise += ((a.y + b.y) * 0.046 - this.raise) * 0.123
  }
  draw(c, m, time) {
    const v = this.layout,
      g = v.ground,
      w = v.W,
      h = v.H
    const response = this.fx.camera(this.reduced.matches),
      t = this.fx.tick

    const lo = min(m.players[0].x, m.players[1].x),
      hi = max(m.players[0].x, m.players[1].x)
    const zoom = min(this.zoom * (1 + response.zoom), (w - 6) / (hi - lo + 148))
    const focus = this.fx.pulse?.x ?? 240
    const target = w / 2 - 240 * zoom + this.offset + (240 - focus) * (zoom - this.zoom)
    const shift = max((74 - lo) * zoom, min(w - (hi + 74) * zoom, target))
    const { dx: sx, dy: sy } = response
    const x0 = round(shift + sx)
    const camera = {
      pan: this.pan,
      offset: shift + 240 * zoom - w / 2,
      raise: this.raise,
      zoom: this.zoom,
      push: response.zoom,
      sx,
      sy,
      still: this.reduced.matches,
    }
    this.land.draw(c, time, g, m.stage || 0, false, camera)
    this.fx.focus(c, focus * zoom + x0, g - (this.fx.pulse?.y || 0) * zoom, w, h, response.burst)
    if (!this.reduced.matches && this.fx.light > 0.015)
      box(c, 0, 0, w, h, 'rgba(255,239,124,' + this.fx.light + ')')
    c.save()
    const screen = c
    c = this.world.getContext('2d')
    c.imageSmoothingEnabled = false
    c.clearRect(0, 0, this.world.width, this.world.height)
    c.save()
    c.translate(160, 254)
    for (const p of m.players) shadow(c, p.x, 0, p.ref.id === 'rust' ? 43 : 33, p.y)
    this.fx.behind(c, m)
    const [a, b] = m.players
    const lastStrike = m.phase === 'ko' && m.end < 7 && m.winner >= 0
    const front = lastStrike ? m.winner : a.move || a.y ? 0 : 1
    for (const p of front === 0 ? [b, a] : [a, b]) {
      this.fx.contact(c, p)
      const anim = animation(p, m)
      const k = anim === 'walk' ? 3 : anim === 'idle' ? 10 : 6
      const frame = Math.floor(this.fx.poseTime / k + p.side * 2)
      c.save()
      if (p.inv && p.down && t % 5 < 2) c.globalAlpha = 0.48
      drawFighter(
        c,
        p.ref.id,
        anim,
        frame,
        p.x + (p.side === response.target && anim === 'hurt' ? response.offset : 0),
        -p.y,
        1,
        p.dir,
        p.side === response.target ? response.flash : 0,
        a.ref.id === b.ref.id && p.side === 1,
      )
      c.restore()
    }
    this.fx.front(c, m)
    for (const item of this.alerts) {
      const p = m.players[item.side]
      c.globalAlpha = min(1, item.life / 12)
      heading(
        c,
        tr(item.type, { n: item.seconds }),
        p.x,
        -p.y - 91 + item.life * 0.2,
        1,
        item.type === 'parry' ? aqua : yellow,
        1,
        0,
      )
    }
    c.restore()
    c = screen
    c.translate(x0, g + sy)
    c.scale(zoom, zoom)
    c.drawImage(this.world, -160, -254)
    c.restore()
    this.land.foreground(c, time, camera)
    paintHUD(c, m, t, v)
    if (m.charge !== null) {
      const hero = m.players[m.charge]
      box(c, 0, 0, w, h, '#000d1b79')
      const y = round(g * 0.52)
      const col = hero.ref.color
      polygon(c, [0, y - 20, w, y - 49, w, y + 22, 0, y + 52], '#021e21ec')
      polygon(c, [0, y - 22, w, y - 51, w, y - 48, 0, y - 19], col)
      polygon(c, [0, y + 48, w, y + 20, w, y + 23, 0, y + 51], acid)
      const x = round(w * 0.5 - 95 * hero.dir)
      drawFighter(c, hero.ref.id, 'win', 0, x, y + 46, 1.05, hero.dir)
      heading(c, hero.ref.code.toUpperCase(), w / 2 + 60 * hero.dir, y, 3, yellow, 2)
      heading(c, hero.ref.name, w / 2 + 60 * hero.dir, y + 22, 1, white, 1)
    }
    notices(c, m, v, time)
  }
}
