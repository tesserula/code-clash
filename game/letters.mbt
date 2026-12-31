///|
let glyphs : Map[Char, Array[Int32]] = {
  '0': [14, 27, 27, 27, 27, 27, 14],
  '1': [6, 14, 6, 6, 6, 6, 15],
  '2': [14, 27, 3, 6, 12, 24, 31],
  '3': [30, 3, 3, 14, 3, 3, 30],
  '4': [3, 7, 15, 27, 31, 3, 3],
  '5': [31, 24, 24, 30, 3, 27, 14],
  '6': [14, 24, 24, 30, 27, 27, 14],
  '7': [31, 27, 3, 6, 12, 12, 12],
  '8': [14, 27, 27, 14, 27, 27, 14],
  '9': [14, 27, 27, 15, 3, 3, 14],
  'A': [14, 31, 27, 27, 31, 27, 27],
  'B': [30, 27, 27, 30, 27, 27, 30],
  'C': [15, 27, 24, 24, 24, 27, 15],
  'D': [30, 27, 27, 27, 27, 27, 30],
  'E': [31, 24, 24, 30, 24, 24, 31],
  'F': [31, 24, 24, 30, 24, 24, 24],
  'G': [15, 27, 24, 31, 27, 27, 15],
  'H': [27, 27, 27, 31, 27, 27, 27],
  'I': [15, 6, 6, 6, 6, 6, 15],
  'J': [7, 3, 3, 3, 3, 27, 14],
  'K': [27, 27, 30, 28, 30, 27, 27],
  'L': [24, 24, 24, 24, 24, 24, 31],
  'M': [99, 119, 127, 107, 99, 99, 99],
  'N': [51, 59, 59, 63, 55, 55, 51],
  'O': [14, 27, 27, 27, 27, 27, 14],
  'P': [30, 27, 27, 30, 24, 24, 24],
  'Q': [14, 27, 27, 27, 27, 30, 15],
  'R': [30, 27, 27, 30, 30, 27, 27],
  'S': [15, 27, 24, 14, 3, 27, 30],
  'T': [63, 63, 12, 12, 12, 12, 12],
  'U': [27, 27, 27, 27, 27, 27, 14],
  'V': [51, 51, 51, 51, 30, 30, 12],
  'W': [99, 99, 99, 107, 127, 119, 99],
  'X': [27, 27, 27, 14, 27, 27, 27],
  'Y': [51, 51, 51, 30, 12, 12, 12],
  'Z': [31, 3, 6, 12, 24, 24, 31],
  '+': [0, 0, 4, 31, 4, 0, 0],
  '-': [0, 0, 0, 15, 0, 0, 0],
  '!': [3, 3, 3, 3, 3, 0, 3],
  '.': [0, 0, 0, 0, 0, 3, 3],
  '?': [14, 27, 3, 6, 4, 0, 4],
  '/': [1, 1, 2, 2, 4, 4, 8],
  '#': [10, 10, 31, 10, 31, 10, 10],
  ' ': [0, 0, 0, 0, 0, 0, 0],
  '(': [1, 2, 4, 4, 4, 2, 1],
  ')': [4, 2, 1, 1, 1, 2, 4],
  '*': [0, 4, 21, 14, 21, 4, 0],
  '|': [3, 3, 3, 3, 3, 3, 3],
  '=': [0, 0, 31, 0, 31, 0, 0],
  '_': [0, 0, 0, 0, 0, 0, 31],
  '<': [0, 3, 6, 12, 6, 3, 0],
  '>': [0, 12, 6, 3, 6, 12, 0],
  ':': [0, 3, 3, 0, 3, 3, 0],
}

///|
fn char_width(ch : Char, rows : Array[Int32]) -> Int32 {
  if ch == ' ' {
    return 3
  }
  let mut bits = 0
  for row in rows {
    bits = bits | row
  }
  32 - bits.clz()
}

///|
fn text_width(text : String) -> Int32 {
  let mut width = -1
  for ch in text.to_upper() {
    width += char_width(ch, glyphs.get(ch).unwrap_or(glyphs['?'])) + 1
  }
  width
}

///|
fn letters(
  c : Context,
  text : String,
  x : Double,
  y : Double,
  size : Int32,
  color : String,
  align~ : String = "left",
  slant~ : Double = 0,
  shade~ : String = "",
) -> Unit {
  let origin = px(
    x -
    (text_width(text) * size).to_double() *
    (match align {
      "right" => 1.0
      "center" => 0.5
      _ => 0.0
    }),
  )
  let mut dx = 0
  for ch in text.to_upper() {
    let rows = glyphs.get(ch).unwrap_or(glyphs['?'])
    let w = char_width(ch, rows)
    for j in 0..<7 {
      let offset = px(((6 - j) * size).to_double() * slant)
      let ink = if shade == "" {
        color
      } else if j == 0 {
        "#ffffe5"
      } else if j >= 5 {
        shade
      } else {
        color
      }
      c.fill(ink)
      for k in 0..<w {
        if (rows[j] & (1 << (w - k - 1))) != 0 {
          c.rect(
            origin + ((dx + k) * size).to_double() + offset,
            px(y) + (j * size).to_double(),
            size.to_double(),
            size.to_double(),
          )
        }
      }
    }
    dx += w + 1
  }
}

///|
fn bitmap(text : String, color : String, shadow : String) -> Surface {
  if shadow == "" {
    let out = surface(text_width(text), 7)
    letters(out.ctx(), text, 0, 0, 1, color)
    return out
  }
  let a = surface(text_width(text) * 2 + 4, 19)
  let c = a.ctx()
  letters(c, text, 2, 4, 2, "#001911")
  letters(c, text, 2, 2, 2, shadow)
  letters(c, text, 2, 0, 2, color)
  a
}

///|
fn silhouette_of(img : Surface, radius : Int32, color : String) -> Surface {
  let out = surface(img.width(), img.height())
  let c = out.ctx()
  for i in -radius..<=radius {
    for j in -radius..<=radius {
      if i.abs() + j.abs() <= radius + radius / 2 {
        c.draw(img, i.to_double(), j.to_double())
      }
    }
  }
  c.composite("source-in")
  c.tile(0, 0, img.width().to_double(), img.height().to_double(), color)
  out
}

///|
fn han_text(
  text : String,
  scale : Int32,
  color : String,
  shade : String,
  lean : Double,
) -> Surface {
  let glyph = surface(1, 16)
  let c = glyph.ctx()
  c.font("12px Pixel, sans-serif")
  glyph.set_w(c.measure(text).ceil().to_int() + 4)
  c.font("12px Pixel, sans-serif")
  c.baseline("middle")
  c.fill(color)
  c.text(text, 2, 8)
  let w = glyph.width().to_double()
  if shade != color {
    c.composite("source-atop")
    c.tile(0, 0, w, 4, "#ffffe5")
    c.tile(0, 11, w, 5, shade)
  }
  let art = surface((glyph.width() + 4) * scale, 16 * scale)
  let g = art.ctx()
  let k = scale.to_double()
  for j in 0..<16 {
    let y = j.to_double()
    g.crop(glyph, 0, y, w, 1, px((2 + (8 - y) * lean) * k), y * k, w * k, k)
  }
  art
}

///|
let headings : Map[String, Surface] = Map([])

///|
fn heading(
  c : Context,
  text : String,
  x : Double,
  y : Double,
  size : Int32,
  color : String,
  outline~ : Int32 = 1,
  lean~ : Double = 0.12,
) -> Unit {
  let key = "\{text}:\{size}:\{color}:\{outline}:\{lean}"
  let img = match headings.get(key) {
    Some(img) => img
    None => {
      let shade = match color {
        "#fff445" => "#ff961c"
        "#ceff29" => "#80e122"
        _ => "#d0ffd4"
      }
      let art = if text.iter().any(fn(ch) { ch.to_int() >= 0x4e00 }) {
        han_text(
          text,
          px(size.to_double() * 0.65).to_int().max(1),
          color,
          if size > 1 {
            shade
          } else {
            color
          },
          lean,
        )
      } else {
        let a = surface((text_width(text) + 4) * size + 4, 11 * size + 4)
        letters(
          a.ctx(),
          text,
          a.width().to_double() / 2,
          1 + size.to_double(),
          size,
          color,
          align="center",
          slant=lean,
          shade~,
        )
        a
      }
      let under = silhouette_of(art, outline, "#001916")
      let out = surface(art.width(), art.height())
      let f = out.ctx()
      f.draw(under, 0, size.to_double())
      f.draw(under, 0, 0)
      f.draw(art, 0, 0)
      if headings.length() > 120 {
        headings.clear()
      }
      headings[key] = out
      out
    }
  }
  c.draw(
    img,
    px(x - img.width().to_double() / 2),
    px(y - img.height().to_double() / 2),
  )
}
