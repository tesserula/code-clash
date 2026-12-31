///|
/// Perspective seams converge above the far lip. The fighters' feet are at y,
/// a few pixels back from the front edge of every material.
fn deck(
  c : Context,
  w : Double,
  y : Double,
  stage : Int32,
  menu : Bool,
) -> Unit {
  let far = surfaces[stage][0]
  let mid = surfaces[stage][1]
  let near = surfaces[stage][2]
  let lip = surfaces[stage][3]
  let gap = surfaces[stage][4]
  let hi = surfaces[stage][5]
  let back = y - (if menu { 8.0 } else { 12.0 })
  let front = y + (if menu { 4.0 } else { 6.0 })
  let rng = seeded(stage.to_double() * 830 + 145.0)
  let center = w / 2.0
  box(c, 0.0, back - 2.0, w, 3.0, gap)
  box(c, 0.0, back - 1.0, w, 1.0, lip)
  let g = c.linear(back, front)
  g.stop(0.0, far)
  g.stop(0.57, mid)
  g.stop(1.0, near)
  tint(c, 0.0, back, w, front - back, g)
  if stage == 1 || stage == 2 || stage == 4 {
    let spacing = [0.0, 47.0, 35.0, 0.0, 49.0][stage]
    for x = -spacing; x < w + spacing; x = x + spacing {
      let dx = (center - x) * 0.16
      let start = x + dx
      polygon(
        c,
        [start, back, start + 1.0, back, x + 2.0, front, x, front],
        gap,
      )
      polygon(
        c,
        [start + 1.0, back, start + 2.0, back, x + 3.0, front, x + 2.0, front],
        lip + "9e",
      )
      if stage == 1 {
        box(c, x + dx * 0.71 + 4.0, back + 3.0, 9.0, 1.0, hi)
        box(c, x + dx * 0.1 + 6.0, front - 3.0, 4.0, 2.0, gap)
        box(c, x + dx * 0.1 + 6.0, front - 3.0, 3.0, 1.0, hi)
        box(c, x + dx * 0.06 + 17.0, front - 2.0, 18.0, 1.0, lip)
      } else if stage == 2 {
        for i = 0.0; i < 3.0; i = i + 1.0 {
          box(c, x + 6.0 + dx * 0.29 + i * 6.0, front - 4.0, 2.0, 1.0, gap)
        }
        box(c, start + 6.0, back + 1.0, 2.0, 1.0, lip)
      } else {
        box(c, x + 4.0 + dx * 0.54, back + 7.0, 10.0, 1.0, "#ff8428")
        box(c, x + 14.0 + dx * 0.54, back + 6.0, 7.0, 1.0, "#ffb73b")
        if x % 2.0 != 0 {
          box(c, x + dx * 0.75, back + 1.0, 4.0, 4.0, lip)
        }
      }
    }
    if stage != 4 {
      for v in [0.18, 0.48] {
        box(c, 0.0, back + (front - back) * v, w, 1.0, gap + "d0")
        box(c, 0.0, back + (front - back) * v + 1.0, w, 1.0, lip + "75")
      }
    }
  }
  for i = 0.0; i < w * 0.76; i = i + 1.0 {
    let y0 = round(back + rng() * (front - back - 1.0))
    let x = rng() * w
    let len = rng() * (if stage == 2 || stage == 3 { 18.0 } else { 6.0 }) + 1.0
    box(
      c,
      x,
      y0,
      len,
      1.0,
      (if rng() > 0.53 { hi } else { gap }) +
      (if stage == 0 { "54" } else { "45" }),
    )
    if stage == 3 && i % 11.0 == 0.0 {
      box(c, x + 3.0, y0 - 1.0, 2.0, 2.0, hi)
    }
  }
  if stage == 0 {
    for i = 0.0; i < w; i = i + 3.0 {
      let h = round(1.0 + rng() * 4.0)
      box(
        c,
        i,
        back - h,
        2.0,
        h,
        if rng() > 0.75 {
          "#5ebe31"
        } else {
          "#156537"
        },
      )
      if i % 5.0 == 0.0 {
        box(c, i + 1.0, back - h, 1.0, 2.0, hi)
      }
      if i % 3.0 == 0.0 && rng() > 0.72 {
        box(c, i, front - 2.0, 3.0, 2.0, lip)
      }
    }
  }
  if stage == 3 {
    for x = 0.0; x < w; x = x + (15.0 + round(rng() * 24.0)) {
      polygon(
        c,
        [
          x,
          back + 1.0,
          x + 10.0,
          back + 1.0,
          x - 8.0,
          front - 1.0,
          x - 23.0,
          front - 1.0,
        ],
        hi + "50",
      )
    }
  }
  box(c, 0.0, front - 1.0, w, 1.0, lip)
}

///|
fn platform(
  s : Scene,
  rng : () -> Double,
  pal : Array[String],
  material : String,
  stage : Int32,
) -> Unit {
  let w = s.span
  let menu = s.menu
  let h = s.h + 36.0
  let y = s.y + (if menu { 4.0 } else { 6.0 })
  let c = s.layer(1.0)
  let hi = pal[0]
  let mid = pal[1]
  let edge = pal[2]
  let dark = pal[3]
  let lo = pal[4]
  let bg = pal[5]
  gradient(c, w, y, h, [lo, bg, bg])
  box(c, 0, h, w, s.bottom() - h, bg)
  box(c, 0.0, y, w, 5.0, edge)
  box(c, 0.0, y, w, 3.0, mid)
  box(c, 0.0, y, w, 1.0, hi)
  if material == "metal" {
    box(c, 0.0, y + 6.0, w, 6.0, dark)
    for x = -6.0; x < w; x = x + 20.0 {
      polygon(
        c,
        [x, y + 7.0, x + 10.0, y + 7.0, x + 5.0, y + 12.0, x - 5.0, y + 12.0],
        lo,
      )
      box(c, x + 10.0, y + 1.0, 2.0, 4.0, lo)
      box(c, x + 2.0, y + 3.0, 2.0, 1.0, hi)
    }
    box(c, 0.0, y + 13.0, w, 1.0, edge)
    for x = 0.0; x < w; x = x + 64.0 {
      box(c, x + 2.0, y + 18.0, 59.0, 16.0, dark)
      for j = 0.0; j < 4.0; j = j + 1.0 {
        box(c, x + 13.0 + j * 7.0, y + 21.0, 3.0, 8.0, bg)
      }
      box(c, x + 47.0, y + 22.0, 7.0, 2.0, edge)
    }
  } else if material == "wood" {
    for x = 0.0; x < w; x = x + 35.0 {
      box(c, x, y, 2.0, 6.0, dark)
      box(c, x + 1.0, y + 6.0, 33.0, 5.0, dark)
      box(c, x + 5.0, y + 6.0, 25.0, 1.0, edge)
      box(c, x + 22.0, y + 3.0, 3.0, 2.0, lo)
    }
    for x = 18.0; x < w; x = x + 57.0 {
      box(c, x, y + 11.0, 14.0, 32.0, bg)
      box(c, x, y + 11.0, 2.0, 18.0, dark)
      beam(c, x, y + 12.0, x + 22.0, y + 39.0, 3.0, bg)
    }
  } else {
    let mut x = 0.0
    while x < w {
      let dx = 3.0 + (rng() * 13.0).floor()
      let dy = 3.0 + (rng() * 5.0).floor()
      box(c, x, y + 3.0, dx, dy, edge)
      box(c, x, y + 2.0, dx, dy - 2.0, mid)
      box(c, x, y + 1.0, dx * 0.45, 3.0, hi)
      if rng() < 0.36 {
        polygon(
          c,
          [
            x + 1.0,
            y + 3.0,
            x + dx - 1.0,
            y + 3.0,
            x + dx / 2.0,
            y + 8.0 + rng() * 10.0,
          ],
          edge,
        )
        box(c, x + dx / 2.0, y + 6.0, 1.0, dy, mid)
      }
      if material == "ice" && rng() > 0.72 {
        box(c, x, y - 1.0, dx, 2.0, mid)
        box(c, x + 3.0, y - 2.0, dx * 0.5, 2.0, hi)
      }
      x += dx
    }
    for i = 0.0; i < w / 4.0; i = i + 1.0 {
      let x = (rng() * w).floor()
      let yy = y + 9.0 + (rng() * rng() * 40.0).floor()
      let col = if rng() > 0.6 { dark } else { bg }
      box(c, x, yy, 4.0 + rng() * 13.0, 3.0 + rng() * 6.0, col)
    }
    if material == "lava" {
      for x = 1.0; x < w; x = x + (6.0 + (rng() * 22.0).floor()) {
        box(c, x, y, 3.0 + rng() * 14.0, 4.0, dark)
        box(c, x + 4.0, y - 1.0, 4.0, 2.0, edge)
        box(c, x + 1.0, y + 5.0, 6.0 + rng() * 12.0, 5.0, dark)
      }
    }
  }
  deck(c, w, s.y, stage, menu)
}

///|
fn foreground_props(s : Scene, stage : Int32) -> Unit {
  let w = s.span
  let y = s.y + (if s.menu { 4.0 } else { 6.0 })
  let r = seeded(stage.to_double() * 53 + 251.0)
  let c = s.layer(1.16)
  for j = 0.0; j < 2.0; j = j + 1.0 {
    c.save()
    if j != 0 {
      c.translate(w, 0.0)
      c.scale(-1.0, 1.0)
    }
    let max = s.pad + (if s.menu { 43.0 } else { 78.0 })
    for x = -5.0; x < max; x = x + (5.0 + round(r() * 11.0)) {
      let edge = 1.0 - 0.0.max((x - s.pad) / (max - s.pad))
      let h = round((7.0 + 13.0 * r()) * edge)
      let yy = y + 27.0 - h
      if stage == 0 {
        disk(c, x, yy + 11.0, 14.0, "#001c19", ratio=0.97)
        for n = 0.0; n < 4.0; n = n + 1.0 {
          let d = if n % 2.0 != 0 { 1.0 } else { -1.0 }
          let k = (7.0 + r() * 14.0) * edge
          polygon(
            c,
            [
              x,
              yy + 14.0,
              x - 2.0,
              yy + 3.0,
              x + d * k,
              yy + 8.0 - k,
              x + 4.0,
              yy + 12.0,
            ],
            "#064332",
          )
          polygon(
            c,
            [x, yy + 9.0, x - 2.0, yy + 1.0, x + d * k, yy + 8.0 - k],
            "#0f7144",
          )
        }
        box(c, x - 1.0, yy + 7.0, 6.0, 13.0, "#002520")
      } else if stage == 1 {
        if x % 3.0 != 0 {
          continue
        }
        box(c, x, yy, 32.0, 45.0, "#0a0c24")
        box(c, x + 3.0, yy, 28.0, 2.0, "#784790")
        for k = 0.0; k < 4.0; k = k + 1.0 {
          box(
            c,
            x + 6.0 + k * 4.0,
            yy + 5.0,
            2.0,
            12.0,
            if k % 2.0 != 0 {
              "#272453"
            } else {
              "#514b90"
            },
          )
        }
        box(c, x + 24.0, yy + 5.0, 4.0, 2.0, "#e85e96")
      } else if stage == 2 {
        if x % 4.0 != 0 {
          continue
        }
        box(c, x - 6.0, yy, 14.0, 42.0, "#180f29")
        box(c, x - 5.0, yy, 3.0, 20.0, "#552236")
        disk(c, x + 1.0, yy, 8.0, "#b65340", ratio=0.25)
        for k = 0.0; k < 3.0; k = k + 1.0 {
          box(c, x - 8.0, yy + 4.0 + 3.0 * k, 18.0, 2.0, "#793845")
        }
      } else {
        let ice = stage == 3
        polygon(
          c,
          [
            x - 12.0,
            y + 38.0,
            x,
            yy - 5.0,
            x + 8.0,
            yy - 1.0,
            x + 11.0,
            y + 38.0,
          ],
          if ice {
            "#143160"
          } else {
            "#170c1d"
          },
        )
        polygon(
          c,
          [
            x - 12.0,
            y + 38.0,
            x,
            yy - 5.0,
            x + 2.0,
            yy + 4.0,
            x - 3.0,
            y + 38.0,
          ],
          if ice {
            "#1d629a"
          } else {
            "#441525"
          },
        )
        polygon(
          c,
          [x - 3.0, yy + 4.0, x, yy - 5.0, x + 8.0, yy - 1.0],
          if ice {
            "#76d2ee"
          } else {
            "#bb4026"
          },
        )
      }
    }
    c.restore()
  }
  if s.menu {
    return
  }
  let specks = particles(if stage == 3 { 20.0 } else { 9.0 }, r, w, s.y, 28.0)
  s.live(1.12, (c, t) => {
    for (x, a, m) in specks {
      if stage == 3 {
        let px = (x + t * 18.0 + @math.sin(m + t) * 10.0) % w
        let py = (a + t * (26.0 + m)) % s.y
        box(c, px, py, 2.0, 2.0, "#ecffffb0")
        box(c, px - 1.0, py - 1.0, 2.0, 2.0, "#abebff7f")
      } else if stage == 4 || stage == 0 {
        let px = x + @math.sin(t * 1.5 + m) * 9.0
        let py = y -
          (a + t * (12.0 + m * 0.4)) % (if stage != 0 { 186.0 } else { 92.0 })
        c.alpha(0.28 + 0.25 * @math.cos(t * 2.0 + m))
        box(c, px, py, 2.0, 3.0, if stage != 0 { "#ffc94e" } else { "#e1ff62" })
        box(
          c,
          px + 1.0,
          py + 3.0,
          3.0,
          1.0,
          if stage != 0 {
            "#ff7946"
          } else {
            "#64ffa9"
          },
        )
      }
    }
  })
}

///|
/// Back, middle, front, lip, seam and glint colors for each platform material.
let surfaces : Array[Array[String]] = [
  ["#0c583b", "#198543", "#6acf27", "#aafa43", "#073d2e", "#9cff54"],
  ["#252050", "#322867", "#493771", "#bf509a", "#171034", "#7ddef8"],
  ["#6a2e41", "#9a473d", "#c76544", "#ee9550", "#361b33", "#ffb461"],
  ["#4ba9cf", "#6fd3e3", "#97e3f8", "#cdf7ff", "#377baf", "#e6ffff"],
  ["#502131", "#6a2731", "#863139", "#d95826", "#2a1321", "#ffab41"],
]
