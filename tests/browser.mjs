import { chromium, webkit, firefox } from 'playwright-core'
import { buildGame } from '../tools/build.mjs'
import { pathToFileURL } from 'node:url'
import { resolve } from 'node:path'
import { existsSync } from 'node:fs'
import assert from 'node:assert/strict'

const html = await buildGame(true)
const errors = []
const url = pathToFileURL(resolve(process.env.GAME_PATH || 'index.html')).href
const engines = { chromium, webkit, firefox }
const launchOpts = (name) =>
  name === 'chromium'
    ? process.env.CHROME_PATH
      ? { executablePath: process.env.CHROME_PATH }
      : { channel: 'chrome' }
    : {}
function observe(page, label) {
  page.setDefaultTimeout(6000)
  page.on('pageerror', (e) => errors.push(label + ' ' + e.stack))
  page.on('console', (msg) => {
    if (msg.type() === 'error') errors.push(label + ' ' + msg.text().slice(0, 320))
  })
}
async function offline(browser, name) {
  const p = await browser.newPage({
    locale: 'zh-CN',
    viewport: { width: 1280, height: 720 },
    offline: true,
  })
  observe(p, name)
  const requests = []
  p.on('request', (r) => {
    if (r.url().startsWith('http')) requests.push(r.url())
  })
  await p.goto(url)
  await p.evaluate(() => document.fonts.ready)
  assert.ok(await p.evaluate(() => document.fonts.check('22px Pixel', '开始对战')))
  assert.equal(await p.locator('.face').count(), 8)
  await p.keyboard.press('b')
  await p.locator('.close').focus()
  await p.keyboard.press('Enter')
  assert.ok(await p.locator('#modal').isHidden())
  await p.locator('#sound').click()
  assert.equal(await p.locator('[data-song]').count(), 6)
  await p.locator('[data-song="3"]').click()
  assert.match(await p.locator('#playing').textContent(), /落日航线/)
  await p.locator('#autoMusic').click()
  await p.keyboard.press('Escape')
  await p.locator('#guide').click()
  assert.equal(await p.locator('#guideGrid button').count(), 24)
  await p.locator('button[aria-label="Bash"]').click()
  await p.keyboard.press('l')
  assert.equal(await p.locator('#profile').getAttribute('data-move'), 'skill')
  await p.locator('[data-preview="ex"]').click()
  assert.equal(await p.locator('#profile').getAttribute('data-move'), 'ex')
  await p.locator('.assign button').first().click()
  assert.match(await p.locator('.name').first().getAttribute('aria-label'), /Bash/)
  await p.keyboard.press('d')
  assert.match(await p.locator('.name').first().getAttribute('aria-label'), /Rust/)
  await p.keyboard.press('e')
  await p.locator('.face').first().click()
  assert.match(await p.locator('.name').first().getAttribute('aria-label'), /1P C$/)
  await p.locator('.selectHint.two').click()
  await p.locator('.face').nth(2).click()
  assert.match(await p.locator('.name').last().getAttribute('aria-label'), /JavaScript/)
  await p.keyboard.press('h')
  assert.match(await p.locator('.keyGuide').textContent(), /必杀技/)
  await p.keyboard.press('Escape')
  await p.locator('#mode').click()
  await p.locator('button[data-key="training"]').click()
  await p.locator('button[data-level="0"]').click()
  await p.locator('button[data-cmd="prev"]').click()
  assert.match(await p.locator('.locations').textContent(), /熔岩核心/)
  await p.locator('button[data-cmd="apply"]').click()
  assert.match(await p.locator('#start').textContent(), /开始训练/)
  await p.locator('#start').click()
  await p.keyboard.press('Enter')
  await p.keyboard.press('t')
  assert.match(await p.locator('#dummy').textContent(), /防御/)
  await p.keyboard.down('d')
  await p.waitForTimeout(125)
  await p.keyboard.up('d')
  await p.keyboard.press('l')
  await p.locator('#banner .call').first().waitFor({ state: 'visible' })
  await p.keyboard.press('Escape')
  assert.equal(await p.locator('#modal-title').textContent(), '已暂停')
  await p.locator('button[data-cmd="help"]').click()
  await p.locator('button.close').click()
  await p.locator('button[data-cmd="retry"]').click()
  await p.keyboard.press('Escape')
  await p.locator('button[data-cmd="menu"]').click()
  assert.ok(await p.locator('#select').isVisible())
  assert.deepEqual(requests, [])
  await p.close()
  console.log('✓ ' + name + ' offline • fonts, guide, menu, spell, training, keyboard, pause and restart')
}

async function debugPage(browser, options = {}) {
  const p = await browser.newPage({ locale: 'zh-CN', ...options })
  observe(p, 'interactive')
  await p.addInitScript(() => {
    let seed = 443232
    Math.random = () => (seed = (Math.imul(1664525, seed) + 1013904223) >>> 0) / 4294967296
    window.requestAnimationFrame = () => 0
    window.padList = []
    Object.defineProperty(navigator, 'getGamepads', { configurable: true, value: () => window.padList })
    window.step = (n = 1) => {
      for (let i = 0; i < n; i++) game.draw(game.last + 1000 / 60 + 0.00001)
    }
  })
  await p.route('http://localhost/', (r) => r.fulfill({ contentType: 'text/html', body: html }))
  await p.goto('http://localhost/')
  await p.evaluate(() => {
    step()
    return document.fonts.ready
  })
  return p
}

async function layout(browser, locale) {
  const p = await debugPage(browser, { locale })
  const sizes = [
    [320, 480],
    [320, 568],
    [375, 667],
    [390, 844],
    [430, 932],
    [480, 900],
    [768, 1024],
    [820, 820],
    [960, 880],
    [1024, 768],
    [1140, 800],
    [1280, 720],
    [1366, 768],
    [1440, 900],
    [1920, 1080],
    [2560, 1080],
    [568, 320],
    [667, 375],
    [844, 390],
    [960, 540],
  ]
  const faults = []
  for (const [w, h] of sizes) {
    await p.setViewportSize({ width: w, height: h })
    const check = await p.evaluate(() => {
      game.resize()
      step()
      const mistakes = []
      for (const node of document.querySelectorAll('#select button')) {
        const b = node.getBoundingClientRect()
        if (
          !b.width ||
          !b.height ||
          b.x < -0.5 ||
          b.y < -0.5 ||
          b.right > innerWidth + 0.5 ||
          b.bottom > innerHeight + 0.5
        )
          mistakes.push('bounds ' + (node.id || node.className))
        const top = document.elementFromPoint(b.x + b.width * 0.5, b.y + b.height * 0.5)
        if (!node.contains(top))
          mistakes.push('covered ' + (node.id || node.className) + ' by ' + (top?.id || top?.className))
      }
      const t = document.querySelector('#title canvas').getBoundingClientRect()
      const g = document.querySelector('#guide').getBoundingClientRect()
      if (t.top + 5 < g.bottom && t.left + t.width * 0.06 < g.right) mistakes.push('title vs guide')
      const p = document.querySelector('#picker').getBoundingClientRect()
      if (p.top < parseFloat(document.querySelector('#game').style.getPropertyValue('--ground')))
        mistakes.push('picker vs floor')
      return mistakes
    })
    if (check.length) faults.push([w, h, check])
  }
  await p.close()
  assert.deepEqual(faults, [])
  console.log('✓ responsive selection • ' + locale + ' • ' + sizes.length + ' viewport sizes')
}

async function guideLayout(browser, locale) {
  const p = await debugPage(browser, { locale })
  await p.keyboard.press('b')
  const sizes = [
    [320, 480],
    [320, 568],
    [390, 844],
    [660, 700],
    [568, 320],
    [667, 375],
    [844, 390],
    [960, 540],
    [1366, 768],
  ]
  for (const [width, height] of sizes) {
    await p.setViewportSize({ width, height })
    const mistakes = await p.evaluate(() => {
      game.resize()
      const modal = document.getElementById('modal')
      const faults = []
      for (const b of document.querySelectorAll('#guideGrid button')) {
        b.click()
        const name = b.getAttribute('aria-label')
        const image = document.querySelector('#profile canvas').getBoundingClientRect()
        const pick = document.querySelector('.assign').getBoundingClientRect()
        const title = document.querySelector('#profile h2').textContent
        if (image.width < 20 || image.height < 20 || title !== name) faults.push('profile ' + name)
        if (
          modal.scrollWidth > modal.clientWidth ||
          pick.bottom > modal.getBoundingClientRect().bottom + 0.5
        )
          faults.push('panel overflow ' + name)
      }
      game.zoomGuide(true, true)
      for (let i = 0; i < 24; i++) {
        game.guidePick(i, true)
        if (i % 2) game.study.play(i % 3 === 0)
        const box = (s) => document.querySelector(s).getBoundingClientRect()
        const image = box('#profile canvas'),
          info = box('#profile .bio'),
          moves = box('#profile .moves')
        if (
          image.width < 100 ||
          image.height < 60 ||
          image.right > modal.getBoundingClientRect().right + 0.5 ||
          box('.assign').bottom > modal.getBoundingClientRect().bottom + 0.5 ||
          (image.right > info.left + 1 && image.bottom > info.top + 1 && image.top < info.bottom - 1) ||
          (image.right > moves.left + 1 && image.bottom > moves.top + 1 && image.top < moves.bottom - 1)
        )
          faults.push('detail ' + i)
      }
      game.zoomGuide(false, true)
      return faults
    })
    assert.deepEqual(mistakes, [], width + 'x' + height + ' guide bounds ' + mistakes.join(', '))
  }
  await p.keyboard.press('ArrowRight')
  await p.keyboard.press('ArrowDown')
  await p.keyboard.press('2')
  assert.equal(await p.evaluate(() => game.selection.picks[1]), 6)
  await p.close()
  console.log(
    '✓ guide • ' + locale + ' • all 24 fighters, ' + sizes.length + ' screen sizes, both sides selectable',
  )
}

async function quickCombo(browser) {
  const p = await debugPage(browser, { reducedMotion: 'reduce' })
  await p.evaluate(() => {
    game.mode = 'versus'
    game.start()
    game.match.skipIntro()
    game.match.players[0].x = 210
    game.match.players[1].x = 270
  })
  assert.ok(await p.evaluate(() => game.battle.reduced.matches))
  await p.keyboard.press('j')
  await p.evaluate(() => step(5))
  assert.ok(await p.evaluate(() => game.match.freeze === 4))
  await p.keyboard.press('k')
  await p.evaluate(() => step(8))
  assert.equal(await p.evaluate(() => game.match.players[0].move.kind), 'heavy')
  await p.evaluate(() => step(20))
  assert.equal(await p.evaluate(() => game.match.stats[0].combo), 2)
  await p.close()
  console.log('✓ quick combo • tap during impact pause, reduced motion')
}

async function play(browser) {
  const p = await debugPage(browser, { viewport: { width: 1360, height: 820 } })
  const key = (code) => p.keyboard.press(code)
  const click = (sel) =>
    p
      .locator(sel)
      .first()
      .evaluate((el) => el.click())
  await key('Enter')
  await key('Enter')
  await p.evaluate(() => game.sound.ready)
  const audio = await p.evaluate(() => ({
    fx: game.sound.samples?.duration,
    score: game.sound.melody?.duration,
    state: game.sound.ctx?.state,
  }))
  assert.ok(Math.abs(audio.score - 48) < 0.06 && Math.abs(audio.fx - 14.4) < 0.06, JSON.stringify(audio))
  assert.equal(audio.state, 'running')
  await key('m')
  assert.equal(await p.evaluate(() => game.sound.enabled), false)
  await key('m')
  await p.keyboard.down('d')
  await p.evaluate(() => step(13))
  await p.keyboard.up('d')
  assert.ok(await p.evaluate(() => game.match.players[0].x > 150))
  await key('l')
  await p.evaluate(() => step(20))
  assert.ok(await p.evaluate(() => game.match.players[0].cool > 0))
  await key('Escape')
  const tick = await p.evaluate(() => game.match.frame)
  await p.evaluate(() => step(50))
  assert.equal(await p.evaluate(() => game.match.frame), tick)
  await key('Escape')
  await p.evaluate(() => step(15))
  assert.equal(await p.evaluate(() => game.match.frame), tick + 15)
  await p.evaluate(() => window.dispatchEvent(new Event('blur')))
  assert.equal(await p.evaluate(() => game.panel), 'pause')
  await click('[data-cmd=menu]')
  await key('v')
  await click('[data-key=versus]')
  await click('[data-cmd=apply]')
  await key('Enter')
  await key('Enter')
  await p.keyboard.down('ArrowLeft')
  await p.keyboard.down('d')
  await p.evaluate(() => step(32))
  await p.keyboard.up('ArrowLeft')
  await p.keyboard.up('d')
  await key('1')
  await p.evaluate(() => step(18))
  assert.ok(await p.evaluate(() => game.match.players[0].hp < game.match.players[0].max))
  const duel = await p.evaluate(() => {
    // Feed only controller inputs; damage and round outcomes use the real simulation.
    const g = game
    let ticks = 0
    while (g.panel !== 'result' && ticks++ < 4000) {
      const [a, b] = g.match.players
      const d = Math.abs(a.x - b.x),
        mask = d > 76 ? (a.x < b.x ? 2 : 1) : 16
      g.input.pad[0] = 0
      g.input.taps[0] = ticks % 5 === 0 ? mask : 0
      if (d > 76) g.input.taps[0] = mask
      step()
    }
    return [g.panel, g.match.winner, g.match.round, g.match.wins, g.match.stats[0].damage]
  })
  assert.deepEqual(duel.slice(0, 4), ['result', 0, 2, [2, 0]], 'versus: ' + JSON.stringify(duel))
  await key('Enter')
  assert.equal(await p.evaluate(() => game.match.round), 1)
  await key('Escape')
  await click('[data-cmd=menu]')
  await key('v')
  await click('[data-key=arcade]')
  await click('[data-level="0"]')
  await click('[data-cmd=apply]')
  await key('Enter')
  const arcade = await p.evaluate(() => {
    const g = game,
      cleared = [],
      retries = []
    for (let i = 0; i < 16; i++) {
      let ticks = 0
      while (!g.panel && ticks++ < 5000) {
        const [a, b] = g.match.players
        const d = Math.abs(a.x - b.x)
        let cmd = a.meter >= 100 ? 128 : a.cool === 0 ? 64 : d > 76 ? (a.x < b.x ? 2 : 1) : 16
        g.input.taps[0] = cmd >= 16 && ticks % 6 ? 0 : cmd
        step()
      }
      if (g.panel !== 'result') throw Error('no result ' + g.panel)
      if (g.match.winner === 0) cleared.push([g.stageIndex, g.match.stage, g.match.picks[1]])
      else retries.push(g.stageIndex)
      if (cleared.length === 5) break
      document.querySelector('[data-cmd="next"]').click()
    }
    return { cleared, retries, title: document.querySelector('#modal-title')?.textContent }
  })
  assert.deepEqual(
    arcade.cleared.map((a) => a[1]),
    [0, 1, 2, 3, 4],
    JSON.stringify(arcade),
  )
  assert.equal(arcade.title, '闯关成功')
  assert.equal(new Set(arcade.cleared.map((a) => a[2])).size, 5)
  await key('Escape')
  const gamepad = await p.evaluate(() => {
    const btns = Array.from({ length: 16 }, () => ({ pressed: false }))
    padList.push({ buttons: btns, axes: [0, 0] })
    const press = (id, frames = 5) => {
      btns[id].pressed = true
      step(frames)
      btns[id].pressed = false
      step(2)
    }
    press(8)
    press(5)
    press(2)
    const preview = game.study?.match && document.querySelector('#modal.detail #profile')?.dataset.move
    press(3)
    const finisher = document.querySelector('#profile')?.dataset.move
    press(1)
    press(15)
    const hero = game.selection.picks[0]
    press(9, 12)
    const state = [!!game.match, game.panel]
    press(9, 8)
    const paused = game.panel
    press(0, 18)
    return { hero, state, paused, continued: !game.panel, preview, finisher }
  })
  assert.deepEqual(gamepad, {
    hero: 1,
    state: [true, null],
    paused: 'pause',
    continued: true,
    preview: 'skill',
    finisher: 'ex',
  })
  await p.close()
  console.log('✓ HTML app • Web Audio, pause, versus, rematch, arcade, gamepad. Arcade run', arcade.cleared)
}

async function touch(browser) {
  const p = await debugPage(browser, {
    viewport: { width: 390, height: 844 },
    isMobile: true,
    hasTouch: true,
  })
  const client = await p.context().newCDPSession(p)
  async function tap(...ids) {
    let n = 0
    const points = []
    for (const id of ids) {
      const r = await p.locator('#' + id).boundingBox()
      assert.ok(r, 'visible ' + id)
      points.push({ x: r.x + r.width * 0.5, y: r.y + r.height * 0.5, id: n++ })
    }
    await client.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: points })
    await p.evaluate(() => step(2))
    await client.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] })
  }
  await tap('guide')
  await tap('zoomGuide')
  const display = await p.locator('#profile canvas').boundingBox()
  for (const [type, x] of [
    ['touchStart', 0.78],
    ['touchMove', 0.25],
    ['touchEnd', 0],
  ]) {
    const touchPoints = x
      ? [{ x: display.x + display.width * x, y: display.y + display.height / 2, id: 1 }]
      : []
    await client.send('Input.dispatchTouchEvent', { type, touchPoints })
  }
  await p.evaluate(() => step(4))
  assert.equal(await p.evaluate(() => game.guideIndex), 1)
  await p.keyboard.press('Escape')
  await tap('start')
  await p.evaluate(() => step(102))
  assert.equal(await p.evaluate(() => game.match.phase), 'fight')
  await tap('p0right', 'p0jump')
  assert.ok(await p.evaluate(() => game.match.players[0].y > 0 && game.match.players[0].x > 124))
  await tap('p0skill')
  await p.evaluate(() => step(20))
  assert.ok(await p.evaluate(() => game.match.players[0].cool > 0))
  await p.setViewportSize({ width: 844, height: 390 })
  await p.evaluate(() => {
    game.resize()
    step(12)
  })
  await tap('pause')
  assert.equal(await p.evaluate(() => game.panel), 'pause')
  await p.evaluate(() => {
    game.goMenu()
    game.mode = 'versus'
    game.start()
    step(102)
  })
  await tap('p0right', 'p1left')
  assert.ok(await p.evaluate(() => game.match.players[0].x > 124 && game.match.players[1].x < 356))
  await p.close()
  console.log('✓ multi-touch • jump + direction, attack, rotate, two-player controls')
}

for (const name of (process.env.ENGINES || 'chromium,firefox,webkit').split(',')) {
  const engine = engines[name]
  if (name !== 'chromium' && !existsSync(engine.executablePath())) {
    console.log('Skipped optional engine ' + name)
    continue
  }
  const browser = await engine.launch({ ...launchOpts(name), headless: true })
  try {
    await offline(browser, name)
    if (name === 'chromium') {
      for (const locale of ['en-US', 'zh-CN']) {
        await layout(browser, locale)
        await guideLayout(browser, locale)
      }
      await showcase(browser)
      await audioTest(browser)
      await parallax(browser)
      await quickCombo(browser)
      await play(browser)
      await touch(browser)
    }
  } finally {
    await browser.close()
    if (errors.length) console.log(errors.slice(0, 10))
  }
}
assert.deepEqual(errors, [])
console.log('Browser checks passed.')

async function showcase(browser) {
  const page = await debugPage(browser)
  await page.keyboard.press('b')
  const { misses, changed } = await page.evaluate(() => {
    const misses = [],
      original = game.selection.picks.join(',')
    game.sound.set(false)
    for (let i = 0; i < 24; i++) {
      game.guidePick(i)
      for (const ex of [false, true]) {
        const study = game.study
        study.play(ex)
        const m = study.match
        for (let j = 0; j < 80 && study.match; j++) study.update(2 / 60)
        if (!m.stats[0].hits || study.match || study.canvas.parentNode.dataset.move) misses.push([i, ex])
      }
    }
    return { misses, changed: original !== game.selection.picks.join(',') || !!game.match }
  })
  assert.deepEqual(misses, [])
  assert.equal(changed, false)
  await page.keyboard.press('z')
  await page.keyboard.press('i')
  await page.keyboard.press('ArrowRight')
  assert.equal(await page.evaluate(() => game.guideIndex), 0)
  await page.locator('[data-browse="-1"]').evaluate((b) => b.click())
  assert.equal(await page.evaluate(() => game.guideIndex), 23)
  await page.keyboard.press('Escape')
  assert.equal(await page.evaluate(() => game.study), null)
  await page.close()
  console.log('✓ field guide • 48 live skill previews hit, reset, and leave selections unchanged')
}

async function audioTest(browser) {
  const p = await debugPage(browser, { viewport: { width: 1280, height: 720 } })
  const key = (k) => p.keyboard.press(k)
  const click = (s) =>
    p
      .locator(s)
      .first()
      .evaluate((b) => b.click())
  await key('n')
  const playing = async (index) => {
    const res = await p.evaluate(async () => {
      const s = game.sound
      await s.ready
      return [
        s.current,
        s.playing,
        s.bg.loop,
        s.melody.duration,
        s.banks.map((b) => b.duration),
        s.ctx.state,
        s.failed || false,
        s.cache.size,
      ]
    })
    assert.deepEqual(res.slice(0, 3), [index, index, true])
    assert.ok(Math.abs(res[3] - [32, 48, 40, 40, 40, 40][index]) < 0.07)
    assert.ok(res[4].every((x) => Math.abs(x - 14.4) < 0.07))
    assert.equal(res[5], 'running')
    assert.equal(res[6], false)
    assert.ok(res[7] <= 2)
  }
  await playing(0)
  for (const [width, height] of [
    [320, 480],
    [390, 844],
    [568, 320],
    [844, 390],
    [768, 1024],
    [1280, 720],
  ]) {
    await p.setViewportSize({ width, height })
    const ok = await p.evaluate(() => {
      game.resize()
      const m = document.getElementById('modal')
      return m.scrollWidth <= m.clientWidth + 1 && m.scrollHeight <= m.clientHeight + 1
    })
    assert.ok(ok, 'mixer bounds ' + [width, height])
  }
  await p.evaluate(() => {
    const g = game.sound,
      samples = g.ctx.createAnalyser()
    g.master.connect(samples)
    window.meter = samples
  })
  await p.waitForTimeout(150)
  const audible = () =>
    p.evaluate(() => {
      const samples = new Float32Array(meter.fftSize)
      meter.getFloatTimeDomainData(samples)
      return Math.max(...samples.map(Math.abs))
    })
  assert.ok((await audible()) > 0.002)
  await key('m')
  await p.waitForTimeout(200)
  assert.ok((await audible()) < 0.001)
  await key('m')
  for (let i = 1; i < 6; i++) {
    await click('[data-song="' + i + '"]')
    await playing(i)
  }
  await p.evaluate(() => {
    for (const k of [1, 3, 4, 0, 2, 5]) game.configure({ track: k })
  })
  await playing(5)
  await p.waitForTimeout(290)
  await playing(5)
  await p.locator('#mix-music').focus()
  await key('ArrowLeft')
  await key('ArrowLeft')
  await p.locator('#mix-effects').focus()
  await key('Home')
  assert.deepEqual(await p.evaluate(() => game.sound.mix), { music: 70, effects: 0, track: 5 })
  await p.reload()
  await key('n')
  await playing(5)
  assert.deepEqual(await p.evaluate(() => game.sound.mix), { music: 70, effects: 0, track: 5 })
  await click('[data-cmd=reset]')
  await playing(0)
  await key('Escape')
  await p.evaluate(() => {
    game.mode = 'versus'
    game.stage = 2
    game.start()
  })
  await playing(3)
  await key('n')
  const paused = await p.evaluate(() => {
    const frame = game.match.frame
    step(40)
    return [game.panel, frame === game.match.frame]
  })
  assert.deepEqual(paused, ['mixer', true])
  await click('[data-song="1"]')
  await playing(1)
  await key('Escape')
  assert.deepEqual(await p.evaluate(() => [game.panel, game.sound.paused]), ['pause', true])
  await key('Escape')
  await p.evaluate(() => step(5))
  assert.deepEqual(await p.evaluate(() => [game.panel, game.sound.paused]), [null, false])
  await playing(1)
  await key('n')
  await click('#autoMusic')
  await playing(3)
  await p.evaluate(() => game.goMenu())
  await playing(0)
  await p.close()
  console.log('✓ sound • audible output, mute, 6 loops, automatic changes, race, settings, 6 screen sizes')
}

async function parallax(browser) {
  const page = await debugPage(browser)
  const issues = await page.evaluate(() => {
    game.mode = 'versus'
    game.sound.set(false)
    game.start()
    const g = game,
      view = g.battle,
      match = g.match,
      c = g.ctx
    const { W, H } = view.layout
    match.skipIntro()
    view.advance(match)
    const failed = []
    for (let i = 0; i < 5; i++) {
      match.stage = i
      let previous
      for (const [left, right, height] of [
        [47, 123, 0],
        [344, 428, 0],
        [32, 448, 0],
        [170, 280, 88],
      ]) {
        match.players[0].x = left
        match.players[1].x = right
        match.players[0].y = height
        for (let j = 0; j < 80; j++) view.advance(match)
        c.fillStyle = '#ffff00'
        c.fillRect(0, 0, W, H)
        view.draw(c, match, 5)
        const pixels = c.getImageData(0, 0, W, H).data
        let empty = 0
        for (let j = 0; j < pixels.length; j += 4)
          if (pixels[j] === 255 && pixels[j + 1] === 255 && pixels[j + 2] === 0) empty++
        if (empty > 8) failed.push({ stage: i, empty })
        if (view.land.stack.layers.length < 6) failed.push([i, 'layers'])
        view.land.draw(c, 5, view.layout.ground, i, false, { pan: view.pan })
        const middle = c.getImageData(W / 3, H / 3, W / 3, H / 3).data
        if (left === 344 && middle.every((v, k) => v === previous[k])) failed.push([i, 'no motion'])
        previous = middle
      }
    }
    return failed
  })
  assert.deepEqual(issues, [])
  await page.close()
  console.log('✓ five stages • tracking, stage coverage at both corners, full distance and a jump')
}
