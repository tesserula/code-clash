import { chromium } from 'playwright-core'
import { mkdirSync } from 'node:fs'
import { buildGame } from './build.mjs'
const browser = await chromium.launch({ channel: 'chrome', headless: true })
const html = await buildGame(true)
const out = process.env.OUT || '.cache/gallery'
mkdirSync(out, { recursive: true })
try {
  const page = await browser.newPage({
    locale: process.env.GAME_LANG || 'zh',
    viewport: { width: 1440, height: 900 },
  })
  page.on('pageerror', (e) => console.error(e))
  await page.route('http://localhost/', (r) => r.fulfill({ contentType: 'text/html', body: html }))
  await page.addInitScript(() => {
    window.requestAnimationFrame = (f) => 0
  })
  await page.goto('http://localhost/')
  await page.evaluate(() => {
    window.game.sound.set(false)
    window.game.time = 0.45
    window.game.draw(0)
  })
  await page.evaluate(() => document.fonts.ready)
  async function snap(name, w = 1440, h = 900) {
    await page.setViewportSize({ width: w, height: h })
    await page.waitForTimeout(40)
    await page.evaluate(() => {
      const g = window.game
      g.resize()
      g.draw(0)
      document.querySelectorAll('.call').forEach((n) => (n.style.transition = 'none'))
    })
    await page.waitForTimeout(10)
    await page.screenshot({ path: out + '/' + name + '.png' })
  }
  const job = process.argv[2] || 'all'
  if (['all', 'menu'].includes(job)) {
    await snap('home')
    await page.evaluate(() => game.selection.turn(1))
    await snap('p2')
    await page.evaluate(() => {
      game.selection.turn(1)
      game.selection.pick(0, 21)
      game.selection.pick(1, 23)
      game.time = 2.3
    })
    await snap('p3')
    await page.evaluate(() => {
      game.selection.pick(1, 7)
      game.selection.pick(0, 0)
      game.time = 4.1
      game.showModes()
    })
    await snap('mode')
    await page.evaluate(() => {
      game.back()
      game.help()
    })
    await snap('help')
    await snap('help-small', 390, 844)
    await page.evaluate(() => game.back())
  }
  await page.evaluate(() => {
    window.step = (n, a = 0, b = 0) => {
      const g = game
      for (let i = 0; i < n; i++) {
        g.match.tick(a, b)
        g.battle.advance(g.match)
        g.time += 1 / 60
      }
      g.battle.draw(g.ctx, g.match, g.time)
    }
    window.setFight = (ids = [0, 7], x = 130, y = 350, touch = false, mode = 'training') => {
      game.mode = mode
      game.selection.picks = ids
      game.input.touching = touch
      game.start()
      game.match.skipIntro()
      const [a, b] = game.match.players
      a.x = x
      b.x = y
      step(45)
    }
    setFight()
  })
  if (['all', 'action'].includes(job)) {
    await page.evaluate(() => {
      game.match.players[1].x = 215
      step(11, 32)
      step(4)
    })
    await snap('punch')
    await page.evaluate(() => {
      setFight([0, 7], 114, 337)
      step(29, 64)
    })
    await snap('wheel')
    await page.evaluate(() => {
      step(15)
    })
    await snap('wheelhit')
    await page.evaluate(() => {
      setFight([0, 7], 111, 296, '', 'versus')
      step(17, 0, 64)
      step(5)
    })
    await snap('kick')
    await page.evaluate(() => {
      setFight([0, 7], 111, 296, '', 'versus')
      game.match.players[1].meter = 100
      step(8, 0, 128)
    })
    await snap('super')
    await page.evaluate(() => {
      setFight([0, 7], 111, 296, '', 'versus')
      game.match.players[0].hp = 5
      step(74, 0, 64)
    })
    await snap('ko')
    await page.evaluate(() => game.pause())
    await snap('pause')
    await page.evaluate(() => {
      game.resume()
      step(104)
      game.match.players[1].hp = 0
      game.match.skipIntro()
      step(74)
    })
    await snap('next')
  }
  if (['all', 'mobile'].includes(job)) {
    await page.setViewportSize({ width: 390, height: 844 })
    await page.evaluate(() => {
      game.resize()
      setFight([0, 7], 32, 120, true, 'cpu')
    })
    await snap('touch', 390, 844)
    await snap('touch-land', 844, 390)
    await page.evaluate(() => {
      setFight([4, 10], 102, 314, true, 'versus')
    })
    await snap('dual', 390, 844)
    await snap('dual-land', 844, 390)
  }
  if (['all', 'stages'].includes(job)) {
    await page.setViewportSize({ width: 1200, height: 750 })
    for (let i = 0; i < 5; i++) {
      await page.evaluate((n) => {
        game.resize()
        setFight(
          [
            [0, 7],
            [2, 6],
            [4, 14],
            [18, 3],
            [22, 15],
          ][n],
          123,
          357,
          false,
          'versus',
        )
        game.match.stage = n
      }, i)
      await snap('map-' + i, 1200, 750)
    }
  }
  if (['all', 'roster'].includes(job)) {
    for (let i = 0; i < 24; i++) {
      await page.evaluate((n) => {
        setFight([n, (n + 1) % 24], 117, 286, false, 'versus')
        step(
          [23, 30, 39, 33, 16, 15, 26, 17, 23, 31, 15, 16, 30, 28, 22, 19, 24, 25, 25, 27, 30, 29, 36, 25][
            n
          ],
          64,
        )
      }, i)
      await snap('skill-' + i, 960, 540)
    }
  }
} finally {
  await browser.close()
}
