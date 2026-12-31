///|
/// Keep the crescent clear of the menu logo. Descending through the valley,
/// each ridge, bridge, pine stand and mushroom bank gets a separate depth.
fn forest(s : Scene) -> Unit {
  let w = s.span
  let h = s.h
  let y = s.y
  let menu = s.menu
  let c = s.layer(0.0)
  let rng = seeded(1009.0)
  let g = c.linear(0.0, y)
  g.stop(0.0, "#001b18")
  g.stop(0.42, "#002920")
  g.stop(0.78, "#034739")
  g.stop(1.0, "#0e7d58")
  tint(c, 0.0, 0.0, w, h, g)
  halo(c, w / 2.0, y * 0.92, y * 0.7, "#18786260")
  let stars = []
  let moon_x = s.at(if menu { 0.119 } else { 0.73 })
  let moon_y = round(
    y *
    (if menu { if s.view / h < 1.12 { 0.414 } else { 0.265 } } else { 0.31 }),
  )
  let radius = round(7.0.max(12.0.min(y / 18.0)))
  halo(c, moon_x, moon_y, radius * 3.5, "#e8ea5d23")
  for dy = -radius; dy <= radius; dy = dy + 1.0 {
    for dx = -radius; dx <= radius; dx = dx + 1.0 {
      if dx * dx + dy * dy <= radius * radius &&
        @math.pow(dx - radius * 0.5, 2.0) + @math.pow(dy + radius * 0.38, 2.0) >
        @math.pow(radius * 0.9, 2.0) {
        box(
          c,
          moon_x + dx,
          moon_y + dy,
          1.0,
          1.0,
          if dy > radius * 0.65 {
            "#ffdf48"
          } else {
            "#fff890"
          },
        )
      }
    }
  }
  for i = 0.0; i < w * y / 500.0; i = i + 1.0 {
    let x = (rng() * w).floor()
    let yy = 2.0 + (rng() * y * 0.84).floor()
    if distance(moon_x - x, moon_y - yy) < radius + 5.0 {
      continue
    }
    let r = rng()
    let sz = if r > 0.985 {
      3.0
    } else if r > 0.9 {
      2.0
    } else if r > 0.79 {
      1.0
    } else {
      0.0
    }
    let color = [
        "#9affc8", "#7cecb9", "#8cfab2", "#63e5b4", "#e3ffd4", "#ffe584",
      ][(rng() * 6.0).floor().to_int()]
    stars.push((x, yy, sz, color, rng() * 6.283185307179586))
  }
  s.live(0.017, (c, t) => draw_stars(c, t, stars, w))
  let c = s.layer(0.058)
  for k = 0.0; k < 12.0; k = k + 1.0 {
    let x = (rng() * w).floor()
    let yy = (y - (0.16 + rng() * 0.27) * y).floor()
    puff(
      c,
      x,
      yy,
      17.0 + (rng() * 60.0).floor(),
      if k % 2.0 != 0 {
        "#0f695235"
      } else {
        "#11806124"
      },
    )
  }
  let v = 1.25.min(y / 202.0)
  let c = s.layer(0.098)
  mountains(c, w, y, v * 1.42, 197.0, ["#0d5c53", "#187664", "#27816b"])
  haze(c, w, y, 99.0 * v, "#18977b")
  let c = s.layer(0.19)
  mountains(c, w, y, v * 1.13, 124.0, ["#0a5145", "#127259", "#248666"])
  haze(c, w, y, 66.0 * v, "#25a273")
  valley(s, v)
  let c = s.layer(0.365)
  mountains(c, w, y, v * 0.61, 141.0, ["#054339", "#0c624c", "#15835a"])
  let c = s.layer(0.445)
  for x = -8.0; x < w + 16.0; x = x + (8.0 + (rng() * 12.0).floor()) {
    let z = 1.5 + 0.5 * @math.sin(x * 0.024)
    let th = v * (10.0 + rng() * 10.0) * z
    tree(c, x, y - 7.0, th, "#063528", "#085035", 1.0)
  }
  haze(c, w, y, 36.0 * v, "#078461")
  let c = s.layer(0.565)
  for x = -3.0; x < w + 12.0; x = x + (10.0 + (rng() * 14.0).floor()) {
    let th = v *
      (13.0 + rng() * 17.0) *
      (1.1 + 0.4 * @math.sin(x * 0.053 + 1.2))
    tree(
      c,
      x,
      y,
      th,
      "#00241f",
      if rng() > 0.62 {
        "#043524"
      } else {
        ""
      },
      42.0,
    )
  }
  let c = s.layer(0.74)
  for i = 0.0; i < 2.0; i = i + 1.0 {
    let point = (dx : Double) => {
      if i != 0 {
        w - dx - s.pad
      } else {
        dx + s.pad
      }
    }
    tree(c, point(-24.0), y, v * 113.0, "#012823", "#074433", 9.0)
    tree(c, point(-4.0), y, v * 93.0, "#001c1b", "#06432d", 7.0)
    for j = 0.0; j < 4.0; j = j + 1.0 {
      tree(
        c,
        point(-44.0 - j * 24.0),
        y,
        v * (45.0 + rng() * 55.0),
        "#00241f",
        "#054d37",
        j,
      )
    }
    tree(c, point(8.0), y, v * 68.0, "#00251e", "#043d28", 3.0)
    tree(c, point(31.0), y, v * 44.0, "#034329", "#0c7631", 5.0)
    tree(c, point(17.0), y, v * 35.0, "#00271b", "#055725", 7.0)
    for j = 0.0; j < 12.0; j = j + 1.0 {
      let x = point(round(rng() * s.view * 0.18))
      let h1 = round(3.0 + rng() * 10.0)
      let shrub = if rng() < 0.5 { "#0a6532" } else { "#116232" }
      box(c, x, y - h1, 6.0, h1, shrub)
      box(c, x - 4.0, y - h1 + 3.0, 14.0, h1, shrub)
      box(c, x - 1.0, y - h1 + 1.0, 4.0, 2.0, "#208244")
    }
  }
  for x = 0.0; x < w; x = x + 6.0 {
    if rng() > 0.36 {
      grass(
        c,
        x,
        y,
        if rng() > 0.7 {
          "#0d6836"
        } else {
          "#064928"
        },
        (rng() * 6.0).floor() + 2.0,
      )
    }
  }
  let c = s.layer(0.86)
  for i = 0.0; i < 15.0; i = i + 1.0 {
    let x = round(rng() * w)
    let yy = y - 14.0
    let a = if i % 3.0 == 0.0 { "#a2f366" } else { "#28a079" }
    halo(c, x, yy - 3.0, 11.0, "#46f76833")
    box(c, x - 1.0, yy - 3.0, 2.0, 6.0, "#84db9e")
    disk(c, x, yy - 4.0, 4.0, a, ratio=0.57)
    box(c, x - 2.0, yy - 5.0, 2.0, 1.0, "#ebffb7")
    box(c, x + 3.0, yy - 2.0, 5.0, 2.0, "#074e37")
  }
  let c = s.layer(1.0)
  terrain(c, w, h + 36.0, y + (if menu { 4.0 } else { 6.0 }), rng)
  box(c, 0, h + 36, w, s.bottom() - h - 36, "#011815")
  deck(c, w, y, 0, menu)
  let motes = particles((w / 18.0).floor(), rng, w, 36.0, 6.283185307179586)
  s.live(0.81, (c, t) => draw_motes(c, t, y, motes))
}

///|
fn tree(
  c : Context,
  x : Double,
  y : Double,
  h : Double,
  col : String,
  lit : String,
  seed : Double,
) -> Unit {
  let rng = seeded(751.0 + x * 97.0 + seed)
  let h = round(h)
  let thick = 1.0.max(round(h / 28.0))
  box(c, x - thick, y - h, thick * 2.0, h, col)
  let layers = if h > 40.0 { 5.0 } else { 3.0 }
  for j = 0.0; j < layers; j = j + 1.0 {
    let cy = y - h + (h * (j + 0.01) / (layers + 1.0)).floor()
    let w = (h * (0.148 + 0.2 * j / layers)).floor()
    let b = 2.0 + (h * 0.226).floor()
    for line = 0.0; line < b; line = line + 2.0 {
      let r = (@math.pow(line / b, 1.12) * w + rng() * 1.8 + 0.2).floor()
      box(c, x - r, cy + line, 2.0 * r + 1.0, 2.0, col)
      if lit != "" && line < b - 2.0 && line > 2.0 {
        let lw = 1.0 + (rng() * r * 0.6).floor()
        box(c, x - r, cy + line, lw, 2.0, lit)
        if rng() < 0.3 {
          box(c, x + r - 2.0, cy + line, 2.0, 2.0, lit)
        }
      }
    }
    let tail = round(w * 1.7)
    if tail > 2.0 {
      for t = 0.0; t < 5.0; t = t + 1.0 {
        box(
          c,
          x + round(tail * (rng() - 0.5)),
          cy + b - 1.0,
          thick,
          1.0 + (thick * rng() * 2.0).floor(),
          col,
        )
      }
    }
  }
}

///|
fn puff(c : Context, x : Double, y : Double, w : Double, col : String) -> Unit {
  let r = seeded(x * 33.0 + y)
  box(c, x, y, w, 2.0, col)
  for i = 0.0; i < 12.0; i = i + 1.0 {
    let j = r()
    let t = round((1.0 - (0.5 - j).abs() * 2.0) * w * (0.05 + r() * 0.15))
    box(c, x + round(w * 0.8 * j), y - t, round(w * 0.23), t, col)
  }
  box(c, x - 10.0, y + 4.0, w * 0.48, 1.0, col)
  box(c, x + w * 0.55, y + 2.0, w * 0.65, 1.0, col)
}

///|
fn grass(c : Context, x : Double, y : Double, col : String, h : Double) -> Unit {
  box(c, x - 3.0, y - 3.0, 1.0, 3.0, col)
  box(c, x - 4.0, y - 4.0, 1.0, 2.0, col)
  box(c, x - 2.0, y - 2.0, 5.0, 2.0, col)
  box(c, x, y - h, 1.0, h, col)
  box(c, x + 1.0, y - h - 1.0, 1.0, 2.0, col)
  box(c, x + 3.0, y - 3.0, 1.0, 3.0, col)
  box(c, x + 4.0, y - 4.0, 1.0, 2.0, col)
}

///|
fn terrain(
  c : Context,
  w : Double,
  h : Double,
  y : Double,
  rng : () -> Double,
) -> Unit {
  let g = c.linear(y, h)
  g.stop(0.0, "#083f2f")
  g.stop(0.24, "#022522")
  g.stop(0.57, "#011b19")
  g.stop(1.0, "#011815")
  tint(c, 0.0, y, w, h - y, g)
  c.save()
  for j = 0.0; j < 6.0; j = j + 1.0 {
    c.alpha(0.62 * @math.pow(1.0 - j / 6.0, 2.0))
    let mut x = -32.0
    while x < w {
      let bw = 6.0 + (rng() * 18.0).floor()
      let yy = round(y + 6.0 + j * 12.0 + rng() * 7.0)
      let bh = 4.0 + (rng() * 7.0).floor()
      let color = if rng() > 0.48 { "#0c5539" } else { "#001812" }
      box(c, x + 3.0, yy, bw - 6.0, bh, color)
      box(c, x, yy + 2.0, bw, bh - 4.0, color)
      if rng() > 0.5 {
        box(c, x + 3.0, yy - 1.0, bw * 0.46, 2.0, "#20704e")
      }
      x += bw + (rng() * 6.0).floor()
    }
  }
  c.restore()
  for i = 0.0; i < w / 5.0; i = i + 1.0 {
    let x = (rng() * w).floor()
    let rr = (rng() * rng() * rng() * 24.0).floor()
    if i % 3.0 == 0.0 {
      grass(
        c,
        x,
        y - 2.0,
        if rng() > 0.5 {
          "#229348"
        } else {
          "#3ac135"
        },
        3.0 + (rng() * 5.0).floor(),
      )
      if i % 4.0 == 0.0 {
        box(c, x - 1.0, y - 7.0, 3.0, 2.0, "#fff78d")
        box(c, x, y - 8.0, 1.0, 4.0, "#ffd02f")
      }
    }
    if i % 4.0 == 0.0 {
      let len = 4.0 + (rng() * 22.0).floor()
      box(c, x, y + 2.0, len, rr * 0.75, "#0b643a")
      box(c, x + 3.0, y + 5.0, len * 0.22, rr, "#0b643a")
    }
  }
  let mut x = 0.0
  while x < w {
    let bw = 3.0 + (rng() * 8.0).floor()
    let bh = 4.0 + (rng() * 6.0).floor()
    box(c, x, y + 4.0, bw, bh + 2.0, "#002f20")
    box(c, x, y + 3.0, bw, bh, "#168b35")
    box(c, x, y + 2.0, bw, bh - 2.0, "#38cc32")
    if rng() > 0.44 {
      box(c, x + 1.0, y + 1.0, 2.0, 3.0 + bh, "#32ac3d")
      box(c, x + 1.0, y + 2.0, 3.0, 3.0, "#62e72f")
    }
    if rng() > 0.69 {
      box(c, x + 2.0, y + 14.0, 2.0, 3.0, "#11913d")
    }
    if rng() > 0.38 {
      box(c, x, y - 2.0, 3.0 + rng() * 6.0, 3.0, "#65ed39")
    }
    x += bw
  }
  box(c, 0.0, y, w, 4.0, "#75ee27")
  box(c, 0.0, y, w, 2.0, "#c6ff42")
  box(c, 0.0, y, w, 1.0, "#e8ff80")
  for i = 0.0; i < w / 10.0; i = i + 1.0 {
    let x = rng() * w
    if i % 3.0 == 0.0 {
      box(c, x, y - 2.0, 1.0, 2.0, "#9cfc37")
      box(c, x + 1.0, y - 3.0, 2.0, 2.0, "#9cfc37")
      box(c, x + 4.0, y - 1.0, 2.0, 1.0, "#c6ff42")
    }
    if i % 2.0 != 0 {
      box(c, x, y + 3.0, 2.0 + rng() * 7.0, 1.0, "#9cff3c")
    }
    if i % 4.0 == 0.0 {
      box(c, x, y + 1.0, 4.0 + rng() * 10.0, 1.0, "#fbffc3")
    }
  }
}

///|
fn valley(s : Scene, v : Double) -> Unit {
  let w = s.span
  let y = s.y
  let c = s.layer(0.265)
  let x = s.at(0.54)
  let top = round(y - 69.0 * v)
  let shore = round(y - 13.0 * v)
  let r = seeded(331.0)
  for i = -66.0; i < 66.0; i = i + 4.0 {
    let yy = top + round(i.abs() * 0.23) - round(5.0 * r())
    box(c, x + i, yy, 4.0, y - yy, "#096052")
    box(c, x + i, yy, 4.0, 4.0, "#148461")
    if r() > 0.42 {
      box(c, x + i, yy + 4.0, 2.0, r() * 24.0, "#07483e")
    }
  }
  let tx = x - 30.0
  for d = 0.0; d < 4.0; d = d + 1.0 {
    let yy = top + 9.0 - d * 7.0
    let k = 9.0 - d * 1.45
    box(c, tx - k * 0.58, yy - 7.0, k * 1.16, 8.0, "#0a4b42")
    if d != 0 {
      for a = -1.0; a <= 1.0; a = a + 1.0 {
        box(c, tx - 1.0 + a * 3.0, yy - 4.0, 1.0, 2.0, "#ffc666")
      }
    }
    polygon(
      c,
      [
        tx - k - 2.0,
        yy - 5.0,
        tx - k + 3.0,
        yy - 6.0,
        tx,
        yy - 10.0,
        tx + k - 3.0,
        yy - 6.0,
        tx + k + 2.0,
        yy - 5.0,
        tx + k,
        yy - 3.0,
        tx - k,
        yy - 3.0,
      ],
      "#0b413b",
    )
    box(c, tx - k, yy - 5.0, 2.0 * k, 1.0, "#22926d")
  }
  box(c, tx, top - 26.0, 1.0, 7.0, "#0d5947")
  box(c, tx + 1.0, top - 25.0, 5.0, 2.0, "#ee9f54")
  halo(c, tx, top - 6.0, 13.0, "#ffdd612c")
  for i = 0.0; i < 5.0; i = i + 1.0 {
    tree(
      c,
      x + 18.0 + i * 6.0,
      top + 11.0,
      8.0 + round(r() * 15.0),
      "#094c40",
      "#0e8057",
      336.0,
    )
  }
  for i = -12.0; i <= 12.0; i = i + 1.0 {
    let left = i < -5.0
    let right = i > 6.0
    let color = if left || right {
      "#178075"
    } else if i % 3.0 != 0 {
      "#29a886"
    } else {
      "#429e80"
    }
    box(c, x + i, top, 1.0, shore - top, color)
    if i % 4.0 == 0.0 {
      box(c, x + i, top - 1.0, 1.0, round(r() * 24.0), "#61c799")
    }
  }
  box(c, x - 13.0, top, 26.0, 2.0, "#7cddb4")
  haze(c, w, y, 59.0, "#249679")
  s.live(0.265, (c, t) => {
    for i = 0.0; i < 19.0; i = i + 1.0 {
      let z = (t * 41.0 + i * 13.63) % (shore - top - 8.0)
      box(
        c,
        x - 10.0 + i * 13.0 % 22.0,
        top + z + 1.0,
        1.0,
        2.0 + i % 6.0,
        if i % 2.0 != 0 {
          "#64d4ac"
        } else {
          "#3cbb92"
        },
      )
    }
    for i = 0.0; i < 7.0; i = i + 1.0 {
      disk(
        c,
        x - 15.0 + i * 5.0,
        shore - 5.0 + @math.sin(t * 3.0 + i) * 2.0,
        6.0,
        "#6adcaf73",
        ratio=0.62,
      )
    }
  })
  let bridge = s.layer(0.328)
  let yy = top + round(26.0 * v)
  for i = -53.0; i <= 53.0; i = i + 1.0 {
    let hang = (1.0 - @math.pow(i / 53.0, 2.0)) * 9.0
    let color = "#063b34"
    box(bridge, x + i, yy + hang * 0.57, 1.0, 2.0, color)
    box(bridge, x + i, yy + hang - 12.0, 1.0, 1.0, color)
    if i % 7.0 == 0.0 {
      box(bridge, x + i, yy + hang - 12.0, 1.0, 13.0 - hang * 0.43, color)
    }
    if i % 52.0 == 0.0 {
      box(bridge, x + i - 1.0, yy - 16.0, 3.0, 38.0, color)
      halo(bridge, x + i, yy - 16.0, 6.0, "#ffd95d80")
      box(bridge, x + i - 1.0, yy - 17.0, 3.0, 4.0, "#ffbe4c")
      box(bridge, x + i, yy - 16.0, 1.0, 2.0, "#fffacc")
    }
  }
}

///|
fn draw_stars(
  c : Context,
  time : Double,
  stars : Array[(Double, Double, Double, String, Double)],
  w : Double,
) -> Unit {
  for (x, y, s, col, phase) in stars {
    let k = @math.sin(time * 1.8 + phase)
    c.alpha(0.66 + k * 0.3)
    if s > 0.0 {
      spark(
        c,
        x,
        y,
        if k < -0.86 && s > 0.0 {
          s - 1.0
        } else {
          s
        },
        col,
        s > 2.0,
      )
    } else {
      box(c, x, y, 1.0, 1.0, col)
    }
  }
  let flight = (time + 3.0) % 9.0
  if flight < 0.9 {
    for i = 0.0; i < 19.0; i = i + 1.0 {
      c.alpha(
        (1.0 - i / 19.0) * @math.sin(flight / 0.9 * 3.141592653589793) * 0.97,
      )
      box(
        c,
        w * 0.94 - 163.0 * flight + i,
        8.0 + flight * 53.0 - i / 3.0,
        if i != 0 {
          1.0
        } else {
          2.0
        },
        if i != 0 {
          1.0
        } else {
          2.0
        },
        "#8fffcd",
      )
    }
  }
}

///|
fn draw_motes(
  c : Context,
  time : Double,
  floor_y : Double,
  motes : Array[(Double, Double, Double)],
) -> Unit {
  for (x, y, t) in motes {
    c.alpha(0.5 + 0.47 * @math.sin(t + time * 2.4))
    let px = round(x + @math.sin(time * 0.7 + t) * 6.0)
    let py = round(floor_y - y + @math.sin(time + t) * 3.0 - 4.0)
    if y < 20.0 {
      box(c, px - 1.0, py - 1.0, 3.0, 3.0, "#ddff4340")
    }
    box(c, px, py, 1.0, 1.0, if t < 2.0 { "#7fffa1" } else { "#e4ff49" })
  }
  c.alpha(1.0)
}

///|
fn distance(dx : Double, dy : Double) -> Double {
  (dx * dx + dy * dy).sqrt()
}

///|
/// Generate a different silhouette for each ridge. A narrow highlight follows
/// the sunlit slope, and a haze pass separates it from the next ridge.
fn mountains(
  c : Context,
  w : Double,
  y : Double,
  scale : Double,
  seed : Double,
  colors : Array[String],
) -> Unit {
  let rng = seeded(seed)
  let vertices = [(-50.0, y - 25)]
  let mut last = -50.0
  while last < w + 50 {
    let offset = if vertices.length() % 2 != 0 { 41.0 } else { 15.0 }
    last += 25.0 + (rng() * 49).floor()
    vertices.push((last, y - (offset + (rng() * 26).floor()) * scale))
  }
  let mut k = 1
  for x = 0.0; x < w; x = x + 2 {
    while vertices[k].0 < x {
      k += 1
    }
    let (x1, y1) = vertices[k - 1]
    let (x2, y2) = vertices[k]
    let u = (x - x1) / (x2 - x1)
    let height = y1 +
      (y2 - y1) * u +
      scale *
      (2.0 * @math.sin(x * 0.125) + 1.2 * @math.sin(x * 0.29) + rng() * 2)
    let q = 2.0 * round(height / 2)
    box(c, x, q, 2, (y - q + 1).max(2), colors[0])
    let mut ledge = 2.0 + (rng() * 2).floor() * 2
    if y2 < y1 {
      ledge += (scale *
      (2.0 + @math.sin(0.25 * x) * 1.5 + @math.sin(x * 0.037) * 3)).floor()
      box(c, x, q, 2, ledge + 4, colors[1])
      if rng() > 0.45 {
        box(c, x, q + ledge + 4 + (rng() * 6).floor(), 2, 4, colors[1])
      }
      if rng() > 0.28 {
        box(c, x, q, 2, 2, colors[2])
      }
    } else {
      box(c, x, q, 2, if rng() > 0.6 { 4 } else { 2 }, colors[1])
      if u < 0.4 && rng() > 0.5 {
        box(c, x, q + 2, 2, 4, colors[1])
      }
    }
  }
}
