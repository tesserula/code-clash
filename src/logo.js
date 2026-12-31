import { surface, box, floodOutline, spark, raster } from './pixels.js'

const face = {
  C: [
    '0011111100',
    '0111111110',
    '1111111111',
    '1110000111',
    '1110000111',
    '1110000000',
    '1110000000',
    '1110000111',
    '1110000111',
    '1111111111',
    '0111111110',
    '0011111100',
  ],
  O: [
    '0011111100',
    '0111111110',
    '1111111111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1111111111',
    '0111111110',
    '0011111100',
  ],
  D: [
    '1111111100',
    '1111111110',
    '1111111111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1111111111',
    '1111111110',
    '1111111100',
  ],
  E: [
    '111111111',
    '111111111',
    '111111111',
    '111000000',
    '111000000',
    '111111110',
    '111111110',
    '111000000',
    '111000000',
    '111111111',
    '111111111',
    '111111111',
  ],
  L: [
    '111000000',
    '111000000',
    '111000000',
    '111000000',
    '111000000',
    '111000000',
    '111000000',
    '111000000',
    '111000000',
    '111111111',
    '111111111',
    '111111111',
  ],
  A: [
    '00011111000',
    '00111111100',
    '01111111110',
    '01110001110',
    '11110001111',
    '11100000111',
    '11111111111',
    '11111111111',
    '11111111111',
    '11100000111',
    '11100000111',
    '11100000111',
  ],
  S: [
    '0011111110',
    '0111111111',
    '1111111111',
    '1110000000',
    '1111000000',
    '0111111110',
    '0011111111',
    '0000000111',
    '0000000111',
    '1111111111',
    '1111111110',
    '0111111100',
  ],
  H: [
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1111111111',
    '1111111111',
    '1111111111',
    '1110000111',
    '1110000111',
    '1110000111',
    '1110000111',
  ],
}

function word(c, text, x, y, colors) {
  for (const ch of text) {
    const g = face[ch]
    for (let j = 0; j < 24; j++)
      for (let i = 0; i < g[0].length; i++) {
        if (g[j >> 1][i] !== '1') continue
        const top = j === 0 || g[(j - 1) >> 1][i] === '0'
        const bot = j === 23 || g[(j + 1) >> 1][i] === '0'
        const col = top ? colors[0] : bot ? colors[4] : j < 12 ? colors[1] : j < 19 ? colors[2] : colors[3]
        box(c, x + Math.floor((24 - j) / 4) + 2 * i, y + j, 2, 1, col)
      }
    x += g[0].length * 2 + 2
  }
}

export function makeLogo() {
  const art = surface(260, 48),
    c = art.getContext('2d')
  const flat = surface(260, 48),
    f = flat.getContext('2d')
  word(f, 'CODE', 20, 9, ['#fff', '#fffde3', '#e1ffe6', '#b2ffda', '#83eab7'])
  word(f, 'CLASH', 124, 9, ['#ffffb9', '#e2ff50', '#bdff26', '#9af522', '#64d81a'])
  // Layered pixel extrusion, drawn one row at a time so the sides remain solid.
  const silhouette = floodOutline(flat, 2, '#001915')
  c.drawImage(floodOutline(silhouette, 1, '#0d7050'), -1, 5)
  c.drawImage(silhouette, -1, 5)
  for (let dy = 4; dy > 0; dy--) c.drawImage(floodOutline(flat, 1, '#001915'), -1, dy)
  c.drawImage(silhouette, 0, 0)
  for (let dy = 4; dy > 0; dy--)
    c.drawImage(
      floodOutline(flat, 0, dy === 4 ? '#035234' : dy > 2 ? '#04804b' : '#13b464'),
      Math.floor(-dy / 3),
      dy,
    )
  c.drawImage(flat, 0, 0)
  const bolt = raster(260, 48, (p) => {
    p.c.lineJoin = 'bevel'
    p.p('M119 2H135L119 19H129L101 46L110 26H101Z', '#e65512', '#001a15', 3)
    p.p('M118 2H133L117 18H127L102 43L111 24H102Z', '#ffca20')
    p.p('M118 2H133L130 5H119L104 23H102Z', '#fffda4')
    p.p('M118 5H130L114 20H124L111 31L116 22H106Z', '#fff349')
  })
  c.drawImage(bolt, 0, 0)
  for (let i = 0; i < 3; i++) {
    box(c, [6, 0, 10][i], 15 + 6 * i, [14, 17, 6][i], 2, i === 1 ? '#c8ff45' : '#38c85d')
    box(c, [239, 238, 237][i], 15 + 6 * i, [13, 21, 8][i], 2, i === 1 ? '#c8ff45' : '#38c85d')
  }
  spark(c, 34, 7, 4, '#ffffdc', true)
  spark(c, 232, 34, 3, '#ffffb8', true)
  spark(c, 247, 9, 1, '#80fa8c')
  return art
}

export function makeVS() {
  const art = raster(86, 68, (p) => {
    p.c.lineJoin = 'bevel'
    const str = 'M68 1L49 25L68 21L16 66L33 42L13 46Z'
    p.p(str, '#ff346d', '#071117', 3)
    p.p('M65 4L22 40L44 33L20 63L58 29L39 35Z', '#ff7932')
    p.p('M8 13L24 23L16 23Z M75 50L66 40L77 42Z M5 44L18 39L12 44Z M67 18L76 10L74 16Z', '#ffce23')
    for (let i = 0; i < 3; i++) {
      p.r(5 + i * 4, 28 + i * 5, 16 - i * 4, 2, i === 1 ? '#ff8e1a' : '#ffda35')
      p.r(63 - i * 3, 27 + i * 5, 17 - i * 4, 2, i === 1 ? '#ff8e1a' : '#ffda35')
    }
  })
  const main = raster(86, 68, (p) => {
    p.c.lineJoin = 'miter'
    const gradient = p.c.createLinearGradient(0, 19, 0, 47)
    ;[
      [0, '#ffffec'],
      [0.33, '#fffe9f'],
      [0.34, '#ffef44'],
      [0.59, '#ffea2c'],
      [0.6, '#ffbb1d'],
      [0.85, '#ffb318'],
      [0.86, '#ff7e19'],
      [1, '#ff6a0a'],
    ].forEach(([n, c]) => gradient.addColorStop(n, c))
    p.p(
      'M17 19H27L29 36L39 19H48L32 45H22Z M53 19H72L68 26H54L53 29H64L67 32L64 41L60 45H38L42 38H55L56 35H46L43 32L46 24Z',
      gradient,
    )
  })
  const c = art.getContext('2d')
  c.drawImage(floodOutline(main, 3, '#001419'), -1, 3)
  c.drawImage(floodOutline(main, 2, '#001419'), 0, 0)
  c.drawImage(floodOutline(main, 0, '#e44310'), -1, 2)
  c.drawImage(main, 0, 0)
  box(c, 15, 13, 2, 2, '#fff560')
  spark(c, 70, 47, 2, '#fff56b')
  spark(c, 25, 18, 3, '#ffffca', true)
  return art
}
