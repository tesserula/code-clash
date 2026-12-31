// Render the actual sprites on an even grid for illustration and animation review.
import { chromium } from 'playwright-core'
import { mkdirSync } from 'node:fs'
import { buildGame } from './build.mjs'
import { build } from 'esbuild'
const out = process.env.OUT || '.cache'
mkdirSync(out, { recursive: true })
const browser = await chromium.launch({
  headless: true,
  ...(process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: 'chrome' }),
})
try {
  const html = await buildGame(true)
  const page = await browser.newPage({ locale: process.env.GAME_LANG || 'zh' })
  const js = (
    await build({
      stdin: {
        contents: `
 import { sprite,anchor,drawFighter,portrait } from './src/fighters.js'
 import { roster } from './src/roster.js'
 import { letters, box, surface } from './src/pixels.js'
 Object.assign(window,{sprite,anchor,drawFighter,portrait,roster,letters,box,surface})`,
        resolveDir: process.cwd(),
      },
      bundle: true,
      write: false,
    })
  ).outputFiles[0].text
  await page.route('http://localhost/', (r) => r.fulfill({ contentType: 'text/html', body: html }))
  await page.addInitScript(() => {
    window.requestAnimationFrame = () => 0
  })
  await page.goto('http://localhost/')
  await page.addScriptTag({ content: js })
  await page.evaluate(() => {
    game.sound.set(false)
    document.body.innerHTML = '<canvas id="atlas"></canvas>'
  })
  for (const pose of process.argv.slice(2).length ? process.argv.slice(2) : ['idle']) {
    const opts = {
      pose,
      frame: Number(process.env.FRAME || 0),
      flip: Number(process.env.DIR || 1),
      scale: Number(process.env.SCALE || 2),
    }
    const size = await page.evaluate(({ pose, frame, flip, scale }) => {
      const cv = document.getElementById('atlas')
      const cols = 6,
        w = pose === 'portrait' ? 98 : 164,
        h = pose === 'portrait' ? 80 : 125
      cv.width = w * cols
      cv.height = h * 4
      cv.style.width = cv.width * scale + 'px'
      cv.style.height = cv.height * scale + 'px'
      const c = cv.getContext('2d')
      c.imageSmoothingEnabled = false
      roster.forEach((a, i) => {
        c.save()
        c.translate((i % cols) * w, Math.floor(i / cols) * h)
        box(c, 0, 0, w, h, '#031917')
        box(c, 1, 1, w - 2, h - 2, '#15504b')
        if (pose === 'portrait') c.drawImage(portrait(a.id, flip), 9, 3)
        else {
          box(c, 4, h - 19, w - 8, 1, '#549879')
          drawFighter(c, a.id, pose, frame, w / 2, h - 19, 1, flip)
        }
        box(c, 1, h - 16, w - 2, 15, '#072725')
        letters(c, a.name, w / 2, h - 12, 1, a.color, 'center')
        c.restore()
      })
      return { width: cv.width * scale, height: cv.height * scale }
    }, opts)
    await page.setViewportSize(size)
    await page.waitForTimeout(150)
    await page.screenshot({ path: out + '/' + pose + '.png' })
  }
} finally {
  await browser.close()
}
