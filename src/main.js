import { language, resolveLanguage, setLanguage, t } from './i18n.js'
import { Selection, viewport, $ } from './menu.js'
import { Landscape } from './landscape.js'
import { Sound } from './sound.js'
import { icon } from './icons.js'
import { Input } from './input.js'
import { Match } from './combat.js'
import { roster, levels } from './roster.js'
import { BattleView } from './battle-view.js'
import {
  modesPanel,
  helpPanel,
  guidePanel,
  pausePanel,
  resultPanel,
  hidePanel,
  mixerPanel,
} from './panels.js'

function read(key, def) {
  try {
    return JSON.parse(localStorage.getItem('clash:' + key)) ?? def
  } catch {
    return def
  }
}
function save(key, data) {
  try {
    localStorage.setItem('clash:' + key, JSON.stringify(data))
  } catch {}
}

class Game {
  constructor() {
    const requested = new URL(location.href).searchParams.get('lang')
    setLanguage(
      resolveLanguage(requested, read('language', null), navigator.languages || [navigator.language]),
    )
    this.canvas = $('scene')
    this.ctx = this.canvas.getContext('2d', { alpha: false })
    this.land = new Landscape()
    this.time = 0
    this.last = performance.now()
    this.accum = 0
    this.mode = 'cpu'
    const difficulty = read('difficulty', 1)
    this.difficulty = levels[difficulty] ? difficulty : 1
    this.sound = new Sound(read('audio', true), read('mix', {}))
    this.panel = null
    this.match = null
    this.stage = 0
    this.stageIndex = 0
    this.ladder = []
    this.input = new Input(this)
    this.selection = new Selection(this)
    this.battle = new BattleView(this)
    $('pause').innerHTML = icon('pause')
    $('pause').onclick = () => this.pause()
    this.resize()
    window.addEventListener('resize', () => this.resize())
    document.addEventListener('fullscreenchange', () => {
      this.selection.fullscreenLabel()
      this.resize()
    })
    const enableAudio = () => this.sound.unlock()
    window.addEventListener('pointerdown', enableAudio, { capture: true })
    window.addEventListener('pointerup', enableAudio, { capture: true })
    window.addEventListener('touchend', enableAudio, { capture: true, passive: true })
    window.addEventListener('keydown', (e) => this.key(e))
    window.addEventListener('blur', () => this.blur())
    document.addEventListener('visibilitychange', () => {
      if (document.hidden) {
        this.blur()
        this.sound.ctx?.suspend().catch(() => {})
      } else {
        this.last = performance.now()
        if (this.sound.ctx) this.sound.unlock()
      }
    })
    $('curtain').addEventListener('click', (e) => {
      if (e.target === $('curtain') && this.panel !== 'result') this.back()
    })
    requestAnimationFrame((t) => this.draw(t))
  }
  resize() {
    const v = (this.v = viewport())
    this.canvas.width = v.W
    this.canvas.height = v.H
    this.ctx.imageSmoothingEnabled = false
    if (this.match) {
      this.battle.size(this.match)
      this.input.paint(this.match)
    }
  }
  blur() {
    this.input.clear()
    if (this.match && !this.panel && this.match.phase !== 'done') this.pause()
  }
  toggleLanguage() {
    setLanguage(language === 'en' ? 'zh' : 'en')
    save('language', language)
    // An explicit link wins over a saved preference. Keep that link current on a manual switch.
    const url = new URL(location.href)
    if (url.searchParams.has('lang')) {
      url.searchParams.set('lang', language)
      try {
        history.replaceState(history.state, '', url)
      } catch {}
    }
    this.selection.localize()
    this.input.localize()
    if (this.match) {
      this.battle.localize(this.match)
      this.input.paint(this.match)
      pausePanel(this)
      if (this.keyboardFocus) $('modal').querySelector('[data-cmd="language"]').focus()
    }
    this.sound.play('select', 1.2)
  }
  toggleAudio() {
    this.sound.set(!this.sound.enabled)
    save('audio', this.sound.enabled)
    $('sound').innerHTML = icon(this.sound.enabled ? 'sound' : 'mute') + '<span>BGM</span>'
    if (this.panel === 'mixer') this.refreshMixer()
    $('sound').setAttribute('aria-pressed', this.sound.enabled)
    this.sound.play('select')
    this.toast(t(this.sound.enabled ? 'soundOn' : 'soundOff'))
  }
  configure(change) {
    this.sound.configure(change)
    save('mix', this.sound.mix)
    if (this.panel === 'mixer') this.refreshMixer()
  }
  mixer() {
    if (this.match) {
      if (!this.panel) this.pause()
      this.sound.battle(true, false)
    }
    this.sound.play('select')
    mixerPanel(this)
  }
  async fullscreen() {
    try {
      if (document.fullscreenElement) await document.exitFullscreen()
      else if (document.documentElement.requestFullscreen)
        await document.documentElement.requestFullscreen()
      else throw Error()
    } catch {
      this.toast(t('noFullscreen'))
    }
  }
  toast(text) {
    const msg = $('toast')
    msg.textContent = text
    msg.className = 'show'
    clearTimeout(this.toastId)
    this.toastId = setTimeout(() => (msg.className = ''), 1500)
  }
  showModes() {
    this.sound.play('select')
    modesPanel(this)
  }
  applyMode(key, level, stage) {
    this.mode = key
    this.difficulty = level
    this.stage = stage
    save('difficulty', level)
    this.sound.play('confirm', 1.34)
    hidePanel(this)
    this.selection.refresh()
  }
  help() {
    this.sound.play('select')
    helpPanel(this)
  }
  guide() {
    this.sound.play('select')
    guidePanel(this)
  }
  pause() {
    if (this.panel || !this.match) return
    this.sound.play('select', 0.8)
    this.sound.battle(true, true)
    pausePanel(this)
  }
  resume() {
    if (!this.match) return
    hidePanel(this)
    this.sound.battle(true)
    this.sound.play('select')
    this.last = performance.now()
  }
  back() {
    if (this.panel === 'result') this.goMenu()
    else if (this.panel === 'mixer' && this.match) {
      this.sound.battle(true, true)
      pausePanel(this)
    } else if (this.panel === 'help' && this.match) pausePanel(this)
    else if (this.match) this.resume()
    else {
      hidePanel(this)
      this.sound.play('select', 0.78)
    }
  }
  buttons() {
    return [...$('modal').querySelectorAll('button:not(.close),input[type=range]')]
  }
  modalStep(step) {
    if (this.panel === 'guide') {
      this.guidePick(this.guideIndex + step)
      return
    }
    const list = this.buttons()
    if (!list.length) return
    let index = list.indexOf(document.activeElement)
    this.modalIndex =
      index < 0 ? (step > 0 ? 0 : list.length - 1) : (index + step + list.length) % list.length
    this.modalkbd = true
    list[this.modalIndex].focus()
    this.sound.play('select')
  }
  modalEnter() {
    if (document.activeElement?.classList.contains('close')) {
      document.activeElement.click()
      return
    }
    if (
      this.panel === 'guide' &&
      !document.activeElement?.closest('.assign,[data-preview],[data-browse],#zoomGuide')
    ) {
      document.querySelector('.assign button[data-side="' + this.selection.side + '"]').click()
      return
    }
    const list = this.buttons()
    if (document.activeElement?.type === 'range') this.modalStep(1)
    else if (list.includes(document.activeElement)) document.activeElement.click()
    else if (this.panel === 'modes') $('modal').querySelector('.primary').click()
    else if (!list.length) this.back()
    else list[0].click()
  }
  key(e) {
    if (e.metaKey || e.ctrlKey || e.altKey || e.code === 'Tab') return
    const key = e.code
    if (
      this.panel === 'mixer' &&
      e.target.type === 'range' &&
      ['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(key)
    )
      return
    if (
      ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Space', 'Enter', 'PageUp', 'PageDown'].includes(
        key,
      )
    )
      e.preventDefault()
    if (e.repeat) return
    this.sound.unlock()
    if (key === 'KeyG' && ((!this.match && !this.panel) || this.panel === 'pause')) {
      this.toggleLanguage()
    } else if (key === 'KeyM') {
      this.toggleAudio()
      if (this.panel === 'pause') pausePanel(this)
    } else if (key === 'KeyN' && (!this.panel || this.panel === 'pause')) this.mixer()
    else if (key === 'KeyF') this.fullscreen()
    else if (this.panel) {
      if (
        key === 'Escape' ||
        (key === 'KeyN' && this.panel === 'mixer') ||
        (key === 'KeyB' && this.panel === 'guide') ||
        (key === 'KeyP' && this.panel === 'pause') ||
        (key === 'KeyH' && this.panel === 'help')
      )
        this.back()
      else if (['Space', 'Enter', 'NumpadEnter'].includes(key)) this.modalEnter()
      else if (this.panel === 'help' && ['ArrowUp', 'ArrowDown', 'PageUp', 'PageDown'].includes(key))
        $('modal').scrollBy(0, key.includes('Up') ? -100 : 100)
      else if (this.panel === 'guide' && key === 'KeyZ') this.zoomGuide()
      else if (this.panel === 'guide' && ['KeyL', 'KeyI'].includes(key)) this.study.play(key === 'KeyI')
      else if (this.panel === 'guide' && ['ArrowUp', 'ArrowDown', 'KeyW', 'KeyS'].includes(key))
        this.modalStep(
          (['ArrowUp', 'KeyW'].includes(key) ? -1 : 1) * ($('modal').classList.contains('detail') ? 1 : 6),
        )
      else if (this.panel === 'guide' && (key === 'Digit1' || key === 'Digit2'))
        document.querySelector('.assign button[data-side="' + (Number(key.at(-1)) - 1) + '"]').click()
      else if (['ArrowUp', 'ArrowLeft', 'KeyW', 'KeyA'].includes(key)) this.modalStep(-1)
      else if (['ArrowDown', 'ArrowRight', 'KeyS', 'KeyD'].includes(key)) this.modalStep(1)
    } else if (this.match) {
      if (key === 'Escape' || key === 'KeyP') this.pause()
      else if (key === 'KeyH') {
        this.pause()
        this.help()
      } else if (key === 'KeyT' && this.match.practice) this.dummy()
      else if (key === 'Enter' && this.match.phase === 'intro') this.match.skipIntro()
      else if (this.input.key(key)) e.preventDefault()
    } else if (
      ['Enter', 'Space'].includes(key) &&
      document.activeElement?.matches('button:focus-visible') &&
      this.keyboardFocus
    ) {
      document.activeElement.click()
    } else if (this.selection.key(key)) e.preventDefault()
  }
  dummy() {
    if (!this.match?.practice) return
    this.match.dummy = (this.match.dummy + 1) % 3
    this.battle.hints(this.match)
    this.sound.play('select')
  }
  start(retry = false) {
    const [l, r] = this.selection.picks
    if (!retry) {
      this.stageIndex = 0
      const others = roster.map((_, i) => i).filter((i) => i !== l && i !== r)
      for (let n = others.length - 1; n > 0; n--) {
        const i = Math.floor(Math.random() * (n + 1))
        ;[others[n], others[i]] = [others[i], others[n]]
      }
      this.ladder = [r, ...others.slice(0, 4)]
    }
    const arc = this.mode === 'arcade',
      second = arc ? this.ladder[this.stageIndex] : r
    const dummy = retry && this.match?.practice ? this.match.dummy : 0
    this.match = new Match({
      first: roster[l].id,
      second: roster[second].id,
      mode: this.mode,
      level: this.difficulty,
    })
    this.match.stageNumber = this.stageIndex + 1
    this.match.stage = arc ? this.stageIndex : this.stage
    this.match.dummy = dummy
    this.sound.unlock()
    this.sound.play('confirm')
    this.sound.battle(true, false, this.match.stage)
    $('toast').className = ''
    hidePanel(this)
    $('fight').hidden = false
    $('select').hidden = true
    this.accum = 0
    this.resize()
    this.last = performance.now()
    this.battle.advance(this.match)
  }
  finish() {
    this.sound.play('confirm', this.match.winner === 0 ? 1 : 0.77)
    this.sound.battle(true, true)
    resultPanel(this)
  }
  rematch() {
    if (this.mode === 'arcade' && this.match.winner === 0) {
      if (this.stageIndex === 4) {
        this.start(false)
        return
      }
      this.stageIndex++
    }
    this.start(true)
  }
  goMenu() {
    hidePanel(this)
    this.match = null
    this.sound.battle(false)
    this.sound.play('select', 0.81)
    $('fight').hidden = true
    $('select').hidden = false
    this.selection.refresh()
    this.resize()
  }
  draw(t) {
    const dt = Math.min(0.11, Math.max(0, (t - this.last) / 1000))
    this.last = t
    this.input.poll()
    if (!this.panel) this.time += dt
    if (this.panel === 'guide') this.study?.update(dt)
    const c = this.ctx,
      v = this.v
    if (this.match) {
      if (!this.panel) {
        this.accum += dt
        while (this.accum >= 1 / 60) {
          this.accum -= 1 / 60
          // Impact stops simulation for a few frames. Keep taps for the first frame that can act.
          if (this.match.freeze > 0) this.match.tick()
          else this.match.tick(...this.input.sample())
          this.battle.advance(this.match)
          if (this.match.phase === 'done') {
            this.finish()
            break
          }
        }
      }
      this.battle.draw(c, this.match, this.time)
      if (this.input.touching) this.input.paint(this.match)
    } else {
      this.land.draw(c, this.time, v.ground, this.mode === 'arcade' ? 0 : this.stage, true, {
        still: this.battle.reduced.matches,
      })
      this.selection.draw(c, v, this.time)
    }
    requestAnimationFrame((now) => this.draw(now))
  }
}
const game = new Game()
window.addEventListener(
  'keydown',
  (e) => {
    if (e.code === 'Tab') game.keyboardFocus = true
  },
  true,
)
window.addEventListener(
  'pointerdown',
  () => {
    game.keyboardFocus = false
  },
  true,
)
if (__DEBUG__) window.game = game
