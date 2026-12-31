// Capture the game's real renderer and fixed-step simulation. The two pads use
// pre-recorded inputs. Scene cuts are cued on the simulation clock.
import { chromium } from 'playwright-core'
import { buildGame } from './build.mjs'
import { mkdirSync, writeFileSync, renameSync } from 'node:fs'
import { spawn, spawnSync } from 'node:child_process'
import { once } from 'node:events'
import { sequences } from './demo-inputs.mjs'
import { replayAudio } from './audio-export.mjs'
import assert from 'node:assert/strict'
const width = 1280,
  height = 720,
  fps = 60,
  ticks = 2760
const seconds = ticks / 60
const lang = process.env.GAME_LANG === 'en' ? 'en' : 'zh'
const out = process.env.OUT || (lang === 'zh' ? 'preview' : 'preview/en'),
  tmp = process.env.RECORD_TMP || '.cache'
for (const d of [out, tmp]) mkdirSync(d, { recursive: true })
const html = await buildGame(true)
const browser = await chromium.launch({
  headless: true,
  ...(process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: 'chrome' }),
})
const soundOnly = !!process.env.AUDIO_ONLY
const stills = process.argv.includes('--stills')
const video =
  soundOnly || stills
    ? null
    : spawn(
        'ffmpeg',
        [
          '-hide_banner',
          '-loglevel',
          'error',
          '-y',
          '-f',
          'image2pipe',
          '-vcodec',
          'png',
          '-framerate',
          String(fps),
          '-i',
          '-',
          '-c:v',
          'libx264',
          '-pix_fmt',
          'yuv420p',
          '-crf',
          '17',
          '-preset',
          'fast',
          '-tune',
          'animation',
          '-an',
          tmp + '/demo.mp4',
        ],
        { stdio: ['pipe', 'inherit', 'inherit'] },
      )
const finished = video ? once(video, 'exit') : null
try {
  const p = await browser.newPage({ locale: lang, viewport: { width, height } })
  p.on('pageerror', (e) => console.error(e))
  await p.route('http://localhost/', (r) => r.fulfill({ contentType: 'text/html', body: html }))
  await p.addInitScript(() => (window.requestAnimationFrame = () => 0))
  await p.goto('http://localhost/')
  await p.evaluate(() => document.fonts.ready)
  await p.addStyleTag({ content: '*{transition:none!important}' })
  await p.evaluate((sequences) => {
    const g = game
    let tick = 0,
      action = 0,
      record = true,
      track = 0,
      position = 0,
      buttons = [0, 0]
    window.audioEvents = []
    window.log = []
    g.sound.unlock = () => {}
    for (const name of ['play', 'duck', 'battle'])
      g.sound[name] = (...args) => {
        if (record || name === 'battle') audioEvents.push([tick, name, args])
      }
    const fight = (id, intro = false) => {
      track = id
      position = 0
      action = 1
      buttons = [0, 0]
      g.mode = 'versus'
      g.stage = id
      g.selection.picks = sequences[id][0].slice()
      g.start()
      if (!intro) g.match.skipIntro()
    }
    const padTick = () => {
      const commands = sequences[track]
      while (commands[action]?.[0] === position) {
        buttons = commands[action++].slice(1)
      }
      g.input.taps = [...buttons]
      position++
    }
    const render = () => g.draw(g.last + 1000 / 60 + 0.00001)
    window.takeFrame = () => {
      if (tick === 96) g.guide()
      if (tick === 145) {
        g.guidePick(7)
        g.zoomGuide(true, true)
      }
      if (tick === 170) g.study.play(false)
      if (tick === 272) g.guidePick(4)
      if (tick === 299) g.study.play(true)
      if (tick === 412) {
        g.zoomGuide(false, true)
        g.guidePick(23)
      }
      if (tick === 441) g.guidePick(5)
      if (tick === 480) {
        g.back()
        fight(0, true)
        for (let i = 0; i < 9; i++) render()
      }
      const cuts = [750, 1050, 1350, 1608]
      if (cuts.includes(tick)) {
        log.push([tick, g.match.players.map((a) => a.hp), g.match.stats])
        fight(1 + cuts.indexOf(tick))
      }
      if (tick === 1908) {
        log.push([tick, g.match.players.map((a) => a.hp), g.match.stats])
        record = false
        fight(0)
        for (let j = 0; j < 180; j++) {
          padTick()
          render()
        }
        record = true
      }
      if (tick === 2652) {
        log.push([tick, g.match.players.map((a) => a.hp), g.match.stats, g.match.phase])
        g.mode = 'cpu'
        g.stage = 0
        g.goMenu()
      }
      if (tick === 569 || tick === 570) g.match.skipIntro()
      if (tick >= 570 && tick < 2652) padTick()
      render()
      tick++
    }
    g.draw(g.last)
  }, sequences)
  const frames = { 18: 'title', 121: 'fighters', 196: 'skill', 604: 'duel' }
  if (stills) {
    let next = 0
    for (const [frame, name] of Object.entries(frames)) {
      await p.evaluate(
        (count) => {
          for (let i = 0; i < count; i++) takeFrame()
        },
        Number(frame) + 1 - next,
      )
      next = Number(frame) + 1
      await p.screenshot({ path: out + '/' + name + '.png' })
    }
    console.log('Rendered four screenshots to ' + out)
  } else if (soundOnly)
    await p.evaluate((n) => {
      for (let i = 0; i < n; i++) takeFrame()
    }, ticks)
  else
    for (let n = 0; n < ticks; n++) {
      await p.evaluate(() => takeFrame())
      const img = await p.screenshot({ type: 'png' })
      if (!video.stdin.write(img)) await once(video.stdin, 'drain')
      if (frames[n]) writeFileSync(out + '/' + frames[n] + '.png', img)
      if (n >= 598 && n <= 610) writeFileSync(tmp + '/strike' + n + '.png', img)
      if (n % 300 === 0) console.log('Rendered ' + n / 60 + 's')
    }
  if (!stills) {
    const bytes = Buffer.from(await p.evaluate(replayAudio, seconds), 'base64')
    assert.equal(bytes.length, seconds * 48000 * 2 * 4)
    writeFileSync(tmp + '/mix.f32', bytes)
    const log = await p.evaluate(() => window.log)
    console.log('KO and damage:', JSON.stringify(log.map((a) => [a[0], a[1], a[3] || 'fight'])))
    assert.equal(log.at(-1)[3], 'ko')
    assert.ok(log.every((r) => r[2].some((s) => s.damage > 0)))
  }
} finally {
  video?.stdin.end()
  await browser.close()
}
if (!video) process.exit(0)
const [exit] = await finished
assert.equal(exit, 0)
const mux = spawnSync(
  'ffmpeg',
  [
    '-v',
    'error',
    '-y',
    '-i',
    tmp + '/demo.mp4',
    '-f',
    'f32le',
    '-ar',
    '48000',
    '-ac',
    '2',
    '-i',
    tmp + '/mix.f32',
    '-c:v',
    'copy',
    '-af',
    'afade=t=out:st=' + (seconds - 1.1) + ':d=1.1,volume=3dB,alimiter=limit=0.95:level=0:latency=1',
    '-c:a',
    'aac',
    '-b:a',
    '192k',
    '-movflags',
    '+faststart',
    tmp + '/showcase.mp4',
  ],
  { stdio: 'inherit' },
)
assert.equal(mux.status, 0)
renameSync(tmp + '/showcase.mp4', out + '/Code-Clash.mp4')
console.log('Wrote ' + out + '/Code-Clash.mp4')
