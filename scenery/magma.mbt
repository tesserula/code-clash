///|
/// The volcano and its plume share a plane. Lava and sparks have their
/// own depths in front of the distant peaks.
fn magma(s : Scene) -> Unit {
  let c = s.layer(0.0)
  let w = s.span
  let y = s.y
  let rng = seeded(794.0)
  gradient(c, w, 0.0, y, ["#190f26", "#421428", "#8f242a", "#fb6317"])
  sky_dots(c, w, y * 0.59, ["#d66b54", "#fb9d65", "#993a37"], 741.0)
  let cx = round(w * 0.5)
  let summit = round(y * 0.5)
  halo(c, cx, summit, 116.0, "#ff63189a")
  let c = s.layer(0.09)
  let far = seeded(903.0)
  for x = 0.0; x < w; x = x + 12.0 {
    let z = round(51.0 + 22.0 * far() + 28.0 * @math.sin(x * 0.04))
    polygon(
      c,
      [x - 45.0, y, x - 6.0, y - z, x + 4.0, y - z + 7.0, x + 61.0, y],
      "#632033",
    )
    polygon(c, [x - 46.0, y, x - 6.0, y - z, x - 18.0, y - z + 41.0], "#872636")
  }
  haze(c, w, y, 96.0, "#e43927")
  let c = s.layer(0.175)
  for i = 0.0; i < 22.0; i = i + 1.0 {
    let u = rng() * 3.141592653589793
    let v = rng() * 72.0
    disk(
      c,
      cx + v * @math.cos(u),
      summit - v * @math.sin(u) * 0.65,
      8.0 + v * 0.15,
      if rng() > 0.45 {
        "#411625"
      } else {
        "#521728"
      },
      ratio=0.69,
    )
  }
  for i = 0.0; i < 24.0; i = i + 1.0 {
    let x = round(cx - 28.0 + rng() * 57.0)
    let yy = round(summit - 22.0 * rng() * rng())
    box(
      c,
      x,
      yy,
      3.0 + (rng() * 11.0).floor(),
      summit - yy + 3.0,
      if rng() > 0.4 {
        "#f95122"
      } else {
        "#ff9f32"
      },
    )
  }
  polygon(
    c,
    [
      cx - 160.0,
      y,
      cx - 59.0,
      summit + 35.0,
      cx - 32.0,
      summit,
      cx + 33.0,
      summit + 2.0,
      cx + 85.0,
      summit + 60.0,
      cx + 185.0,
      y,
    ],
    "#311126",
  )
  for i = 0.0; i < 10.0; i = i + 1.0 {
    let x = round(cx - 30.0 + i * 7.0)
    let run = (x - cx) * 1.65
    let width = if i % 2.0 != 0 { 5.0 } else { 10.0 }
    let mut dx = x
    for yy = summit; yy < y; yy = yy + 1.0 {
      dx += run / (y - summit) + rng() * 1.4 - 0.7
      box(c, dx, yy, width, 1.0, "#811e25")
      if i % 3.0 != 0 {
        box(c, dx + 1.0, yy, width * 0.7, 1.0, "#f84516")
        box(c, dx + 2.0, yy, 2.0, 1.0, "#ffb527")
      }
    }
  }
  box(c, cx - 32.0, summit, 66.0, 4.0, "#ffb42e")
  box(c, cx - 25.0, summit, 49.0, 2.0, "#fff28e")
  haze(c, w, y, 67.0, "#ad281b")
  volcano(s, cx, summit)
  let c = s.layer(0.316)
  for i = 0.0; i < w; i = i + 3.0 {
    let height = round(25.0 + @math.sin(i * 0.048) * 14.0 + rng() * 7.0)
    box(c, i, y - height, 3.0, height, "#2e1322")
    box(c, i, y - height, 3.0, 2.0, "#811c26")
  }
  let c = s.layer(0.427)
  gradient(c, w, y - 31.0, y, ["#d04126", "#fb6821", "#ffbe34"])
  box(c, 0.0, y - 31.0, w, 1.0, "#ff9333")
  let c = s.layer(0.563)
  for i = 0.0; i < 2.0; i = i + 1.0 {
    c.save()
    if i != 0 {
      c.translate(w, 0.0)
      c.scale(-1.0, 1.0)
    }
    c.translate(s.pad, 0.0)
    box(c, -s.pad, y - 145.0, s.pad, 145.0, "#220d20")
    for j = 0.0; j < 3.0; j = j + 1.0 {
      let x = [-4.0, 41.0, 80.0][j.to_int()]
      let bar_y = y - [123.0, 89.0, 64.0][j.to_int()]
      let width = 34.0 - j * 5.0
      box(c, x, bar_y, width, y - bar_y, "#210f1f")
      box(c, x - 3.0, bar_y - 4.0, width + 6.0, 6.0, "#3a1c28")
      box(c, x + 2.0, bar_y + 7.0, width - 4.0, 4.0, "#7b2433")
      box(c, x + width - 3.0, bar_y + 2.0, 3.0, y - bar_y, "#6e1924")
      for k = 0.0; k < 3.0; k = k + 1.0 {
        box(c, x + 6.0 + k * 5.0, bar_y + 19.0, 2.0, 14.0, "#a82522")
        box(c, x + 6.0 + k * 5.0, bar_y + 22.0, 2.0, 8.0, "#ff8f28")
      }
    }
    polygon(
      c,
      [0.0, y - 40.0, 45.0, y - 18.0, 96.0, y - 14.0, 136.0, y, 0.0, y],
      "#130d19",
    )
    c.restore()
  }
  platform(
    s,
    rng,
    ["#ffd966", "#ff9117", "#cd4317", "#421c27", "#24101b", "#130e20"],
    "lava",
    4,
  )
  s.live(0.427, (c, t) => {
    for i = 0.0; i < 64.0; i = i + 1.0 {
      let p = (i * 47.0 + t * (i % 6.0 + 1.0) * 1.6) % w
      box(
        c,
        p,
        y - 30.0 + i % 17.0,
        4.0 + (9.0 * @math.cos(i + t)).abs(),
        i % 2.0 + 1.0,
        if i % 4.0 != 0 {
          "#ff9b24"
        } else {
          "#ffde62"
        },
      )
    }
  })
  let embers = flecks(w, y, 383.0, 77.0)
  s.live(0.74, (c, t) => {
    for (x, yy, n) in embers {
      let y0 = y - (y - yy + t * (7.0 + n)) % y
      box(
        c,
        x + 5.0 * @math.sin(t + n),
        y0,
        if n > 12.0 {
          2.0
        } else {
          1.0
        },
        if n > 10.0 {
          3.0
        } else {
          1.0
        },
        if n > 11.0 {
          "#ffbc45"
        } else {
          "#f34822"
        },
      )
    }
  })
}

///|
fn volcano(s : Scene, x : Double, y : Double) -> Unit {
  let debris = flecks(55.0, 20.0, 47.0, 32.0)
  s.live(0.175, (c, t) => {
    halo(c, x, y - 10.0, 56.0 + 3.0 * @math.sin(t * 4.0), "#ff5b1764")
    for (u, v, k) in debris {
      let q = (t * (0.72 + v * 0.013) + k) % 1.0
      let yy = y - 4.0 * q * (1.0 - q) * (13.0 + v)
      box(
        c,
        x + u - 28.0 + (u - 29.0) * 0.63 * q,
        yy,
        1.0 + k * 0.1,
        1.0 + v * 0.12,
        if q < 0.43 {
          "#ffed65"
        } else {
          "#ff7725"
        },
      )
    }
  })
  let c = s.layer(0.763)
  for j = 0.0; j < 2.0; j = j + 1.0 {
    c.save()
    if j != 0 {
      c.translate(s.span, 0.0)
      c.scale(-1.0, 1.0)
    }
    for i = 0.0; i < 11.0; i = i + 1.0 {
      let x = s.pad - 57.0 + i * 12.0
      let yy = s.y - 83.0 + 4.0 * i + @math.sin(i * 3.4 + 1.4) * 9.0
      polygon(
        c,
        [
          x - 4.0,
          s.y,
          x,
          yy + 2.0,
          x + 9.0,
          yy,
          x + 15.0,
          yy + 4.0,
          x + 14.0,
          s.y,
        ],
        "#230e21",
      )
      polygon(
        c,
        [x + 9.0, yy, x + 15.0, yy + 4.0, x + 14.0, s.y, x + 8.0, s.y],
        "#591624",
      )
      box(c, x + 2.0, yy, 11.0, 2.0, "#99241b")
      box(c, x + 12.0, yy + 4.0, 2.0, 14.0, "#aa3319")
    }
    c.restore()
  }
}
