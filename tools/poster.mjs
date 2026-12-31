// Print a full-body roster from the game's own 24 animated profile canvases.
import { chromium } from 'playwright-core'
import { buildGame } from './build.mjs'
import { language, setLanguage, t } from '../src/i18n.js'
import { tracks } from '../src/cues.js'
import { stageNames } from '../src/stages.js'
import { mkdirSync, writeFileSync } from 'node:fs'
const html = await buildGame(true)
setLanguage(process.env.GAME_LANG || 'zh')
const out = process.env.OUT || (language === 'zh' ? 'preview' : 'preview/en')
mkdirSync(out, { recursive: true })
const browser = await chromium.launch({
  headless: true,
  ...(process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: 'chrome' }),
})
try {
  const p = await browser.newPage({ locale: language, viewport: { width: 1440, height: 900 } })
  await p.route('http://localhost/', (r) => r.fulfill({ body: html, contentType: 'text/html' }))
  await p.addInitScript(() => {
    window.requestAnimationFrame = () => 0
  })
  await p.goto('http://localhost/')
  await p.evaluate(() => {
    game.sound.set(false)
    game.guide()
    return document.fonts.ready
  })
  const png = await p.evaluate((zh) => {
    const page = document.createElement('canvas')
    const cols = 6,
      rows = 4,
      width = 216,
      height = 161,
      gap = 10,
      margin = 24,
      top = 100
    const W = cols * width + (cols - 1) * gap + 2 * margin,
      H = top + rows * height + (rows - 1) * gap + 28
    page.width = W * 2
    page.height = H * 2
    const c = page.getContext('2d', { alpha: false })
    c.imageSmoothingEnabled = false
    c.scale(2, 2)
    const tile = (x, y, w, h, fill) => {
      c.fillStyle = fill
      c.fillRect(x, y, w, h)
    }
    const panel = (x, y, w, h, fill) => {
      tile(x + 4, y, w - 8, h, fill)
      tile(x, y + 4, w, h - 8, fill)
      tile(x + 2, y + 2, w - 4, h - 4, fill)
    }
    const text = (str, x, y, size, color, align = 'left') => {
      c.fillStyle = color
      c.textAlign = align
      c.font = size + 'px Pixel,monospace'
      c.textBaseline = 'middle'
      c.fillText(str, x, y)
    }
    const light = '#fbffde',
      accent = '#caff39',
      ink = '#001b19'
    const layer = document.createElement('canvas')
    layer.width = W
    layer.height = H
    game.land.draw(layer.getContext('2d'), 3.14, H - 17, 0, false)
    c.drawImage(layer, 0, 0)
    tile(0, 0, W, top - 7, '#001d1888')
    const logo = document.querySelector('#title canvas')
    const length = 327
    c.drawImage(logo, margin - 10, 18, length, Math.round((length * logo.height) / logo.width))
    tile(362, 24, 2, 46, '#329479')
    const guideTitle = zh ? '语言斗士图鉴' : 'Fighter Guide'
    text(guideTitle, 386, 49, 36, '#097042')
    text(guideTitle, 386, 46, 36, light)
    for (let i = 0; i < 7; i++) {
      for (let y = 0; y < 14; y++)
        tile(637 + i * 12 + Math.floor((14 - y) / 2), 40 + y, 6, 1, i % 2 ? '#64c63c' : '#319252')
    }
    panel(W - margin - 201, 26, 201, 42, accent)
    panel(W - margin - 199, 28, 197, 38, '#03231e')
    text(zh ? '24 位斗士' : '24 FIGHTERS', W - margin - 101, 46, 24, light, 'center')
    for (let i = 0; i < 24; i++) {
      game.guidePick(i)
      const s = game.study
      s.clock = [18, 11, 14, 7, 35, 9, 12, 19, 30, 14, 11, 12, 10, 8, 5, 19, 4, 8, 12, 12, 19, 24, 8, 20][i]
      s.render()
      const f = s.ref,
        x = margin + (i % cols) * (width + gap),
        y = top + Math.floor(i / cols) * (height + gap)
      panel(x - 3, y - 3, width + 6, height + 6, '#000e16')
      panel(x - 1, y - 1, width + 2, height + 2, f.color)
      tile(x, y, width, height, ink)
      c.drawImage(s.canvas, x, y)
      tile(x, y + 122, width, 1, f.color + '9e')
      tile(x, y + 123, width, 38, '#031e21')
      tile(x, y + 123, width, 38, f.color + '0c')
      for (let j = 0; j < 4; j++) tile(x + 4 + j * 3, y + 126, 2, 2, f.color)
      text(f.name, x + 10, y + 142, zh ? 18 : 16, f.color)
      text(f.title, x + width - 9, y + 135, 12, light, 'right')
      text(f.move, x + width - 9, y + 150, 12, '#add1c5', 'right')
    }
    return page.toDataURL('image/png')
  }, language === 'zh')
  writeFileSync(out + '/roster.png', Buffer.from(png.split(',')[1], 'base64'))
  const stages = await p.evaluate(
    ({ names, titles, zh }) => {
      const board = document.createElement('canvas')
      const col = ['#bcfa37', '#ff70cf', '#ffad61', '#69f9ff', '#ff7740']
      const W = 704,
        H = 1066
      board.width = W * 2
      board.height = H * 2
      const c = board.getContext('2d', { alpha: false })
      c.scale(2, 2)
      c.imageSmoothingEnabled = false
      c.fillStyle = '#001418'
      c.fillRect(0, 0, W, H)
      function title(str, x, y, size, color) {
        c.font = size + 'px Pixel'
        c.fillStyle = color
        c.textBaseline = 'middle'
        c.fillText(str, x, y)
      }
      const logo = document.querySelector('#title canvas')
      c.drawImage(logo, 13, 10, 212, (212 * logo.height) / logo.width)
      title(zh ? '场地与配乐' : 'Stages & Music', zh ? 552 : 512, 32, 24, '#f7ffd9')
      const scene = document.createElement('canvas')
      scene.width = 506
      scene.height = 186
      const ctx = scene.getContext('2d')
      ctx.imageSmoothingEnabled = false
      for (let i = 0; i < 5; i++) {
        const y = 66 + i * 197
        const g = c.createLinearGradient(20, 0, 181, 0)
        g.addColorStop(0, col[i] + '1e')
        g.addColorStop(1, '#002121')
        c.fillStyle = g
        c.fillRect(20, y, 664, 186)
        c.fillStyle = col[i]
        c.fillRect(18, y, 3, 186)
        title(zh ? '第 0' + (i + 1) + ' 关' : 'STAGE 0' + (i + 1), 37, y + 32, 12, col[i])
        title(names[i], 36, y + 62, zh ? 24 : 17, '#fbffee')
        c.fillStyle = col[i] + '4f'
        c.fillRect(37, y + 94, 116, 1)
        title('BGM', 37, y + 118, 12, '#b5c6c2')
        for (let k = 0; k < 8; k++) {
          const h = 3 + ((k * 31 + i * 5) % 11)
          c.fillStyle = col[i]
          c.fillRect(78 + 5 * k, y + 123 - h, 3, h)
        }
        title(titles[i], 37, y + 143, zh ? 18 : 16, col[i])
        const t = [1.86, 6.3, 3.8, 1.33, 3.69][i]
        game.land.draw(ctx, t, 163, i, false, {})
        game.land.foreground(ctx, t, {})
        c.drawImage(scene, 178, y)
      }
      return board.toDataURL()
    },
    {
      names: stageNames.map((key) => t(key)),
      titles: tracks.slice(1).map((track) => t(track[1])),
      zh: language === 'zh',
    },
  )
  writeFileSync(out + '/arenas.png', Buffer.from(stages.split(',')[1], 'base64'))
  console.log('Rendered 24 profiles and 5 arenas to ' + out)
} finally {
  await browser.close()
}
