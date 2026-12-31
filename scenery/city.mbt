///|
/// The lights of each skyline share its depth, so the animated windows
/// stay fixed on their buildings when the camera pans or zooms.
fn city(s : Scene) -> Unit {
  let c = s.layer(0.0)
  let w = s.span
  let y = s.y
  let rng = seeded(791.0)
  gradient(c, w, 0.0, y, ["#0b0e2b", "#27155d", "#64369c", "#fb548e"])
  sky_dots(c, w, y * 0.75, ["#8b93ec", "#d5b1ff", "#8290ca"], 247.0)
  let moon_x = s.at(0.765)
  let moon_y = round(y * 0.4)
  halo(c, moon_x, moon_y, 72.0, "#e46eff42")
  disk(c, moon_x, moon_y, 23.0, "#ff83bc")
  for i = 0.0; i < 7.0; i = i + 1.0 {
    box(
      c,
      moon_x - 24.0,
      moon_y + i * 4.0,
      48.0,
      1.0 + (i / 3.0).floor(),
      "#773489",
    )
  }
  city_traffic(s)
  for n = 0.0; n < 3.0; n = n + 1.0 {
    let z = [0.104, 0.205, 0.332][n.to_int()]
    let lights : Array[(Double, Double)] = []
    let c = s.layer(z)
    s.live(z, (c, t) => {
      for (x, yy) in lights {
        box(
          c,
          x,
          yy,
          1.0,
          2.0,
          if @math.sin(t * 4.0 + x) > 0.25 {
            "#ff5797"
          } else {
            "#7f477b"
          },
        )
      }
    })
    let mut x = -8.0
    let base = ["#4c357d", "#2a2260", "#141435"][n.to_int()]
    let edge = ["#764991", "#443277", "#2b1f5b"][n.to_int()]
    while x < w {
      let bw = 8.0 + (rng() * (if n == 0.0 { 16.0 } else { 27.0 })).floor()
      let bottom = y - 3.0
      let bh = 18.0 + (1.0 - n * 0.28) * (40.0 + (rng() * y * 0.27).floor())
      let top = round(bottom - bh)
      if rng() > 0.45 {
        box(c, x + bw * 0.28, top - 6.0, bw * 0.6, 6.0, base)
        box(c, x + bw * 0.53, top - 17.0, 1.0, 13.0, base)
        lights.push((round(x + bw * 0.53), top - 17.0))
      }
      box(c, x, top, bw, bh, base)
      box(c, x, top, bw, 1.0, edge)
      box(c, x, top, (bw * 0.27).floor(), bh, edge)
      if rng() > 0.6 {
        box(
          c,
          x + bw - 3.0,
          top + 4.0,
          1.0,
          bh * 0.63,
          if n == 2.0 {
            "#fc52b2"
          } else {
            "#864ca4"
          },
        )
      }
      for i = 0.0; i < bw - 5.0; i = i + 5.0 {
        for j = 4.0; j < bh; j = j + 6.0 {
          if rng() > 0.63 {
            continue
          }
          let col = if n == 0.0 {
            "#915aa5"
          } else if n == 1.0 {
            if rng() > 0.5 {
              "#6978cf"
            } else {
              "#9f67b0"
            }
          } else if rng() > 0.87 {
            "#fda768"
          } else if rng() > 0.55 {
            "#3a7fb3"
          } else {
            "#493a83"
          }
          box(c, x + i + 2.0, top + j, 2.0, 2.0, col)
        }
      }
      x += bw + (rng() * 3.0).floor()
    }
    if n < 2.0 {
      haze(c, w, y, 96.0 - n * 12.0, if n != 0 { "#9e55ac" } else { "#bc67ac" })
    }
  }
  let c = s.layer(0.587)
  for side = 0.0; side < 2.0; side = side + 1.0 {
    c.save()
    if side != 0 {
      c.translate(w, 0.0)
      c.scale(-1.0, 1.0)
    }
    c.translate(s.pad, 0.0)
    box(c, -s.pad, y - 108.0, s.pad, 108.0, "#131132")
    let ink = "#0d112c"
    box(c, 0.0, y - 107.0, 31.0, 107.0, ink)
    box(c, 0.0, y - 109.0, 29.0, 3.0, "#b046a7")
    box(c, 0.0, y - 92.0, 18.0, 86.0, "#292054")
    box(c, 3.0, y - 101.0, 42.0, 35.0, "#110d35")
    box(
      c,
      6.0,
      y - 98.0,
      36.0,
      29.0,
      if side != 0 {
        "#2789a5"
      } else {
        "#d24084"
      },
    )
    box(c, 8.0, y - 96.0, 32.0, 25.0, "#201648")
    for j = 0.0; j < 7.0; j = j + 1.0 {
      box(
        c,
        3.0,
        y - 62.0 + j * 7.0,
        10.0,
        3.0,
        if j % 2.0 != 0 {
          "#8063b9"
        } else {
          "#733886"
        },
      )
    }
    if side != 0 {
      c.translate(48.0, 0.0)
      c.scale(-1.0, 1.0)
    }
    neon_sign(c, side != 0.0, y - 90.0)
    c.restore()
  }
  let c = s.layer(0.49)
  let rail = y - 48.0
  box(c, 0.0, rail + 14.0, w, 6.0, "#0e102c")
  box(c, 0.0, rail + 15.0, w, 1.0, "#3a3377")
  for x = 24.0; x < w; x = x + 68.0 {
    box(c, x, rail + 19.0, 7.0, 19.0, "#100e2b")
    box(c, x - 4.0, rail + 18.0, 15.0, 2.0, "#0c0b27")
  }
  let c = s.layer(0.745)
  for x = 4.0; x < w; x = x + 26.0 {
    box(c, x, y - 24.0, 2.0, 24.0, "#070f27")
    box(c, x, y - 25.0, 2.0, 2.0, "#a352aa")
  }
  box(c, 0.0, y - 24.0, w, 2.0, "#17112c")
  box(c, 0.0, y - 18.0, w, 1.0, "#291345")
  box(c, 0.0, y - 13.0, w, 2.0, "#070f27")
  box(c, 0.0, y - 7.0, w, 1.0, "#100f32")
  platform(
    s,
    rng,
    ["#fff8f7", "#ff6dca", "#a03492", "#20123e", "#472269", "#0c0d27"],
    "metal",
    1,
  )
  s.live(0.49, (c, t) => {
    let position = round(w + 10.0 - (t * 49.0 + s.pad + 85.0) % (w + 305.0))
    for j = 0.0; j < 6.0; j = j + 1.0 {
      let x = position + j * 46.0
      box(c, x, rail + 1.0, 44.0, 13.0, "#3a2963")
      box(c, x + 3.0, rail, 38.0, 1.0, "#6463b2")
      box(c, x, rail + 10.0, 44.0, 2.0, "#be407e")
      for n = 0.0; n < 6.0; n = n + 1.0 {
        box(
          c,
          x + 3.0 + n * 7.0,
          rail + 3.0,
          5.0,
          4.0,
          if n == 4.0 {
            "#2d255a"
          } else {
            "#7c9fbd"
          },
        )
      }
      if j == 0.0 {
        halo(c, x - 3.0, rail + 9.0, 11.0, "#ffdf7788")
        box(c, x - 3.0, rail + 9.0, 4.0, 2.0, "#ffde81")
        polygon(
          c,
          [
            x - 1.0,
            rail + 8.0,
            x - 33.0,
            rail + 5.0,
            x - 38.0,
            rail + 13.0,
            x - 1.0,
            rail + 10.0,
          ],
          "#feddaa36",
        )
      }
    }
  })
}

///|
fn city_traffic(s : Scene) -> Unit {
  let w = s.span
  let y = s.y
  let pad = s.pad
  s.live(0.074, (c, t) => {
    for j = 0.0; j < 5.0; j = j + 1.0 {
      let d = if j % 2.0 != 0 { 1.0 } else { -1.0 }
      let u = (t * (14.0 + 5.0 * j) + j * 91.0 + 13.0) % (w + 36.0)
      let x = if d == 1.0 { u } else { w - u }
      let yy = y * 0.37 + j * 7.0 + @math.sin(t * 0.5 + j) * 2.0
      box(c, x, yy, -d * 22.0, 1.0, "#cc82ff42")
      box(c, x, yy, -d * 9.0, 2.0, "#9781c6")
      box(c, x - d, yy, 2.0, 1.0, "#ffffbd")
      box(c, x - d * 8.0, yy, 1.0, 1.0, "#ff6483")
    }
  })
  let c = s.layer(0.53)
  for j = 0.0; j < 2.0; j = j + 1.0 {
    c.save()
    if j != 0 {
      c.translate(w, 0.0)
      c.scale(-1.0, 1.0)
    }
    for a = 0.0; a < 2.0; a = a + 1.0 {
      for i = 0.0; i < 113.0; i = i + 1.0 {
        box(
          c,
          pad - 4.0 + i,
          y -
          105.0 -
          a * 3.0 +
          @math.sin(i / 36.0) * 16.0 +
          i * (0.34 + a * 0.08),
          1.0,
          1.0,
          "#150d2d",
        )
      }
    }
    box(c, pad + 105.0, y - 73.0, 3.0, 59.0, "#1b1038")
    box(c, pad + 105.0, y - 74.0, 3.0, 2.0, "#ff7993")
    box(c, pad + 100.0, y - 69.0, 13.0, 2.0, "#20143c")
    c.restore()
  }
}

///|
/// Pixel signs on the near roof read "GO" and "</>" from opposite sides.
fn neon_sign(c : Context, right : Bool, y : Double) -> Unit {
  let glyphs = if right {
    [(5, [15, 27, 24, 31, 27, 27, 15]), (5, [14, 27, 27, 27, 27, 27, 14])]
  } else {
    [
      (4, [0, 3, 6, 12, 6, 3, 0]),
      (4, [1, 1, 2, 2, 4, 4, 8]),
      (4, [0, 12, 6, 3, 6, 12, 0]),
    ]
  }
  let color = if right { "#71fcfe" } else { "#fe7fcc" }
  let size = if right { 2.0 } else { 1.5 }
  let mut x = if right { 13.0 } else { 14.0 }
  for glyph in glyphs {
    let (width, rows) = glyph
    for j, bits in rows {
      for k in 0..<width {
        if (bits & (1 << (width - k - 1))) != 0 {
          box(
            c,
            x + k.to_double() * size,
            y + j.to_double() * size,
            size,
            size,
            color,
          )
        }
      }
    }
    x += (width + 1).to_double() * size
  }
}
