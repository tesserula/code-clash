// Run the same checks against a subdirectory build or a real Pages deployment.
import assert from 'node:assert/strict'
import { chromium } from 'playwright-core'
import { readFile } from 'node:fs/promises'
import { createServer } from 'node:http'
import { once } from 'node:events'

async function serve() {
  const types = { html: 'text/html; charset=utf-8', woff2: 'font/woff2', mp3: 'audio/mpeg' }
  const server = createServer(async (req, res) => {
    const path = new URL(req.url, 'http://localhost').pathname
    const file =
      path === '/code-clash/'
        ? 'index.html'
        : path.match(/^\/code-clash\/(assets\/[\w-]+\.(?:mp3|woff2))$/)?.[1]
    try {
      if (!file) throw new Error('Unexpected path')
      const data = await readFile(new URL('../dist/' + file, import.meta.url))
      res.writeHead(200, { 'Content-Type': types[file.split('.').at(-1)] })
      res.end(data)
    } catch {
      res.writeHead(404).end()
    }
  })
  server.listen(0, '127.0.0.1')
  await once(server, 'listening')
  return server
}

const browser = await chromium.launch({
  headless: true,
  ...(process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: 'chrome' }),
})
const server = process.env.PAGES_URL ? null : await serve()
const base = process.env.PAGES_URL || 'http://127.0.0.1:' + server.address().port + '/code-clash/'
const errors = []
try {
  const p = await browser.newPage({ locale: 'en-US', viewport: { width: 1280, height: 720 } })
  p.setDefaultTimeout(30000)
  p.on('pageerror', (e) => errors.push(e.message))
  const audio = new Set()
  p.on('response', (r) => {
    if (r.status() >= 400) errors.push(r.status() + ' ' + r.url())
    if (r.url().endsWith('.mp3')) audio.add(r.url())
  })
  // Observe decoded sources in the production build without exposing game internals.
  await p.addInitScript(() => {
    window.played = []
    const start = AudioBufferSourceNode.prototype.start
    AudioBufferSourceNode.prototype.start = function (...args) {
      const result = start.apply(this, args)
      window.played.push({ loop: this.loop, duration: Math.round(this.buffer.duration) })
      return result
    }
  })
  const open = async (suffix = '') => {
    const response = await p.goto(base + suffix, { waitUntil: 'domcontentloaded' })
    assert.equal(response.status(), 200)
    await p.locator('#portraits .face').first().waitFor({ state: 'visible' })
    await p.evaluate(() => document.fonts.ready)
  }
  const lang = () => p.locator('html').getAttribute('lang')
  const click = (s) => p.locator(s).click()
  const content = (s) => p.locator(s).textContent()
  await open()
  assert.equal(await lang(), 'en')
  assert.equal(await p.title(), 'Code Clash')
  assert.equal(audio.size, 0, 'no music files before interaction')
  assert.equal(await p.locator('.face').count(), 8)
  assert.equal(await p.evaluate(() => typeof window.game?.start), 'undefined')
  await click('#guide')
  assert.equal(await p.locator('#guideGrid button').count(), 24)
  assert.match(await content('#profile'), /Ownership Wheel/)
  await click('[data-index="23"]')
  assert.match(await content('#profile'), /Command Beam/)
  await click('#zoomGuide')
  await click('[data-preview="ex"]')
  assert.equal(await p.locator('#profile').getAttribute('data-move'), 'ex')
  await click('#modal .close')
  await click('#sound')
  assert.equal(await p.locator('[data-song]').count(), 6)
  await p.waitForFunction(() => window.played.some((s) => s.loop && s.duration === 32))
  for (let i = 1; i < 6; i++) {
    await click('[data-song="' + i + '"]')
    await p.waitForFunction((n) => window.played.filter((s) => s.loop).length === n, i + 1)
  }
  assert.equal(audio.size, 8)
  assert.ok([...audio].every((url) => url.startsWith(base + 'assets/')))
  await click('#autoMusic')
  await click('.mixFoot .primary')
  await click('#language')
  assert.equal(await lang(), 'zh-CN')
  await open()
  assert.equal(await lang(), 'zh-CN', 'manual preference survives a new visit')
  assert.equal(await content('#start'), '开始对战')
  await open('?lang=en')
  assert.equal(await lang(), 'en', 'explicit language overrides storage')
  await click('#mode')
  await click('[data-key="training"]')
  await click('[data-cmd="prev"]')
  assert.match(await content('.locations'), /Magma Core/)
  await click('[data-cmd="apply"]')
  await click('#start')
  await p.keyboard.press('Enter')
  await p.keyboard.press('l')
  await p.locator('#banner .call').first().waitFor({ state: 'visible' })
  assert.match(await content('#banner'), /Ownership Wheel/)
  await p.keyboard.press('Escape')
  assert.equal(await content('#modal-title'), 'Paused')
  await click('[data-cmd="language"]')
  assert.equal(await lang(), 'zh-CN')
  assert.equal(new URL(p.url()).searchParams.get('lang'), 'zh')
  assert.equal(await content('#modal-title'), '已暂停')
  assert.match(await content('#battle-hints'), /所有权飞轮/)
  await click('[data-cmd="resume"]')
  await click('#dummy')
  assert.match(await content('#dummy'), /防御/)
  await p.waitForFunction(
    () => window.played.some((s) => s.loop && s.duration === 40) && window.played.some((s) => !s.loop),
  )
  await p.setViewportSize({ width: 375, height: 667 })
  await open('?lang=zh')
  assert.equal(await lang(), 'zh-CN')
  await p.keyboard.press('g')
  assert.equal(await lang(), 'en')
  assert.equal(new URL(p.url()).searchParams.get('lang'), 'en')
  await click('#help')
  assert.match(await content('#modal'), /Lunar Kick/)
  await click('#modal .close')
  await open('?lang=zh-CN')
  assert.equal(await lang(), 'zh-CN')
  await click('#start')
  await p.keyboard.press('Enter')
  await p.keyboard.press('l')
  await p.locator('#banner .call').first().waitFor({ state: 'visible' })
  assert.match(await content('#banner'), /所有权飞轮/)
  assert.deepEqual(errors, [])
  console.log(
    '✓',
    base,
    '• bilingual production game, links, persisted settings, attacks, pause, guides, all 8 audio assets',
  )
} finally {
  await browser.close()
  server?.close()
}
