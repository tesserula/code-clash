const black = '#080e15'
const bone = '#fff9df'
const rust = ['#bf2f17', '#eb4610', '#ff7216', '#ffad37', '#ffec99']
const pink = ['#9f0850', '#cf075d', '#fa187f', '#ff55a2', '#ffb5d5']
const mint = '#caff32'
const tints = {
  rust,
  moonbit: pink,
  python: ['#123883', '#1c57bd', '#2b8ce6', '#51c5fb', '#b5f9ff'],
  go: ['#00617e', '#069cb6', '#18d6e5', '#66f4fc', '#c3fff5'],
  js: ['#c26009', '#ef990b', '#ffda21', '#ffec54', '#fffdb0'],
  cpp: ['#372474', '#653abf', '#9264fb', '#b498ff', '#ede4ff'],
  java: ['#97799a', '#c79c9b', '#ffead0', '#fff4eb', '#ffffff'],
  ruby: ['#8a1238', '#c40d3e', '#f52645', '#ff6161', '#ffc7bc'],
}

function joint(p, path, palette, width = 7) {
  p.l(path, black, width + 5)
  p.l(path, palette[0], width)
  p.l(path, palette[2], width - 2.2)
}
// Gloves use a wrapped thumb and a dark cuff, with a highlight that faces up.
function glove(p, pal, x, y, angle, sz = 1) {
  p.group(
    x,
    y,
    angle,
    () => {
      p.p('M-8 5L3 4L4 11L-6 13Z', pal[0], black, 2)
      p.p('M-10 4Q-14 -5 -7 -9Q-1 -13 5 -11Q13 -8 10 -2L11 2Q10 9 2 9L-5 8Z', pal[0], black, 2.5)
      p.p('M-10 2Q-11 -6 -5 -9Q3 -13 8 -7Q11 -3 8 1Q3 6 -6 5Z', pal[2])
      p.p('M-9 -1Q-8 -10 1 -10L4 -7Q-3 -8 -7 0Z', pal[3])
      p.l('M-7 -5L-3 -8', pal[4], 2.5)
      p.l('M-2 5L-3 1L2 -1L5 2L9 0', pal[0], 2)
      p.r(1, -5, 2, 2, pal[1])
    },
    sz,
    sz,
  )
}

function boot(p, pal, x, y, angle = 0, sx = 1) {
  p.group(
    x,
    y,
    angle,
    () => {
      p.p('M-8 0L-6 -6Q-5 -12 3 -11L5 -8Q13 -7 13 -1Q12 2 7 2H-7Z', pal[0], black, 2.4)
      p.p('M-7 -2L-4 -9L1 -10L4 -7Q10 -6 11 -2Z', pal[2])
      p.p('M2 -6L7 -5L9 -3H4Z', pal[3])
    },
    sx,
    1,
  )
}

Object.assign(tints, {
  ts: ['#10275b', '#174596', '#2878d7', '#4eabff', '#c1eaff'],
  c: ['#39516a', '#607da0', '#90b1d0', '#c4e4ec', '#f6fffa'],
  cs: ['#074b54', '#0a9178', '#24d886', '#68f790', '#ceffbd'],
  swift: ['#9e1e1a', '#da331b', '#ff5426', '#ff9343', '#ffe57c'],
  kotlin: ['#7a156d', '#be267a', '#f14b7c', '#fe9173', '#ffdc9c'],
  php: ['#474376', '#6f73b4', '#98a1e3', '#c3c9fa', '#ffebff'],
  lua: ['#171655', '#32339c', '#504bde', '#727fff', '#b1cfff'],
  zig: ['#a2440e', '#e78010', '#ffbb1a', '#ffe064', '#ffffbe'],
  dart: ['#014560', '#03778a', '#0abdb3', '#53f3cb', '#ddffbd'],
  scala: ['#831832', '#ac1d2d', '#ed3037', '#ff633a', '#ffbc6e'],
  elixir: ['#481167', '#7627b4', '#b452f6', '#d988ff', '#ffe1ff'],
  haskell: ['#43236c', '#694d97', '#8c62bc', '#b391de', '#f6dafa'],
  r: ['#222d52', '#424f71', '#738aae', '#a6bfd5', '#f6f6ec'],
  julia: ['#065039', '#0f7838', '#42b647', '#83f463', '#dfff88'],
  ocaml: ['#8b4026', '#b46926', '#e69b3d', '#ffca68', '#fff0b7'],
  bash: ['#102738', '#223b46', '#355759', '#55827b', '#92bdaa'],
})
export { black, bone, rust, pink, mint, tints, joint, glove, boot }
