import { chromium } from 'playwright-core'
import { resolve } from 'node:path'
const browser = await chromium.launch({ channel: 'chrome', headless: true })
try {
  const page = await browser.newPage({ locale: process.env.GAME_LANG || 'zh' })
  page.on('pageerror', (err) => console.error(err))
  page.on('console', (msg) => {
    if (msg.type() === 'error') console.error(msg.text())
  })
  await page.goto(process.env.GAME_URL || 'file://' + resolve('index.html'))
  await page.evaluate(() => document.fonts.ready)
  if (process.env.KEYS) for (const key of process.env.KEYS.split(',')) await page.keyboard.press(key)
  for (let size of process.argv.slice(2)) {
    const [width, height] = size.split('x').map(Number)
    await page.setViewportSize({ width, height })
    await page.waitForTimeout(+(process.env.WAIT || 250))
    await page.screenshot({ path: (process.env.OUT || '.cache/') + size + '.png' })
  }
} finally {
  await browser.close()
}
