import { createServer } from 'node:http'
import { buildGame } from './build.mjs'
const port = Number(process.env.PORT || 4764)
const server = createServer(async (req, res) => {
  if (!['/', '/index.html'].includes(req.url.split('?')[0])) {
    res.writeHead(404)
    res.end()
    return
  }
  try {
    const html = await buildGame(true)
    res.writeHead(200, { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'no-store' })
    res.end(html)
  } catch (e) {
    console.error(e)
    res.writeHead(500)
    res.end(e.toString())
  }
})
server.listen(port, '127.0.0.1', () => console.log('CODE CLASH | http://127.0.0.1:' + port + '/'))
