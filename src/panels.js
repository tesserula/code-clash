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
      ? '<button data-cmd="back" class="close" aria-label="关闭">' + icon('close') + '</button>'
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
        ([key, name, detail], i) =>
          '<button class="choice ' +
          (choose === key ? 'chosen' : '') +
          '" data-cmd="mode" data-key="' +
          key +
          '">' +
          '<i>' +
          ['01', '02', '03', '04'][i] +
          '</i><span>' +
          name +
          '</span><small>' +
          detail +
          '</small>' +
          (choose === key ? icon('check') : '') +
          '</button>',
      )
      .join('') +
    (choose !== 'versus'
      ? '<div class="levels"><span>电脑难度</span>' +
        levels
          .map(
            (name, i) =>
              '<button data-cmd="level" class="' +
              (level === i ? 'chosen' : '') +
              '" data-level="' +
              i +
              '">' +
              name +
              '</button>',
          )
          .join('') +
        '</div>'
      : '')
  const location =
    choose === 'arcade'
      ? '<p class="tour">五座擂台依次挑战，每关一局定胜负。</p>'
      : '<div class="locations"><button type="button" data-cmd="prev" aria-label="上一场地">' +
        icon('left') +
        '</button><canvas id="map" width="144" height="60"></canvas>' +
        '<div><small>场地　' +
        (stage + 1) +
        ' / ' +
        stageNames.length +
        '</small><span>' +
        stageNames[stage] +
        '</span></div>' +
        '<button type="button" data-cmd="next" aria-label="下一场地">' +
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
    '选择模式',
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
    '<button class="primary" data-cmd="apply">确认选择</button>',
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
  ['左右移动', ['A', 'D'], ['←', '→']],
  ['跳跃', ['W'], ['↑']],
  ['防御', ['S'], ['↓']],
  ['轻击', ['J'], ['1']],
  ['重击', ['K'], ['2']],
  ['专属技能', ['L'], ['3']],
  ['必杀技', ['I'], ['4']],
]
export function helpPanel(app) {
  const fighters = app.match
    ? app.match.players.map((p) => p.ref)
    : app.selection.picks.map((i) => roster[i])
  const body =
    '<div class="manual"><div class="keyGuide"><div><b>动作</b><b>1P</b><b>2P</b></div>' +
    controls
      .map(([name, a, b]) => '<div><span>' + name + '</span>' + keys(a) + keys(b) + '</div>')
      .join('') +
    '</div><div class="notes">' +
    '<h3>选人</h3><p>点角色名切换我方和对手，再点头像选人。Q / E 翻页，R 随机对阵，B 打开图鉴。</p>' +
    '<h3>连段与防守</h3><p>命中后按住轻击可打三连，也能接重击或技能。同方向连按两次冲刺。</p>' +
    '<p>受击前按下防御可弹反。持续格挡会消耗防御值。</p>' +
    '<h3>能量</h3><p>蓝条充满可用技能。黄条满后按必杀键，1P 也可按空格。</p>' +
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
          '</p><b>必杀　' +
          a.superName +
          '</b></section></div>',
      )
      .join('') +
    '</div>' +
    '<div class="footNote">Esc 暂停　N 选曲　M 静音　F 全屏　H 帮助<br>手柄　A 轻击　B 重击　X 技能　Y 必杀　LB 防御</div>'
  pane(app, 'help', '操作与出招', body, {})
  for (const [i, node] of [...$('modal').querySelectorAll('.moveCard i')].entries())
    node.append(copyCanvas(portrait(fighters[i].id, i === 1 ? -1 : 1)))
}
export function pausePanel(app) {
  const m = app.match
  const header =
    m.mode === 'arcade'
      ? '第 ' + m.stageNumber + ' / 5 关'
      : m.practice
        ? '训练模式'
        : '第 ' + m.round + ' 回合'
  const items = [
    ['resume', '继续对战'],
    ['retry', m.practice ? '重置训练' : '重新对战'],
    ['help', '操作与出招'],
    ['audio', '音乐与音效'],
    ['menu', '返回选人'],
  ]
  pane(
    app,
    'pause',
    '已暂停',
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
    ? '闯关成功'
    : arcade
      ? next
        ? '本关胜利'
        : '闯关失败'
      : app.mode === 'versus'
        ? i + 1 + 'P 获胜'
        : won
          ? '胜 利'
          : '惜 败'
  const hasNext = next ? roster[app.ladder[app.stageIndex + 1]] : null
  const line = champion
    ? '五关全胜　' + a.ref.name + ' 登顶！'
    : next
      ? '下一关　VS　' + hasNext.name
      : arcade
        ? '第 ' + m.stageNumber + ' / 5 关'
        : a.ref.name + ' 获胜'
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
      ['最高连击', 'combo'],
      ['总伤害', 'damage'],
      ['完美弹反', 'parries'],
    ]
      .map(
        ([label, key]) =>
          '<p><b>' + m.stats[0][key] + '</b>' + label + '<b>' + m.stats[1][key] + '</b></p>',
      )
      .join('') +
    '</div>' +
    '<div class="stack"><button data-cmd="next" class="primary">' +
    (next ? '进入下一关' : champion ? '再次闯关' : arcade ? '再战本关' : '再来一场') +
    '</button><button data-cmd="menu" class="secondary">返回选人</button></div>'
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
      .map((tag, i) => '<button data-cmd="pick" data-side="' + i + '">设为 ' + tag + '</button>')
      .join('') +
    '</div>'
  pane(app, 'guide', '语言图鉴 · ' + roster.length, body, {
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
  toggle.title = '切换全身特写 (Z)'
  const modal = $('modal')
  modal.querySelector('.dialogTitle').insertBefore(toggle, modal.querySelector('.close'))
  app.zoomGuide = (show = !modal.classList.contains('detail'), silent = false) => {
    modal.classList.toggle('detail', show)
    toggle.setAttribute('aria-pressed', show)
    toggle.innerHTML = icon(show ? 'book' : 'full') + (show ? '全员列表' : '全身特写') + '<kbd>Z</kbd>'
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
      f.name +
      ' 像素立绘"></canvas>' +
      '<div class="bio"><div class="heroName"><button aria-label="上一位斗士" data-browse="-1">' +
      icon('left') +
      '</button><h2>' +
      f.name +
      '</h2><button aria-label="下一位斗士" data-browse="1">' +
      icon('right') +
      '</button></div><small>' +
      f.title +
      '</small><div class="syntax"></div>' +
      '<div class="bars">' +
      gauge('速度', f.speed) +
      gauge('力量', f.power) +
      gauge('耐久', f.life) +
      '</div></div>' +
      '<div class="moves"><button type="button" data-preview="skill" aria-label="演示' +
      f.move +
      '"><span><kbd>L</kbd>' +
      f.move +
      '</span><em>' +
      icon('play') +
      '演示</em></button>' +
      '<p>' +
      f.tip +
      '</p><button type="button" data-preview="ex" aria-label="演示必杀' +
      f.superName +
      '"><span><kbd>I</kbd>' +
      f.superName +
      '</span><em>' +
      icon('play') +
      '必杀</em></button></div>'
    bio.style.setProperty('--inked', f.color + '35')
    delete bio.dataset.move
    bio.querySelector('.syntax').textContent = f.code
    const portrait = bio.firstChild
    portrait.title = '切换全身特写 (Z)'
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
    ['music', '背景音乐'],
    ['effects', '战斗音效'],
  ]
  pane(
    app,
    'mixer',
    '音乐与音效',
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
      '</div><div class="playMode"><span>选曲 <small> / BGM</small></span><button data-cmd="auto" id="autoMusic">跟随场景</button></div>' +
      '<div class="records">' +
      tracks
        .map(
          ([, name], i) =>
            '<button data-cmd="song" data-song="' +
            i +
            '"><span>' +
            name +
            '<small>' +
            (i ? stageNames[i - 1] : '选人大厅') +
            '</small></span><b aria-hidden="true"></b></button>',
        )
        .join('') +
      '</div><div class="mixFoot"><button data-cmd="reset">恢复默认</button><button class="primary" data-cmd="back">完成</button></div>',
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
    $('playing').innerHTML = bars + (active ? tracks[current][1] : enabled ? '音乐音量为 0' : '声音已关闭')
    $('mute').setAttribute('aria-pressed', String(enabled))
    $('mute').innerHTML = icon(enabled ? 'sound' : 'mute') + (enabled ? '静音' : '开启') + ' <kbd>M</kbd>'
    $('autoMusic').setAttribute('aria-pressed', String(auto))
    $('autoMusic').innerHTML = (auto ? icon('check') : '') + '跟随场景'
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
