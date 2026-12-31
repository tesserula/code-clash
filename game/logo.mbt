///|
let logo_face : Map[Char, Array[String]] = {
  'C': [
    "0011111100", "0111111110", "1111111111", "1110000111", "1110000111", "1110000000",
    "1110000000", "1110000111", "1110000111", "1111111111", "0111111110", "0011111100",
  ],
  'O': [
    "0011111100", "0111111110", "1111111111", "1110000111", "1110000111", "1110000111",
    "1110000111", "1110000111", "1110000111", "1111111111", "0111111110", "0011111100",
  ],
  'D': [
    "1111111100", "1111111110", "1111111111", "1110000111", "1110000111", "1110000111",
    "1110000111", "1110000111", "1110000111", "1111111111", "1111111110", "1111111100",
  ],
  'E': [
    "111111111", "111111111", "111111111", "111000000", "111000000", "111111110",
    "111111110", "111000000", "111000000", "111111111", "111111111", "111111111",
  ],
  'L': [
    "111000000", "111000000", "111000000", "111000000", "111000000", "111000000",
    "111000000", "111000000", "111000000", "111111111", "111111111", "111111111",
  ],
  'A': [
    "00011111000", "00111111100", "01111111110", "01110001110", "11110001111", "11100000111",
    "11111111111", "11111111111", "11111111111", "11100000111", "11100000111", "11100000111",
  ],
  'S': [
    "0011111110", "0111111111", "1111111111", "1110000000", "1111000000", "0111111110",
    "0011111111", "0000000111", "0000000111", "1111111111", "1111111110", "0111111100",
  ],
  'H': [
    "1110000111", "1110000111", "1110000111", "1110000111", "1110000111", "1111111111",
    "1111111111", "1111111111", "1110000111", "1110000111", "1110000111", "1110000111",
  ],
}

///|
/// Double-height rows with bright top edges, a slant and a dark extrusion.
fn word(c : Context, text : String, at : Int32, colors : Array[String]) -> Unit {
  let mut x = at
  for ch in text {
    let glyph = logo_face[ch]
    for j in 0..<24 {
      for i in 0..<glyph[0].length() {
        if glyph[j / 2][i] != 49 {
          continue
        }
        let top = j == 0 || glyph[(j - 1) / 2][i] == 48
        let bottom = j == 23 || glyph[(j + 1) / 2][i] == 48
        let color = if top {
          0
        } else if bottom {
          4
        } else if j < 12 {
          1
        } else if j < 19 {
          2
        } else {
          3
        }
        c.tile(
          (x + (24 - j) / 4 + i * 2).to_double(),
          (9 + j).to_double(),
          2,
          1,
          colors[color],
        )
      }
    }
    x += glyph[0].length() * 2 + 2
  }
}

///|
fn make_logo() -> Surface {
  let art = surface(260, 48)
  let c = art.ctx()
  let flat = surface(260, 48)
  word(flat.ctx(), "CODE", 20, [
    "#fff", "#fffde3", "#e1ffe6", "#b2ffda", "#83eab7",
  ])
  word(flat.ctx(), "CLASH", 124, [
    "#ffffb9", "#e2ff50", "#bdff26", "#9af522", "#64d81a",
  ])
  let shape = silhouette_of(flat, 2, "#001915")
  c.draw(silhouette_of(shape, 1, "#0d7050"), -1, 5)
  c.draw(shape, -1, 5)
  let edge = silhouette_of(flat, 1, "#001915")
  for i in [4, 3, 2, 1] {
    c.draw(edge, -1, i.to_double())
  }
  c.draw(shape, 0, 0)
  for i in [4, 3, 2, 1] {
    let col = if i == 4 {
      "#035234"
    } else if i > 2 {
      "#04804b"
    } else {
      "#13b464"
    }
    c.draw(
      silhouette_of(flat, 0, col),
      (-i.to_double() / 3).floor(),
      i.to_double(),
    )
  }
  c.draw(flat, 0, 0)
  let bolt = raster(260, 48, fn(p) {
    p.join("bevel")
    p.path(
      "M119 2H135L119 19H129L101 46L110 26H101Z",
      "#e65512",
      outline="#001a15",
      width=3,
    )
    p.path("M118 2H133L117 18H127L102 43L111 24H102Z", "#ffca20")
    p.path("M118 2H133L130 5H119L104 23H102Z", "#fffda4")
    p.path("M118 5H130L114 20H124L111 31L116 22H106Z", "#fff349")
  })
  c.draw(bolt, 0, 0)
  for i in 0..<3 {
    let col = if i == 1 { "#c8ff45" } else { "#38c85d" }
    c.tile([6.0, 0, 10][i], 15 + 6 * i.to_double(), [14.0, 17, 6][i], 2, col)
    c.tile(
      [239.0, 238, 237][i],
      15 + 6 * i.to_double(),
      [13.0, 21, 8][i],
      2,
      col,
    )
  }
  @scenery.spark(c.scene(), 34, 7, 4, "#ffffdc", true)
  @scenery.spark(c.scene(), 232, 34, 3, "#ffffb8", true)
  @scenery.spark(c.scene(), 247, 9, 1, "#80fa8c", false)
  art
}

///|
fn make_vs() -> Surface {
  let art = raster(86, 68, fn(p) {
    p.join("bevel")
    p.path(
      "M68 1L49 25L68 21L16 66L33 42L13 46Z",
      "#ff346d",
      outline="#071117",
      width=3,
    )
    p.path("M65 4L22 40L44 33L20 63L58 29L39 35Z", "#ff7932")
    p.path(
      "M8 13L24 23L16 23Z M75 50L66 40L77 42Z M5 44L18 39L12 44Z M67 18L76 10L74 16Z",
      "#ffce23",
    )
    for i in 0..<3 {
      let n = i.to_double()
      let col = if i == 1 { "#ff8e1a" } else { "#ffda35" }
      p.tile(5 + n * 4, 28 + n * 5, 16 - n * 4, 2, col)
      p.tile(63 - n * 3, 27 + n * 5, 17 - n * 4, 2, col)
    }
  })
  let letters = raster(86, 68, fn(p) {
    p.join("miter")
    let grad = p.gradient(19, 47)
    for
      (x, color) in [
        (0.0, "#ffffec"),
        (0.33, "#fffe9f"),
        (0.34, "#ffef44"),
        (0.59, "#ffea2c"),
        (0.60, "#ffbb1d"),
        (0.85, "#ffb318"),
        (0.86, "#ff7e19"),
        (1.0, "#ff6a0a"),
      ] {
      grad.stop(x, color)
    }
    p.paint(grad)
    p.fill_path(
      path2d(
        "M17 19H27L29 36L39 19H48L32 45H22Z M53 19H72L68 26H54L53 29H64L67 32L64 41L60 45H38L42 38H55L56 35H46L43 32L46 24Z",
      ),
    )
  })
  let c = art.ctx()
  c.draw(silhouette_of(letters, 3, "#001419"), -1, 3)
  c.draw(silhouette_of(letters, 2, "#001419"), 0, 0)
  c.draw(silhouette_of(letters, 0, "#e44310"), -1, 2)
  c.draw(letters, 0, 0)
  c.tile(15, 13, 2, 2, "#fff560")
  @scenery.spark(c.scene(), 70, 47, 2, "#fff56b", false)
  @scenery.spark(c.scene(), 25, 18, 3, "#ffffca", true)
  art
}
