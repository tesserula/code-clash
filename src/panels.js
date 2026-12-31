import { t, language } from './i18n.js'
import { roster, modes, levels } from './roster.js'
import { $, keys, copyCanvas } from './menu.js'
import { portrait } from './fighters.js'
import { Study } from './study.js'
import { icon } from './icons.js'
import { stageNames } from './stages.js'
import { Landscape } from './landscape.js'
import { tracks, defaultMix } from './cues.js'

function pane(app, kind, title, body, actions, footer = false) {
  app.refreshMixer = null
  app.panel = kind
  $('curtain').hidden = false
  $('select').inert = true
  $('fight').inert = true
  const modal = $('modal')
  modal.className = kind
  modal.innerHTML =
    '<header class="dialogTitle"><span id="modal-title">' +
    title +
    '</span>' +
    (kind !== 'result'
      ? '<button data-cmd="back" class="close" aria-label="' +
        t('close') +
        '">' +
        icon('close') +
        '</button>'
      : '') +
    '</header><div class="dialogBody">' +
    body +
    '</div>' +
    (footer ? '<div class="dialogFoot">' + footer + '</div>' : '')
  modal.scrollTop = 0
  for (const b of modal.querySelectorAll('[data-cmd]')) {
    b.onclick = () => {
      const cmd = b.dataset.cmd
      if (cmd === 'back') app.back()
      else if (actions[cmd]) actions[cmd](b)
    }
  }
  app.modalIndex = -1
  app.input.clear()
}
export function hidePanel(app) {
  $('curtain').hidden = true
  $('modal').replaceChildren()
  $('select').inert = false
  $('fight').inert = false
  app.panel = null
  app.refreshMixer = null
  app.study = null
  app.guidePick = null
  app.zoomGuide = null
  app.modalIndex = -1
  app.input.clear()
}
export function modesPanel(app, choose = app.mode, level = app.difficulty, stage = app.stage) {
  const body =
    modes
      .map(
        (key, i) =>
          '<button class="choice ' +
          (choose === key ? 'chosen' : '') +
          '" data-cmd="mode" data-key="' +
          key +
          '">' +
          '<i>' +
          ['01', '02', '03', '04'][i] +
          '</i><span>' +
          t(key) +
          '</span><small>' +
          t(key + 'Info') +
          '</small>' +
          (choose === key ? icon('check') : '') +
          '</button>',
      )
      .join('') +
    (choose !== 'versus'
      ? '<div class="levels"><span>' +
        t('difficulty') +
        '</span>' +
        levels
          .map(
            (name, i) =>
              '<button data-cmd="level" class="' +
              (level === i ? 'chosen' : '') +
              '" data-level="' +
              i +
              '">' +
              t(name) +
              '</button>',
          )
          .join('') +
        '</div>'
      : '')
  const location =
    choose === 'arcade'
      ? '<p class="tour">' + t('tour') + '</p>'
      : '<div class="locations"><button type="button" data-cmd="prev" aria-label="' +
        t('prevStage') +
        '">' +
        icon('left') +
        '</button><canvas id="map" width="144" height="60"></canvas>' +
        '<div><small>' +
        t('stage') +
        ' ' +
        (stage + 1) +
        ' / ' +
        stageNames.length +
        '</small><span>' +
        t(stageNames[stage]) +
        '</span></div>' +
        '<button type="button" data-cmd="next" aria-label="' +
        t('nextStage') +
        '">' +
        icon('right') +
        '</button></div>'
  const keep = (cmd, test) => {
    app.sound.play('select')
    const b = [...$('modal').querySelectorAll('button[data-cmd="' + cmd + '"]')].find(test)
    if (b && app.modalkbd) b.focus({ preventScroll: true })
  }
  pane(
    app,
    'modes',
    t('modes'),
    body + location,
    {
      mode(b) {
        modesPanel(app, b.dataset.key, level, stage)
        keep('mode', (x) => x.dataset.key === b.dataset.key)
      },
      level(b) {
        modesPanel(app, choose, Number(b.dataset.level), stage)
        keep('level', (x) => x.dataset.level === b.dataset.level)
      },
      prev() {
        modesPanel(app, choose, level, (stage + stageNames.length - 1) % stageNames.length)
        keep('prev', () => true)
      },
      next() {
        modesPanel(app, choose, level, (stage + 1) % stageNames.length)
        keep('next', () => true)
      },
      apply() {
        app.applyMode(choose, level, stage)
      },
    },
    '<button class="primary" data-cmd="apply">' + t('confirm') + '</button>',
  )
  if ($('map')) {
    const art = document.createElement('canvas')
    art.width = 432
    art.height = 180
    new Landscape().draw(art.getContext('2d'), 1.2, 155, stage, false)
    const ctx = $('map').getContext('2d')
    ctx.drawImage(art, 0, 0, 144, 60)
  }
}

const controls = [
  ['moveBoth', ['A', 'D'], ['←', '→']],
  ['jump', ['W'], ['↑']],
  ['guard', ['S'], ['↓']],
  ['light', ['J'], ['1']],
  ['heavy', ['K'], ['2']],
  ['skill', ['L'], ['3']],
  ['super', ['I'], ['4']],
]
export function helpPanel(app) {
  const fighters = app.match
    ? app.match.players.map((p) => p.ref)
    : app.selection.picks.map((i) => roster[i])
  const body =
    '<div class="manual"><div class="keyGuide"><div><b>' +
    t('action') +
    '</b><b>1P</b><b>2P</b></div>' +
    controls
      .map(([name, a, b]) => '<div><span>' + t(name) + '</span>' + keys(a) + keys(b) + '</div>')
      .join('') +
    '</div><div class="notes">' +
    '<h3>' +
    t('picking') +
    '</h3><p>' +
    t('pickingInfo') +
    '</p>' +
    '<h3>' +
    t('combos') +
    '</h3><p>' +
    t('combosInfo') +
    '</p>' +
    '<p>' +
    t('defenseInfo') +
    '</p>' +
    '<h3>' +
    t('meter') +
    '</h3><p>' +
    t('meterInfo') +
    '</p>' +
    '</div></div><div class="moveCards">' +
    fighters
      .map(
        (a, i) =>
          '<div class="moveCard"><i></i><section><h3>' +
          a.name +
          ' · ' +
          a.move +
          '</h3><p>' +
          a.tip +
          '</p><b>' +
          t('ex') +
          ' · ' +
          a.superName +
          '</b></section></div>',
      )
      .join('') +
    '</div>' +
    '<div class="footNote">' +
    t('shortcuts') +
    '<br>' +
    t('gamepad') +
    '</div>'
  pane(app, 'help', t('controls'), body, {})
  for (const [i, node] of [...$('modal').querySelectorAll('.moveCard i')].entries())
    node.append(copyCanvas(portrait(fighters[i].id, i === 1 ? -1 : 1)))
}
export function pausePanel(app) {
  const m = app.match
  const header =
    m.mode === 'arcade'
      ? t('stageNumber', { n: m.stageNumber })
      : m.practice
        ? t('training')
        : t('round', { n: m.round })
  const items = [
    ['resume', t('resume')],
    ['retry', m.practice ? t('resetTraining') : t('retry')],
    ['help', t('controls')],
    ['audio', t('audio')],
    [
      'language',
      icon('globe') +
        (language === 'zh' ? '<span lang="en">English</span>' : '<span lang="zh-CN">中文</span>') +
        '<kbd>G</kbd>',
    ],
    ['menu', t('menu')],
  ]
  pane(
    app,
    'pause',
    t('paused'),
    '<p class="subheading">' +
      header +
      '</p><div class="stack">' +
      items
        .map(
          ([key, name], i) =>
            '<button class="' +
            (i === 0 ? 'primary' : 'secondary') +
            '" data-cmd="' +
            key +
            '">' +
            name +
            '</button>',
        )
        .join('') +
      '</div>',
    {
      resume: () => app.resume(),
      language: () => app.toggleLanguage(),
      retry: () => app.start(true),
      menu: () => app.goMenu(),
      help: () => app.help(),
      audio: () => app.mixer(),
    },
  )
}

export function resultPanel(app) {
  const m = app.match,
    i = m.winner,
    a = m.players[i]
  const arcade = app.mode === 'arcade',
    won = m.winner === 0,
    next = arcade && won && app.stageIndex < 4
  const champion = arcade && won && !next
  const title = champion
    ? t('champion')
    : arcade
      ? next
        ? t('stageWin')
        : t('stageLoss')
      : app.mode === 'versus'
        ? t('winner', { name: i + 1 + 'P' })
        : won
          ? t('victory')
          : t('defeat')
  const hasNext = next ? roster[app.ladder[app.stageIndex + 1]] : null
  const line = champion
    ? t('cleared', { name: a.ref.name })
    : next
      ? t('nextOpponent', { name: hasNext.name })
      : arcade
        ? t('stageNumber', { n: m.stageNumber })
        : t('winner', { name: a.ref.name })
  const body =
    '<div id="scores"><i></i><strong>' +
    m.wins[0] +
    ' - ' +
    m.wins[1] +
    '</strong><i></i></div>' +
    '<p class="subheading">' +
    line +
    '</p>' +
    '<div id="stats">' +
    [
      [t('combo'), 'combo'],
      [t('damage'), 'damage'],
      [t('parries'), 'parries'],
    ]
      .map(
        ([label, key]) =>
          '<p><b>' + m.stats[0][key] + '</b>' + label + '<b>' + m.stats[1][key] + '</b></p>',
      )
      .join('') +
    '</div>' +
    '<div class="stack"><button data-cmd="next" class="primary">' +
    (next ? t('advance') : champion ? t('replay') : arcade ? t('retryStage') : t('rematch')) +
    '</button><button data-cmd="menu" class="secondary">' +
    t('menu') +
    '</button></div>'
  pane(app, 'result', title, body, { next: () => app.rematch(), menu: () => app.goMenu() })
  for (const [k, n] of [...$('modal').querySelectorAll('#scores i')].entries()) {
    n.append(copyCanvas(portrait(m.players[k].ref.id, k ? -1 : 1)))
  }
}

export function guidePanel(app) {
  const tags = app.selection.tags()
  const grid = roster
    .map(
      (f, i) =>
        '<button type="button" data-cmd="read" data-index="' +
        i +
        '" aria-label="' +
        f.name +
        '"><i></i><span>' +
        f.name +
        '</span></button>',
    )
    .join('')
  const body =
    '<div id="directory"><div id="guideGrid">' +
    grid +
    '</div><section id="profile"></section></div>' +
    '<div class="assign">' +
    tags
      .map(
        (tag, i) =>
          '<button data-cmd="pick" data-side="' + i + '">' + t('assign', { side: tag }) + '</button>',
      )
      .join('') +
    '</div>'
  pane(app, 'guide', t('guideTitle') + ' · ' + roster.length, body, {
    read(b) {
      app.guidePick(Number(b.dataset.index))
    },
    pick(b) {
      const side = Number(b.dataset.side)
      app.selection.pick(side, app.guideIndex)
      hidePanel(app)
    },
  })
  const toggle = document.createElement('button')
  toggle.id = 'zoomGuide'
  toggle.title = t('zoom')
  const modal = $('modal')
  modal.querySelector('.dialogTitle').insertBefore(toggle, modal.querySelector('.close'))
  app.zoomGuide = (show = !modal.classList.contains('detail'), silent = false) => {
    modal.classList.toggle('detail', show)
    toggle.setAttribute('aria-pressed', show)
    toggle.innerHTML = icon(show ? 'book' : 'full') + (show ? t('grid') : t('closeUp')) + '<kbd>Z</kbd>'
    if (!silent) app.sound.play('select', show ? 1.25 : 0.8)
  }
  toggle.onclick = () => app.zoomGuide()
  app.zoomGuide(false, true)
  const buttons = [...$('guideGrid').children]
  buttons.forEach((b, i) => {
    const f = roster[i]
    b.querySelector('i').append(copyCanvas(portrait(f.id)))
    b.style.setProperty('--id', f.color)
    b.style.setProperty('--inked', f.color + '35')
    b.style.setProperty('--glint', f.color + '14')
    for (let j = 0; j < 2; j++)
      if (i === app.selection.picks[j]) {
        const badge = document.createElement('b')
        badge.textContent = tags[j]
        badge.className = 'team' + j
        b.append(badge)
      }
  })
  app.guidePick = (idx, silent = false) => {
    idx = (idx + roster.length) % roster.length
    app.guideIndex = idx
    if (!silent) app.sound.play('select', 1.05)
    const f = roster[idx]
    for (let i = 0; i < buttons.length; i++) {
      buttons[i].classList.toggle('selected', idx === i)
      buttons[i].setAttribute('aria-pressed', idx === i)
    }
    const gauge = (name, stat) =>
      '<div><span>' +
      name +
      '</span><i>' +
      Array.from(
        { length: 7 },
        (_, i) =>
          '<b class="' +
          (i < Math.max(1, Math.min(7, 4 + Math.round((stat - 1) * 18))) ? 'on' : '') +
          '"></b>',
      ).join('') +
      '</i></div>'
    const bio = $('profile')
    bio.style.setProperty('--id', f.color)
    bio.innerHTML =
      '<canvas width="216" height="122" role="img" aria-label="' +
      t('portrait', { name: f.name }) +
      '"></canvas>' +
      '<div class="bio"><div class="heroName"><button aria-label="' +
      t('prevFighter') +
      '" data-browse="-1">' +
      icon('left') +
      '</button><h2>' +
      f.name +
      '</h2><button aria-label="' +
      t('nextFighter') +
      '" data-browse="1">' +
      icon('right') +
      '</button></div><small>' +
      f.title +
      '</small><div class="syntax"></div>' +
      '<div class="bars">' +
      gauge(t('speed'), f.speed) +
      gauge(t('power'), f.power) +
      gauge(t('life'), f.life) +
      '</div></div>' +
      '<div class="moves"><button type="button" data-preview="skill" aria-label="' +
      t('preview', { move: f.move }) +
      '"><span><kbd>L</kbd>' +
      f.move +
      '</span><em>' +
      icon('play') +
      t('demo') +
      '</em></button>' +
      '<p>' +
      f.tip +
      '</p><button type="button" data-preview="ex" aria-label="' +
      t('previewSuper', { move: f.superName }) +
      '"><span><kbd>I</kbd>' +
      f.superName +
      '</span><em>' +
      icon('play') +
      t('ex') +
      '</em></button></div>'
    bio.style.setProperty('--inked', f.color + '35')
    delete bio.dataset.move
    bio.querySelector('.syntax').textContent = f.code
    const portrait = bio.firstChild
    portrait.title = t('zoom')
    app.study = new Study(portrait, f, idx, app.sound)
    let startX = null
    portrait.onpointerdown = (e) => {
      startX = e.clientX
      portrait.setPointerCapture(e.pointerId)
    }
    portrait.onpointerup = (e) => {
      if (startX === null) return
      const dist = e.clientX - startX
      startX = null
      if (Math.abs(dist) > 30) app.guidePick(idx + (dist > 0 ? -1 : 1))
      else app.zoomGuide()
    }
    portrait.onpointercancel = () => {
      startX = null
    }
    for (const b of bio.querySelectorAll('[data-browse]'))
      b.onclick = () => app.guidePick(idx + Number(b.dataset.browse))
    for (const b of bio.querySelectorAll('[data-preview]'))
      b.onclick = () => app.study.play(b.dataset.preview === 'ex')
  }
  app.guidePick(app.selection.picks[app.selection.side], true)
}

const covers = []
function albumArt(index) {
  if (!covers[index]) {
    const art = document.createElement('canvas')
    art.width = 303
    art.height = 165
    const c = art.getContext('2d')
    const scene = new Landscape()
    scene.draw(c, 1.8, 148, Math.max(0, index - 1), false)
    if (!index) {
      const logo = document.querySelector('#title canvas')
      c.fillStyle = '#0128257d'
      c.fillRect(0, 0, 303, 165)
      if (logo) c.drawImage(logo, 14, 52, 275, (275 * logo.height) / logo.width)
    }
    const cv = (covers[index] = document.createElement('canvas'))
    cv.width = 101
    cv.height = 55
    cv.getContext('2d').drawImage(art, 0, 0, 101, 55)
  }
  return copyCanvas(covers[index])
}

export function mixerPanel(app) {
  const { sound } = app
  const levels = [
    ['music', t('music')],
    ['effects', t('effects')],
  ]
  pane(
    app,
    'mixer',
    t('audio'),
    '<div class="console"><div class="master"><span id="playing" aria-live="polite"></span><button data-cmd="mute" id="mute"></button></div>' +
      levels
        .map(
          ([id, title]) =>
            '<label class="fader" for="mix-' +
            id +
            '"><span>' +
            title +
            '</span><input id="mix-' +
            id +
            '" type="range" min="0" max="100" step="1" data-level="' +
            id +
            '"><output id="amount-' +
            id +
            '" for="mix-' +
            id +
            '"></output></label>',
        )
        .join('') +
      '</div><div class="playMode"><span>' +
      t('songs') +
      ' <small> / BGM</small></span><button data-cmd="auto" id="autoMusic"></button></div>' +
      '<div class="records">' +
      tracks
        .map(
          ([, name], i) =>
            '<button data-cmd="song" data-song="' +
            i +
            '"><span>' +
            t(name) +
            '<small>' +
            t(i ? stageNames[i - 1] : 'lobby') +
            '</small></span><b aria-hidden="true"></b></button>',
        )
        .join('') +
      '</div><div class="mixFoot"><button data-cmd="reset">' +
      t('reset') +
      '</button><button class="primary" data-cmd="back">' +
      t('done') +
      '</button></div>',
    {
      mute() {
        app.toggleAudio()
      },
      auto() {
        app.configure({ track: -1 })
        sound.play('select')
      },
      reset() {
        if (!sound.enabled) app.toggleAudio()
        app.configure(defaultMix)
        sound.play('select')
      },
      song(b) {
        app.configure({ track: Number(b.dataset.song) })
      },
    },
  )
  const items = [...$('modal').querySelectorAll('[data-song]')]
  items.forEach((b, i) => b.prepend(albumArt(i)))
  const bars = '<i class="eq" aria-hidden="true"><i></i><i></i><i></i><i></i></i>'
  app.refreshMixer = () => {
    const { mix, enabled, current } = sound
    const active = enabled && mix.music > 0
    const auto = mix.track === -1
    $('modal').classList.toggle('quiet', !active)
    $('playing').innerHTML =
      bars + (active ? t(tracks[current][1]) : enabled ? t('zeroVolume') : t('muted'))
    $('mute').setAttribute('aria-pressed', String(enabled))
    $('mute').innerHTML =
      icon(enabled ? 'sound' : 'mute') + (enabled ? t('mute') : t('unmute')) + ' <kbd>M</kbd>'
    $('autoMusic').setAttribute('aria-pressed', String(auto))
    $('autoMusic').innerHTML = (auto ? icon('check') : '') + t('auto')
    items.forEach((b, i) => {
      b.setAttribute('aria-pressed', String(i === mix.track))
      b.classList.toggle('playing', i === current)
      b.querySelector('b').innerHTML = i === current ? (active ? bars : icon('mute')) : icon('play')
    })
    for (const [id] of levels) {
      const el = $('mix-' + id)
      el.value = mix[id]
      el.style.setProperty('--amount', el.value + '%')
      $('amount-' + id).value = el.value + '%'
    }
  }
  for (const [id] of levels) {
    const el = $('mix-' + id)
    el.oninput = () => app.configure({ [id]: el.valueAsNumber })
    if (id === 'effects') el.onchange = () => sound.play('punch')
  }
  app.refreshMixer()
}
