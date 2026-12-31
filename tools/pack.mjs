import { execFileSync } from 'node:child_process'
import { mkdirSync, mkdtempSync, readdirSync, renameSync, rmSync, statSync } from 'node:fs'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = fileURLToPath(new URL('..', import.meta.url))
const location = join(root, '.cache')
mkdirSync(location, { recursive: true })
const work = mkdtempSync(join(location, 'bundle-'))
const archive = join(work, 'release.zip')
const dest = join(root, '代码擂台-离线游戏与源码.zip')

// Enumerate release files explicitly. Nothing from a local cache or recording session is shipped.
const sources = (directory) =>
  readdirSync(join(root, directory))
    .filter((name) => /^[a-z][a-z0-9.-]*\.(?:m?js|css|html)$/.test(name))
    .sort()
    .map((name) => directory + '/' + name)
const entries = [
  'index.html',
  'README.md',
  'README.zh-CN.md',
  '.github/workflows/pages.yml',
  'package.json',
  'package-lock.json',
  '.gitignore',
  '.prettierrc.json',
  ...sources('src'),
  ...sources('tools'),
  ...sources('tests'),
  'assets/lobby.mp3',
  'assets/versus.mp3',
  'assets/neon.mp3',
  'assets/pier.mp3',
  'assets/ice.mp3',
  'assets/magma.mp3',
  'assets/arcade.mp3',
  'assets/strikes.mp3',
  'assets/Fusion-Pixel-LICENSE.txt',
  'preview/title.png',
  'preview/duel.png',
  'preview/fighters.png',
  'preview/roster.png',
  'preview/arenas.png',
  'preview/skill.png',
  ...['title', 'duel', 'fighters', 'roster', 'arenas', 'skill'].map(
    (name) => 'preview/en/' + name + '.png',
  ),
  'preview/Code-Clash.mp4',
]
try {
  const options = { cwd: root, env: { ...process.env, COPYFILE_DISABLE: '1' } }
  execFileSync('zip', ['-q', '-X', '-9', archive, ...entries], options)
  execFileSync('unzip', ['-tq', archive], options)
  renameSync(archive, dest)
  console.log(
    'CODE CLASH | ' +
      entries.length +
      ' files | ' +
      (statSync(dest).size / 1048576).toFixed(2) +
      ' MiB | ' +
      dest,
  )
} finally {
  rmSync(work, { recursive: true, force: true })
}
