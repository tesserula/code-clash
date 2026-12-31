///|
/// Layer the aurora behind the two mountain ranges. Snow crosses the
/// valley faster than the distant trees move.
fn arctic(s : Scene) -> Unit {
  let c = s.layer(0.0)
  let w = s.span
  let y = s.y
  let rng = seeded(793.0)
  gradient(c, w, 0.0, y, ["#0a133b", "#10245c", "#3f70af", "#309ab7"])
  for i = 0.0; i < w; i = i + 2.0 {
    let f = (i - s.pad) / s.view
    let t = 24.0 + @math.sin(f * 7.0) * 16.0 + @math.cos(f * 4.0) * 22.0
    let b = round(y * 0.415 + t)
    let a = (24.0 + 12.0 * @math.cos(f * 7.0) + 28.0 * rng()).floor()
    let g = c.linear(b - a * 1.55, b)
    g.stop(0.0, "#30ffdd00")
    g.stop(0.7, "#28f3bc48")
    g.stop(1.0, "#2cf2b782")
    tint(c, i, b - a * 1.55, 2.0, a * 1.55, g)
    box(c, i, b, 2.0, 2.0, "#54fcba58")
  }
  sky_dots(c, w, y * 0.76, ["#83baff", "#d4ffff", "#6485cc"], 90.0)
  let moon_x = s.at(0.19)
  let moon_y = y * 0.357
  halo(c, moon_x, moon_y, 54.0, "#bfeeff9a")
  disk(c, moon_x, moon_y, 19.0, "#dcfffd")
  disk(c, moon_x - 5.0, moon_y - 6.0, 4.0, "#b5e1f2")
  disk(c, moon_x - 10.0, moon_y + 4.0, 3.0, "#b5e1f2")
  aurora(s)
  for j = 0.0; j < 2.0; j = j + 1.0 {
    let c = s.layer(if j != 0 { 0.238 } else { 0.117 })
    let mut i = -55.0
    while i < w + 90.0 {
      let m = 48.0 + (rng() * 52.0).floor()
      let start = y - (1.0 - j * 0.32) * (73.0 + rng() * 45.0)
      polygon(
        c,
        [i - m, y, i, start, i + m, y],
        if j != 0 {
          "#19416e"
        } else {
          "#355898"
        },
      )
      polygon(
        c,
        [i, start, i - 8.0, y, i + m, y],
        if j != 0 {
          "#255786"
        } else {
          "#5980b8"
        },
      )
      polygon(
        c,
        [
          i,
          start,
          i - m * 0.42,
          start + (y - start) * 0.42,
          i - 8.0,
          start + 24.0,
          i - 2.0,
          start + 33.0,
          i + 6.0,
          start + 17.0,
          i + m * 0.39,
          start + (y - start) * 0.39,
        ],
        if j != 0 {
          "#85cde7"
        } else {
          "#b0e1fa"
        },
      )
      i += m + (rng() * 34.0).floor()
    }
    haze(
      c,
      w,
      y,
      if j != 0 {
        78.0
      } else {
        105.0
      },
      if j != 0 {
        "#68bbec"
      } else {
        "#4984db"
      },
    )
  }
  let c = s.layer(0.37)
  for i = 0.0; i < w; i = i + (6.0 + rng() * 13.0) {
    snow_tree(c, i, y - 3.0, 22.0 + (rng() * 28.0).floor())
  }
  let c = s.layer(0.482)
  let house = s.at(0.62)
  box(c, house - 21.0, y - 34.0, 42.0, 34.0, "#1a284a")
  box(c, house + 7.0, y - 56.0, 7.0, 23.0, "#1a2541")
  polygon(
    c,
    [house - 29.0, y - 25.0, house, y - 55.0, house + 29.0, y - 25.0],
    "#0f2346",
  )
  beam(c, house - 29.0, y - 31.0, house - 2.0, y - 57.0, 5.0, "#8bcade")
  beam(c, house - 2.0, y - 57.0, house + 24.0, y - 31.0, 5.0, "#ccfff1")
  for d in [-1.0, 1.0] {
    let x = house + d * 12.0
    halo(c, x, y - 19.0, 16.0, "#ffa5468f")
    box(c, x - 5.0, y - 24.0, 10.0, 11.0, "#ffcb65")
    box(c, x - 1.0, y - 24.0, 1.0, 11.0, "#894d38")
    box(c, x - 5.0, y - 19.0, 10.0, 1.0, "#c1743f")
  }
  s.live(0.482, (c, t) => {
    for i = 0.0; i < 6.0; i = i + 1.0 {
      let dy = (t * 9.0 + i * 7.0) % 42.0
      c.alpha(0.61 - dy * 0.014)
      disk(
        c,
        house + 11.0 + dy * 0.5 + @math.sin(i + t) * 4.0,
        y - 60.0 - dy,
        3.0 + dy * 0.12,
        "#c2dbff",
      )
    }
  })
  let c = s.layer(0.666)
  for i = 0.0; i < 2.0; i = i + 1.0 {
    snow_tree(c, if i != 0 { w - s.pad - 26.0 } else { s.pad + 22.0 }, y, 98.0)
    snow_tree(c, if i != 0 { w - s.pad - 6.0 } else { s.pad + 2.0 }, y, 76.0)
    snow_tree(c, if i != 0 { w - s.pad - 52.0 } else { s.pad + 54.0 }, y, 49.0)
  }
  for x = 0.0; x < w; x = x + (9.0 + (rng() * 12.0).floor()) {
    disk(c, x, y - 9.0, 10.0 + rng() * 12.0, "#8bd3ed", ratio=0.34)
  }
  platform(
    s,
    rng,
    ["#f0fffe", "#88f4ff", "#3cb6ed", "#175b9c", "#0c477c", "#081836"],
    "ice",
    3,
  )
  let snow = flecks(w, y, 473.0, 80.0)
  s.live(0.8, (c, t) => {
    for (x, yy, n) in snow {
      let snow_x = (x + t * 6.0 + 5.0 * @math.cos(t * 2.0 + n)) % w
      let snow_y = (yy + t * (8.0 + n * 0.64)) % y
      box(
        c,
        snow_x,
        snow_y,
        1.0 + n / 24.0,
        1.0 + n / 25.0,
        if n < 6.0 {
          "#82bce3"
        } else {
          "#cdfffc"
        },
      )
    }
  })
}

///|
fn snow_tree(c : Context, x : Double, y : Double, h : Double) -> Unit {
  box(c, x - 2.0, y - h, 4.0, h, "#122953")
  for i = 0.0; i < 4.0; i = i + 1.0 {
    let yy = round(y - h + i * h * 0.175)
    let r = round(h * (0.12 + 0.04 * i))
    let bt = round(yy + 0.34 * h)
    polygon(c, [x, yy, x + r, bt, x - r, bt], "#143c69")
    polygon(
      c,
      [x, yy, x + r * 0.66, bt - 3.0, x, bt - 6.0, x - r, bt],
      "#1a6184",
    )
    polygon(
      c,
      [x, yy, x + r * 0.65, bt - 5.0, x, bt - 10.0, x - r * 0.73, bt - 4.0],
      "#a2deea",
    )
  }
}

///|
fn aurora(s : Scene) -> Unit {
  let w = s.span
  let y = s.y
  s.live(0.054, (c, t) => {
    for i = 0.0; i < w; i = i + 3.0 {
      let u = (i - s.pad) / s.view
      let a = y * 0.385 +
        @math.sin(u * 8.0 - t * 0.38) * 8.0 +
        @math.sin(u * 4.0 + 2.8) * 18.0
      let len = 11.0 +
        8.0 * @math.sin(i * 0.048 + t * 0.52) +
        7.0 * (1.0 + @math.cos(i * 0.2))
      c.alpha(
        0.46 +
        0.24 * @math.sin(i * 0.04 - t * 0.87) +
        0.13 * @math.sin(u * 7.0 + t),
      )
      box(c, i, a - len, 3.0, len, "#52ece923")
      box(c, i, a - len * 0.41, 3.0, len * 0.41, "#4fecee24")
      box(c, i, a, 3.0, 1.0, "#acfff785")
    }
  })
  let c = s.layer(0.745)
  for i = 0.0; i < 2.0; i = i + 1.0 {
    c.save()
    c.translate(if i != 0 { w - s.pad } else { s.pad }, y - 12.0)
    if i != 0 {
      c.scale(-1.0, 1.0)
    }
    for j = 0.0; j < 4.0; j = j + 1.0 {
      let dx = 15.0 * j - 9.0
      let h = [33.0, 18.0, 11.0, 9.0][j.to_int()]
      polygon(
        c,
        [
          dx - 8.0,
          0.0,
          dx - 8.0,
          -h + 6.0,
          dx + 2.0,
          -h,
          dx + 11.0,
          -6.0,
          dx + 5.0,
          2.0,
        ],
        "#2466a1",
      )
      polygon(
        c,
        [dx, -3.0, dx + 2.0, -h, dx + 11.0, -6.0, dx + 5.0, 2.0],
        "#64c9de",
      )
      polygon(
        c,
        [
          dx - 8.0,
          -h + 6.0,
          dx + 2.0,
          -h,
          dx + 4.0,
          -h + 5.0,
          dx - 3.0,
          -h + 10.0,
        ],
        "#c1f5fc",
      )
    }
    c.restore()
  }
}
