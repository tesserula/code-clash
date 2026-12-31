import { t, language } from './i18n.js'
import { surface, label, letters, textWidth } from './pixels.js'
import { makeLogo, makeVS } from './logo.js'
import { roster, playerColors } from './roster.js'
import { drawFighter, portrait } from './fighters.js'
import { shadow } from './landscape.js'
import { icon } from './icons.js'

export const $ = (id) => document.getElementById(id)
const mod = (value, total) => ((value % total) + total) % total
export const keys = (list) =>
  '<span class="keys">' + list.map((key) => '<kbd>' + key + '</kbd>').join('') + '</span>'
export function bitmap(str, color = '#fffbe5') {
  const cv = surface(textWidth(str), 7)
  letters(cv.getContext('2d'), str, 0, 0, 1, color)
  return cv
}
export function copyCanvas(src) {
  const dest = surface(src.width, src.height)
  dest.getContext('2d').drawImage(src, 0, 0)
  return dest
}
export function viewport() {
  const rect = $('game').getBoundingClientRect()
  const w = Math.round(rect.width),
    h = Math.round(rect.height),
    ratio = w / h
  const vertical = ratio < 1.12
  const compact = ratio < 0.76
  const narrow = ratio < 1.49
  const u = vertical ? Math.min(w / 260, h / 410) : Math.min(w / 440, h / 320)
  const W = Math.round(w / u),
    H = Math.round(h / u)
  const ground = Math.round(H * (vertical ? (compact ? 0.534 : 0.565) : 0.625))
  const spread = Math.round(Math.min((vertical ? 0.258 : 0.253) * W, 148))
  const sz = vertical ? Math.min(0.99, W / 365, (H * 0.244) / 95) : Math.min(1.065, W / 478)
  const nameY = vertical ? Math.round(H * (compact ? 0.311 : 0.302)) : Math.round(ground - 115 * sz)
  const el = $('game')
  el.classList.toggle('vertical', vertical)
  el.classList.toggle('compact', compact)
  el.classList.toggle('narrow', narrow)
  const vars = {
    u,
    'card-unit': Math.min(w / 222, (h * (compact ? 0.224 : 0.192)) / 85),
    spread: spread * u,
    ground: ground * u,
    'names-y': nameY * u,
  }
  for (const [key, val] of Object.entries(vars)) el.style.setProperty('--' + key, val + 'px')
  return { w, h, W, H, u, ratio, ground, sz, spread, vertical, compact, nameY }
}

export class Selection {
  constructor(app) {
    this.app = app
    this.picks = [0, 7]
    this.page = 0
    this.side = 0
    this.anim = [-1, -1]
    $('title').prepend(makeLogo())
    $('versus').append(makeVS())
    document.querySelectorAll('.page').forEach((b, i) => {
      b.innerHTML = icon(i ? 'right' : 'left')
      b.onclick = () => this.turn(i ? 1 : -1)
    })
    for (let i = 0; i < 3; i++) {
      const b = document.createElement('button')
      b.onclick = () => this.turn(i - this.page)
      $('pages').append(b)
    }
    for (let i = 0; i < 2; i++) {
      const part = document.createElement('div')
      part.className = 'challenger ' + (i ? 'right' : 'left')
      part.innerHTML =
        '<button class="change">' +
        icon('left') +
        '</button><button class="name"></button><button class="change">' +
        icon('right') +
        '</button><button class="artHit" tabindex="-1"></button>'
      part.querySelectorAll('.change').forEach((b, j) => {
        b.onclick = () => this.cycle(i, j ? 1 : -1)
      })
      part.querySelector('.name').onclick = () => this.focus(i, true)
      part.querySelector('.artHit').onclick = () => this.focus(i, true)
      $('names').append(part)
    }
    document.querySelectorAll('.selectHint').forEach((b, i) => {
      b.onclick = () => this.focus(i)
    })
    $('start').onclick = () => app.start()
    $('mode').onclick = () => app.showModes()
    $('help').onclick = () => app.help()
    $('language').onclick = () => app.toggleLanguage()
    $('guide').onclick = () => app.guide()
    $('full').onclick = () => app.fullscreen()
    $('sound').onclick = () => app.mixer()
    this.localize()
  }
  localize() {
    document.documentElement.lang = language === 'zh' ? 'zh-CN' : 'en'
    document.title = t('title')
    document.querySelector('meta[name="description"]').content = t('description')
    for (const el of document.querySelectorAll('[data-label]')) {
      const { label, hint, keyhint } = el.dataset
      el.setAttribute('aria-label', t(label))
      if (hint) el.title = t(hint)
      if (keyhint) el.title = t(label) + ' (' + keyhint + ')'
    }
    document.querySelector('#title b').textContent = t('subtitle')
    $('language').innerHTML =
      icon('globe') + (language === 'zh' ? '<span lang="en">EN</span>' : '<span lang="zh-CN">中文</span>')
    $('guide').innerHTML = icon('book') + '<span>' + t('guide') + '</span>'
    for (const [i, b] of [...$('pages').children].entries())
      b.setAttribute('aria-label', t('page', { n: i + 1 }))
    $('live').textContent = ''
    $('toast').textContent = ''
    this.refresh()
  }
  fullscreenLabel() {
    const full = !!document.fullscreenElement
    const label = t(full ? 'exitFullscreen' : 'fullscreen')
    $('full').innerHTML = icon(full ? 'exit' : 'full')
    $('full').setAttribute('aria-label', label)
    $('full').title = label + ' (F)'
  }
  turn(dir) {
    this.page = mod(this.page + dir, 3)
    this.app.sound.play('select', 1.08)
    this.cards()
  }
  focus(side, animate = false) {
    this.side = side
    this.page = Math.floor(this.picks[side] / 8)
    if (animate) this.anim[side] = this.app.time
    this.app.sound.play(animate ? 'swing' : 'select', 1.3)
    this.refresh()
    if (animate) this.app.toast(roster[this.picks[side]].name + ' · ' + roster[this.picks[side]].move)
  }
  pick(side, index, sync = true) {
    index = mod(index, roster.length)
    this.side = side
    this.picks[side] = index
    if (sync) this.page = Math.floor(index / 8)
    this.anim[side] = this.app.time
    this.app.sound.play('select', side ? 0.91 : 1.04)
    this.refresh()
    $('live').textContent = t('selected', { side: this.tags()[side], name: roster[index].name })
  }
  cycle(side, d) {
    this.pick(side, this.picks[side] + d)
  }
  random() {
    const a = Math.floor(Math.random() * roster.length),
      b = 1 + Math.floor(Math.random() * (roster.length - 1))
    this.picks = [a, (a + b) % roster.length]
    this.page = Math.floor(a / 8)
    this.side = 0
    this.anim = [this.app.time, this.app.time]
    this.app.sound.play('confirm', 1.22)
    this.refresh()
  }
  tags() {
    return ['1P', this.app.mode === 'versus' ? '2P' : 'CPU']
  }
  refresh() {
    const app = this.app,
      tags = this.tags()
    $('mode').innerHTML = icon('pad') + '<span>' + t(app.mode) + '</span>' + icon('down')
    $('start').innerHTML =
      icon('play') +
      '<span>' +
      t({ arcade: 'arcadeStart', training: 'trainStart' }[app.mode] || 'battleStart') +
      '</span>'
    $('help').innerHTML = icon('help')
    $('sound').innerHTML = icon(app.sound.enabled ? 'sound' : 'mute') + '<span>BGM</span>'
    $('sound').setAttribute('aria-pressed', app.sound.enabled)
    this.fullscreenLabel()
    $('game').dataset.side = this.side
    for (const [i, node] of [...$('names').children].entries()) {
      const who = roster[this.picks[i]]
      const b = node.querySelector('.name')
      const cap = document.createElement('span')
      cap.className = 'tag'
      cap.append(bitmap(tags[i], '#001f17'))
      const letters = label(who.name, '#fffde8', i ? '#8e2a50' : '#388052')
      b.replaceChildren(cap, letters)
      b.setAttribute('aria-label', tags[i] + ' ' + who.name)
      b.setAttribute('aria-pressed', this.side === i)
      b.title = who.name + ' · ' + who.title + '\n' + who.move + ' · ' + who.tip
      const hit = node.querySelector('.artHit')
      hit.setAttribute('aria-label', t('select') + ' ' + tags[i])
      node.querySelectorAll('.change').forEach((arrow, j) => {
        arrow.setAttribute('aria-label', t(j ? 'next' : 'previous', { side: tags[i] }))
      })
      const hint = document.querySelector('.selectHint[data-side="' + i + '"]')
      hint.setAttribute('aria-pressed', this.side === i)
      hint.innerHTML =
        keys(i ? ['←', '→'] : ['A', 'D']) +
        '<span class="words">' +
        t('select') +
        ' <strong>' +
        tags[i] +
        '</strong></span>'
    }
    this.cards()
  }
  cards() {
    const group = $('portraits')
    group.replaceChildren()
    const tags = this.tags()
    roster.slice(this.page * 8, this.page * 8 + 8).forEach((a, i) => {
      const idx = this.page * 8 + i
      const b = document.createElement('button')
      b.className = 'face'
      b.setAttribute('aria-label', a.name)
      b.title = a.name + ' · ' + a.move + '\n' + a.tip
      b.innerHTML = '<span class="bust"></span><span class="fLabel"></span>'
      b.querySelector('.bust').append(copyCanvas(portrait(a.id, i < 4 ? 1 : -1)))
      const active = this.picks.indexOf(idx)
      b.querySelector('.fLabel').append(bitmap(a.short, active === -1 ? '#c4e6d6' : playerColors[active]))
      for (let j = 0; j < 2; j++)
        if (this.picks[j] === idx) {
          b.dataset[j === 0 ? 'left' : 'right'] = ''
          const flag = document.createElement('span')
          flag.className = 'flag' + (j ? ' cpu' : '')
          flag.append(bitmap(tags[j], '#001712'))
          flag.onclick = (e) => {
            e.stopPropagation()
            this.focus(j, true)
          }
          b.append(flag)
        }
      b.onclick = () => {
        this.pick(this.side, idx)
      }
      b.oncontextmenu = (e) => {
        e.preventDefault()
        this.pick(1, idx)
      }
      group.append(b)
    })
    for (const [i, b] of [...$('pages').children].entries()) {
      b.classList.toggle('active', this.page === i)
      b.setAttribute('aria-current', this.page === i ? 'page' : 'false')
    }
  }
  key(code) {
    switch (code) {
      case 'KeyA':
        this.cycle(0, -1)
        break
      case 'KeyD':
        this.cycle(0, 1)
        break
      case 'ArrowLeft':
        this.cycle(1, -1)
        break
      case 'ArrowRight':
        this.cycle(1, 1)
        break
      case 'KeyQ':
      case 'PageUp':
        this.turn(-1)
        break
      case 'KeyE':
      case 'PageDown':
        this.turn(1)
        break
      case 'KeyR':
        this.random()
        break
      case 'KeyH':
      case 'Slash':
        this.app.help()
        break
      case 'KeyV':
        this.app.showModes()
        break
      case 'KeyB':
        this.app.guide()
        break
      case 'Enter':
      case 'Space':
      case 'NumpadEnter':
        this.app.start()
        break
      default:
        if (/^Digit[1-8]$/.test(code)) this.pick(this.side, this.page * 8 + Number(code.at(-1)) - 1)
        else return false
    }
    return true
  }
  draw(ctx, v, t) {
    const { W, spread, ground, sz } = v
    for (let i = 0; i < 2; i++) {
      const id = roster[this.picks[i]].id
      const dir = i ? -1 : 1
      const x = Math.round(W / 2) - dir * spread
      const elapsed = t - this.anim[i]
      const blink = (t + i * 1.6) % 4.9 > 4.78
      const action =
        elapsed < 0.09
          ? 'wind'
          : elapsed < 0.24
            ? 'punch'
            : elapsed < 0.56
              ? 'win'
              : blink
                ? 'blink'
                : 'idle'
      const frame = Math.floor(t * 5.5 + i * 3)
      const scale = sz * (id === 'rust' ? 1.04 : id === 'moonbit' ? 1 : 1.08)
      const drift = (id === 'moonbit' ? 7 : id === 'rust' ? 0 : 2) * dir
      shadow(ctx, x + drift, ground, Math.max(15, Math.round((id === 'rust' ? 46 : 36) * scale)))
      drawFighter(
        ctx,
        id,
        action,
        frame,
        x + drift,
        ground,
        scale,
        dir,
        0,
        i === 1 && this.picks[0] === this.picks[1],
      )
    }
  }
}
