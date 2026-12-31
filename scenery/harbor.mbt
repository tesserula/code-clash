///|
/// Place the cranes and skyline relative to the waterline. Highlights on
/// the water pan more slowly than the ship and the nearby dock posts.
fn harbor(s : Scene) -> Unit {
  let c = s.layer(0.0)
  let w = s.span
  let y = s.y
  let rng = seeded(792.0)
  let water = round(y * 0.785)
  let sun_x = s.at(0.51)
  let sun_y = water - 32.0
  gradient(c, w, 0.0, water + 6.0, ["#202053", "#6f306a", "#e95d67", "#ffb456"])
  halo(c, sun_x, sun_y, 120.0, "#ffbf5677")
  disk(c, sun_x, sun_y, 39.0, "#fff2a5")
  for j = 0.0; j < 8.0; j = j + 1.0 {
    box(c, sun_x - 43.0, sun_y + j * 5.0, 86.0, 1.0 + round(j * 0.4), "#ff9957")
  }
  let c = s.layer(0.05)
  for i = 0.0; i < 40.0; i = i + 1.0 {
    let x = (rng() * w).floor()
    let yy = (rng() * water * 0.64 + water * 0.17).floor()
    let len = (10.0 + rng() * 59.0).floor()
    let q = if yy > water * 0.55 { "#fd9963" } else { "#ca537380" }
    box(c, x, yy, len, 2.0, q)
    box(c, x + len * 0.2, yy - 3.0, len * 0.48, 3.0, q)
    box(c, x + len * 0.36, yy - 5.0, len * 0.18, 3.0, q)
    box(c, x - 9.0, yy + 4.0, len * 0.71, 1.0, q)
  }
  let c = s.layer(0.111)
  for i = 0.0; i < w / 7.0; i = i + 1.0 {
    let x = (rng() * w).floor()
    let bh = (5.0 + (x - sun_x).abs() / w * 62.0 * rng()).floor()
    box(c, x, water - bh, 6.0 + rng() * 20.0, bh, "#9d4165")
  }
  crane(c, s.at(0.22), water, 0.64, "#77375e")
  crane(c, s.at(0.82), water, 0.72, "#83325b")
  haze(c, w, water, 32.0, "#f98356")
  let c = s.layer(0.16)
  gradient(c, w, water, y + 14.0, ["#bd5161", "#8d3959", "#48294c"])
  box(c, 0.0, water, w, 1.0, "#ffab6c")
  for i = 0.0; i < 95.0; i = i + 1.0 {
    let x = (rng() * w).floor()
    let yy = water + (rng() * (y - water)).floor()
    box(
      c,
      x,
      yy,
      (rng() * 20.0 + 4.0).floor(),
      1.0,
      if rng() > 0.5 {
        "#ff906467"
      } else {
        "#49254981"
      },
    )
  }
  let c = s.layer(0.276)
  let boat = s.at(0.634)
  polygon(
    c,
    [
      boat - 50.0,
      water - 6.0,
      boat + 46.0,
      water - 6.0,
      boat + 35.0,
      water + 5.0,
      boat - 39.0,
      water + 5.0,
    ],
    "#46234b",
  )
  box(c, boat - 37.0, water - 16.0, 12.0, 12.0, "#602452")
  box(c, boat - 33.0, water - 25.0, 2.0, 12.0, "#46234b")
  box(c, boat - 39.0, water - 16.0, 17.0, 3.0, "#46234b")
  for j = 0.0; j < 5.0; j = j + 1.0 {
    box(
      c,
      boat - 20.0 + j * 12.0,
      water - 12.0 - j % 3.0 * 2.0,
      11.0,
      6.0 + j % 3.0 * 2.0,
      if j % 2.0 != 0 {
        "#72294e"
      } else {
        "#4f2144"
      },
    )
  }
  for j = 0.0; j < 7.0; j = j + 1.0 {
    box(c, boat - 39.0 + j * 10.0, water - 3.0, 3.0, 1.0, "#ee975a")
  }
  box(c, boat - 35.0, water - 22.0, 2.0, 2.0, "#fffaae")
  s.live(0.276, (c, t) => {
    for j = 0.0; j < 10.0; j = j + 1.0 {
      let k = @math.cos(j + t * 1.7)
      box(
        c,
        boat - 32.0 + k * 3.0 + j % 3.0 * 15.0,
        water + 5.0 + j * 2.0,
        57.0 - j * 4.0,
        1.0,
        "#58204085",
      )
    }
  })
  dock_posts(s)
  let c = s.layer(0.445)
  crane(c, s.pad + 21.0, y, 1.16, "#351a3c")
  c.save()
  c.translate(w, 0.0)
  c.scale(-1.0, 1.0)
  crane(c, s.pad + 36.0, y, 1.28, "#2a1938")
  c.restore()
  for i = 0.0; i < 2.0; i = i + 1.0 {
    let q = if i != 0 { w - s.pad - 57.0 } else { s.pad }
    box(
      c,
      if i != 0 {
        w - s.pad
      } else {
        q - s.pad
      },
      y - 24.0,
      s.pad,
      24.0,
      "#301936",
    )
    box(c, q, y - 17.0, 57.0, 17.0, "#301936")
    for j = 0.0; j < 5.0; j = j + 1.0 {
      box(c, q + 2.0 + j * 11.0, y - 13.0, 6.0, 13.0, "#522140")
    }
    box(c, q, y - 20.0, 57.0, 3.0, "#702144")
  }
  platform(
    s,
    rng,
    ["#ffce72", "#f79752", "#b54d38", "#592039", "#351933", "#1d142b"],
    "wood",
    2,
  )
  let sparks = flecks(76.0, y - water, 450.0, 39.0)
  s.live(0.16, (c, t) => {
    for j = 0.0; j < 6.0; j = j + 1.0 {
      let x = round((t * (5.0 + j * 0.4) + j * 69.0 + 36.0) % w)
      let yy = round(sun_y - 23.0 - 9.0 * @math.sin(j * 74.0 + t * 0.7))
      let dy = round(2.0 * @math.cos(t * 4.0 + j) - 1.0)
      beam(c, x - 4.0, yy + dy, x, yy, 1.0, "#662451")
      beam(c, x, yy, x + 4.0, yy + dy, 1.0, "#662451")
    }
    for (x, yy, d) in sparks {
      box(
        c,
        sun_x + x - 36.0 + 4.0 * @math.sin(d + t),
        water + yy,
        2.0 + d * 0.46,
        1.0,
        if d % 2.0 > 0.92 {
          "#ffa65d"
        } else {
          "#ffe78a"
        },
      )
    }
  })
}

///|
fn crane(
  c : Context,
  x : Double,
  y : Double,
  scale : Double,
  ink : String,
) -> Unit {
  c.save()
  c.translate(x, y)
  c.scale(scale, scale)
  box(c, -4.0, -73.0, 8.0, 73.0, ink)
  box(c, -9.0, -76.0, 18.0, 9.0, ink)
  box(c, -11.0, -75.0, 58.0, 4.0, ink)
  beam(c, -1.0, -92.0, 43.0, -76.0, 2.0, ink)
  beam(c, 0.0, -93.0, -10.0, -73.0, 2.0, ink)
  beam(c, 0.0, -93.0, 2.0, -73.0, 2.0, ink)
  box(c, 27.0, -71.0, 1.0, 33.0, ink)
  box(c, 34.0, -71.0, 1.0, 33.0, ink)
  box(c, 22.0, -39.0, 19.0, 11.0, ink)
  beam(c, -3.0, -57.0, 25.0, -1.0, 3.0, ink)
  beam(c, -3.0, -32.0, -20.0, -1.0, 5.0, ink)
  c.restore()
}

///|
fn dock_posts(s : Scene) -> Unit {
  let w = s.span
  let pad = s.pad
  let y = s.y
  let c = s.layer(0.702)
  for side = 0.0; side < 2.0; side = side + 1.0 {
    c.save()
    if side != 0 {
      c.translate(w, 0.0)
      c.scale(-1.0, 1.0)
    }
    c.translate(pad, 0.0)
    for i = 0.0; i < 2.0; i = i + 1.0 {
      let x = if i != 0 { 66.0 } else { 4.0 }
      let yy = y - 42.0 + i * 7.0
      box(c, x, yy, 6.0, 46.0, "#271935")
      box(c, x, yy, 2.0, 46.0, "#71333d")
      for j = 0.0; j < 3.0; j = j + 1.0 {
        box(c, x - 2.0, yy + j * 2.0, 10.0, 1.0, "#ac684f")
      }
      if i != 0 {
        box(c, x - 1.0, yy - 11.0, 8.0, 10.0, "#291731")
        halo(c, x + 3.0, yy - 6.0, 16.0, "#ff994d77")
        box(c, x + 1.0, yy - 9.0, 4.0, 6.0, "#ffb36a")
        box(c, x + 2.0, yy - 8.0, 2.0, 4.0, "#fff299")
      }
    }
    for i = 0.0; i < 61.0; i = i + 1.0 {
      let yy = y - 39.0 + i * 0.11 + 11.0 * @math.sin(i / 19.42)
      box(c, i + 6.0, yy, 1.0, 2.0, "#281731")
      if i % 3.0 == 0.0 {
        box(c, i + 6.0, yy, 1.0, 1.0, "#a0563c")
      }
    }
    c.restore()
  }
  let far = s.layer(0.19)
  for i = 0.0; i < 2.0; i = i + 1.0 {
    let x = s.at(if i != 0 { 0.87 } else { 0.36 })
    let yy = round(y * 0.79) + 3.0
    polygon(
      far,
      [x - 11.0, yy, x + 12.0, yy, x + 6.0, yy + 4.0, x - 6.0, yy + 4.0],
      "#78315d",
    )
    polygon(far, [x - 9.0, yy - 1.0, x, yy - 16.0, x, yy - 1.0], "#ffe0ab")
    polygon(
      far,
      [x + 2.0, yy - 16.0, x + 10.0, yy - 2.0, x + 2.0, yy - 1.0],
      "#cd6761",
    )
    box(far, x, yy - 18.0, 1.0, 20.0, "#722d4b")
  }
}
