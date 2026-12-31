import { build } from 'esbuild'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
const root = fileURLToPath(new URL('..', import.meta.url))
const read = (name) => fs.readFileSync(path.join(root, name), 'utf8')
const fonts = 'node_modules/@fontsource/fusion-pixel-12px-proportional-sc/'
const site = path.join(root, 'dist')

// Offline builds embed all assets. Pages uses relative URLs so it works under /code-clash/
// and only downloads the music and fonts a player needs.
export async function buildGame(debug = false, pages = false) {
  const font = (language) => {
    const bytes = fs.readFileSync(
      path.join(root, fonts, 'files/fusion-pixel-12px-proportional-sc-' + language + '-400-normal.woff2'),
    )
    if (!pages) return 'data:font/woff2;base64,' + bytes.toString('base64')
    const name = 'assets/pixel-' + language + '.woff2'
    fs.writeFileSync(path.join(site, name), bytes)
    return './' + name
  }
  if (pages) {
    fs.rmSync(site, { recursive: true, force: true })
    fs.mkdirSync(path.join(site, 'assets'), { recursive: true })
  }
  const css = read('src/style.css').replace('/*LATIN*/', font('latin')).replace('/*HAN*/', font('extra'))
  const js = await build({
    entryPoints: [path.join(root, 'src/main.js')],
    bundle: true,
    write: false,
    minify: !debug,
    target: ['chrome100', 'safari15.5', 'firefox100'],
    outdir: site,
    assetNames: 'assets/[name]-[hash]',
    loader: { '.mp3': pages ? 'file' : 'dataurl' },
    format: 'iife',
    define: { __DEBUG__: String(debug) },
  })
  const bundle = js.outputFiles.find((file) => file.path.endsWith('.js'))
  if (pages) {
    for (const file of js.outputFiles) if (file !== bundle) fs.writeFileSync(file.path, file.contents)
  }
  const code = bundle.text.replaceAll('</script>', '<\\/script>')
  return read('src/screen.html')
    .replace('/*STYLES*/', () => css)
    .replace('/*SCRIPT*/', () => code)
    .replace('</head>', () => '<!--\n' + read(fonts + 'LICENSE') + '\n-->\n</head>')
}
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const pages = process.argv.includes('--pages')
  const html = await buildGame(false, pages)
  fs.writeFileSync(path.join(pages ? site : root, 'index.html'), html)
  console.log(
    'CODE CLASH | ' +
      (pages ? 'Pages dist/' : 'offline ') +
      'index.html | ' +
      (Buffer.byteLength(html) / 1048576).toFixed(2) +
      ' MiB',
  )
}
