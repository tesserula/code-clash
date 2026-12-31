import { t } from './i18n.js'
import { keys } from './combat.js'
import { $ } from './menu.js'
const bindings = [
  {
    KeyA: 'left',
    KeyD: 'right',
    KeyW: 'jump',
    KeyS: 'guard',
    KeyJ: 'light',
    KeyK: 'heavy',
    KeyL: 'skill',
    KeyI: 'super',
    Space: 'super',
  },
  {
    ArrowLeft: 'left',
    ArrowRight: 'right',
    ArrowUp: 'jump',
    ArrowDown: 'guard',
    Digit1: 'light',
    Digit2: 'heavy',
    Digit3: 'skill',
    Digit4: 'super',
    Numpad1: 'light',
    Numpad2: 'heavy',
    Numpad3: 'skill',
    Numpad4: 'super',
    Numpad0: 'super',
  },
]
const controls = {
  jump: 'touchJump',
  guard: 'touchGuard',
  light: 'touchLight',
  heavy: 'touchHeavy',
  skill: 'touchSkill',
  super: 'touchSuper',
}
const codeOf = (code) => bindings.map((b) => keys[b[code]] || 0)
export class Input {
  constructor(app) {
    this.app = app
    this.touching =
      matchMedia('(pointer:coarse)').matches || (navigator.maxTouchPoints > 0 && innerWidth < 1100)
    this.down = new Set()
    this.pointers = new Map()
    this.clear()
    this.buildTouch()
    window.addEventListener('keyup', (e) => this.down.delete(e.code))
    window.addEventListener(
      'pointerdown',
      (e) => {
        if (e.pointerType === 'touch' && !this.touching) {
          this.touching = true
          if (this.app.match) this.app.resize()
        }
      },
      { capture: true },
    )
    document.addEventListener('contextmenu', (e) => {
      if (this.app.match) e.preventDefault()
    })
  }
  clear() {
    this.down.clear()
    this.pointers.clear()
    this.taps = [0, 0]
    this.pad = [0, 0]
    this.padButtons ??= [0, 0]
    this.ignored = [...this.padButtons]
    for (const b of document.querySelectorAll('.press')) b.classList.remove('press')
  }
  key(code) {
    const values = codeOf(code)
    if (!values.some(Boolean)) return false
    this.down.add(code)
    for (let i = 0; i < 2; i++) this.taps[i] |= values[i]
    return true
  }
  sample() {
    const out = [this.taps[0] | this.pad[0], this.taps[1] | this.pad[1]]
    for (const code of this.down) {
      out[0] |= keys[bindings[0][code]] || 0
      out[1] |= keys[bindings[1][code]] || 0
    }
    for (const b of this.pointers.values()) if (b) out[+b.dataset.player] |= keys[b.dataset.act]
    this.taps = [0, 0]
    return out
  }
  poll() {
    if (!navigator.getGamepads) return
    let pads
    try {
      pads = [...navigator.getGamepads()].filter(Boolean)
    } catch {
      return
    }
    this.pads = pads
    for (let i = 0; i < 2; i++) {
      const p = pads[i]
      if (!p) {
        this.pad[i] = 0
        this.padButtons[i] = 0
        this.ignored[i] = 0
        continue
      }
      const btn = (n) => !!p.buttons[n]?.pressed
      let mask = 0
      if (btn(14) || p.axes[0] < -0.43) mask |= keys.left
      if (btn(15) || p.axes[0] > 0.43) mask |= keys.right
      if (btn(12) || p.axes[1] < -0.52) mask |= keys.jump
      if (btn(13) || p.axes[1] > 0.54 || btn(4)) mask |= keys.guard
      if (btn(0)) mask |= keys.light
      if (btn(1)) mask |= keys.heavy
      if (btn(2)) mask |= keys.skill
      if (btn(3)) mask |= keys.super
      if (btn(9)) mask |= 256
      if (btn(5)) mask |= 512
      if (btn(8)) mask |= 1024
      const press = mask & ~this.padButtons[i]
      this.padButtons[i] = mask
      this.ignored[i] &= mask
      this.pad[i] = mask & 255 & ~this.ignored[i]
      if (!press) continue
      const app = this.app
      app.sound.unlock()
      if (app.panel) {
        if (app.panel === 'guide') {
          if (press & 512) {
            app.zoomGuide()
            continue
          }
          if (press & (keys.skill | keys.super)) {
            app.study.play(!!(press & keys.super))
            continue
          }
          if (press & (keys.jump | keys.guard)) {
            app.modalStep((press & keys.jump ? -1 : 1) * ($('modal').classList.contains('detail') ? 1 : 6))
            continue
          }
        }
        if (
          app.panel === 'mixer' &&
          document.activeElement?.type === 'range' &&
          press & (keys.left | keys.right)
        ) {
          const slider = document.activeElement
          slider.valueAsNumber += press & keys.left ? -5 : 5
          slider.oninput()
          slider.onchange?.()
          continue
        }
        const dir = press & (keys.jump | keys.left) ? -1 : press & (keys.guard | keys.right) ? 1 : 0
        if (dir) app.modalStep(dir)
        else if (press & (keys.light | 256)) app.modalEnter()
        else if (press & keys.heavy) app.back()
      } else if (app.match) {
        if (press & 256) app.pause()
        else this.taps[i] |= press & 255
      } else {
        const side = i || (btn(4) ? 1 : 0)
        if (press & keys.left) app.selection.cycle(side, -1)
        if (press & keys.right) app.selection.cycle(side, 1)
        if (press & 512) app.selection.turn(1)
        if (press & keys.skill) app.selection.random()
        if (press & 1024) app.guide()
        if (press & keys.super) app.showModes()
        if (press & (keys.light | 256)) app.start()
      }
    }
  }
  buildTouch() {
    const panel = $('touch')
    for (let i = 0; i < 2; i++) {
      const row = document.createElement('div')
      row.className = 'touchRow p' + i
      for (const actions of [
        ['left', 'right', 'jump', 'guard'],
        ['light', 'heavy', 'skill', 'super'],
      ]) {
        const group = document.createElement('div')
        group.className = 'pad ' + (actions[0] === 'left' ? 'directions' : 'hits')
        for (const act of actions) {
          const b = document.createElement('button')
          b.dataset.act = act
          b.dataset.player = i
          b.id = 'p' + i + act
          b.append(document.createElement('span'))
          group.append(b)
        }
        row.append(group)
      }
      panel.append(row)
    }
    this.localize()
    const change = (id, b) => {
      const current = this.pointers.get(id)
      if (current === b) return
      if (current) current.classList.remove('press')
      this.pointers.set(id, b)
      if (b) {
        b.classList.add('press')
        this.taps[+b.dataset.player] |= keys[b.dataset.act]
      }
    }
    panel.addEventListener('pointerdown', (e) => {
      const b = e.target.closest('button')
      if (!b) return
      e.preventDefault()
      panel.setPointerCapture(e.pointerId)
      change(e.pointerId, b)
    })
    panel.addEventListener('pointermove', (e) => {
      if (!this.pointers.has(e.pointerId)) return
      const b = document.elementFromPoint(e.clientX, e.clientY)?.closest('button[data-act]')
      change(e.pointerId, b || null)
    })
    const release = (e) => {
      change(e.pointerId, null)
      this.pointers.delete(e.pointerId)
    }
    for (const name of ['pointerup', 'pointercancel', 'lostpointercapture'])
      panel.addEventListener(name, release)
  }
  localize() {
    for (const b of $('touch').querySelectorAll('[data-act]')) {
      const { act, player } = b.dataset
      b.setAttribute('aria-label', Number(player) + 1 + 'P ' + t(act))
      b.firstChild.textContent = act === 'left' ? '◀' : act === 'right' ? '▶' : t(controls[act])
    }
  }
  paint(match) {
    const game = $('game')
    game.classList.toggle('touching', this.touching)
    game.classList.toggle('dual', match.mode === 'versus')
    if (!this.touching) return
    for (let i = 0; i < 2; i++) {
      const p = match.players[i]
      const superBtn = $('p' + i + 'super')
      superBtn.classList.toggle('full', p.meter === 100)
      const skill = $('p' + i + 'skill')
      skill.classList.toggle('cool', !!p.cool)
      const text = p.cool ? t('seconds', { n: Math.ceil(p.cool / 60) }) : t('touchSkill')
      if (skill.firstChild.textContent !== text) skill.firstChild.textContent = text
    }
  }
}
