import { build } from 'esbuild'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
const root = fileURLToPath(new URL('..', import.meta.url))
const read = (name) => fs.readFileSync(path.join(root, name), 'utf8')
const data = (name, type) =>
  'data:' + type + ';base64,' + fs.readFileSync(path.join(root, name)).toString('base64')
const fonts = 'node_modules/@fontsource/fusion-pixel-12px-proportional-sc/'
export async function buildGame(debug = false) {
  const font = (language) =>
    data(fonts + 'files/fusion-pixel-12px-proportional-sc-' + language + '-400-normal.woff2', 'font/woff2')
  const css = read('src/style.css').replace('/*LATIN*/', font('latin')).replace('/*HAN*/', font('extra'))
  const js = await build({
    entryPoints: [path.join(root, 'src/main.js')],
    bundle: true,
    write: false,
    minify: !debug,
    target: ['chrome100', 'safari15.5', 'firefox100'],
    loader: { '.mp3': 'dataurl' },
    format: 'iife',
    define: { __DEBUG__: String(debug) },
  })
  const code = js.outputFiles[0].text.replaceAll('</script>', '<\\/script>')
  return read('src/screen.html')
    .replace('/*STYLES*/', () => css)
    .replace('/*SCRIPT*/', () => code)
    .replace('</head>', () => '<!--\n' + read(fonts + 'LICENSE') + '\n-->\n</head>')
}
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const html = await buildGame()
  fs.writeFileSync(path.join(root, 'index.html'), html)
  console.log(
    'CODE CLASH | offline index.html | ' + (Buffer.byteLength(html) / 1048576).toFixed(2) + ' MiB',
  )
}
