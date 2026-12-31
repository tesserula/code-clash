///|
let fx_white = "#fffdec"

///|
let fx_yellow = "#fff445"

///|
let fx_hot = "#ff7624"

///|
let fx_aqua = "#5affe2"

///|
let fx_acid = "#ceff29"

///|
let fx_ink = "#001916"

///|
let fx_pi = 3.141592653589793

///|
let fx_tau = 6.283185307179586

///|
fn polygon(c : Context, points : Array[Double], color : String) -> Unit {
  @scenery.polygon(c.scene(), points, color)
}

///|
fn disk(
  c : Context,
  x : Double,
  y : Double,
  r : Double,
  color : String,
  ratio~ : Double = 1,
) -> Unit {
  @scenery.disk(c.scene(), x, y, r, color, ratio~)
}

///|
fn fx_ray(
  c : Context,
  x : Double,
  y : Double,
  a : Double,
  start : Double,
  tip : Double,
  width : Double,
  color : String,
) -> Unit {
  let dx = @math.cos(a)
  let dy = @math.sin(a)
  polygon(
    c,
    [
      x + dx * tip,
      y + dy * tip,
      x + dx * start + dy * width,
      y + dy * start - dx * width,
      x + dx * start - dy * width,
      y + dy * start + dx * width,
    ],
    color,
  )
}

///|
fn fx_ring(
  c : Context,
  x : Double,
  y : Double,
  r : Double,
  color : String,
  width~ : Double = 1,
) -> Unit {
  for i = 0.0; i < r * 5; i = i + 1 {
    let a = fx_tau * i / (r * 5)
    box(c, x + @math.cos(a) * r, y + @math.sin(a) * r, width, width, color)
  }
}

///|
/// The shock front expands asymmetrically in the direction of the blow.
fn Effect::pressure(self : Effect, c : Context, t : Double) -> Unit {
  let e = self.event
  let shield = e.name == "parry" || e.name == "block"
  let r = @scenery.seeded(self.seed + 413)
  let power = weight(e)
  let radius = (0.65 + power * 0.38) *
    (19.0 + 88.0 * (1.0 - (1.0 - t) * (1.0 - t)))
  let tint = if shield {
    fx_aqua
  } else if e.finisher {
    fx_hot
  } else {
    self.color
  }
  c.save()
  c.translate(px(e.x), px(-e.y))
  c.scale(e.dir.to_double(), 1)
  if t < 0.44 && power > 0.39 {
    c.alpha((0.8 - t * 1.76).min(1))
    let q = 1.0 - t * 2
    for i in 0..<11 {
      let a = (r() - 0.5) * 2.41
      let start = 20.0 + 36.0 * t
      fx_ray(
        c,
        0,
        0,
        a,
        start,
        start + (r() * 47 + 21) * power * q,
        (2.0 + 3.0 * r()) * q,
        if i % 4 != 0 {
          tint
        } else {
          fx_white
        },
      )
    }
  }
  if power > 0.52 {
    c.alpha(@math.pow(1.0 - t, 1.45) * (if shield { 1.0 } else { 0.94 }))
    for inner in [false, true] {
      let x1 = radius * (if inner { 0.39 } else { 0.68 })
      let height = radius * (if inner { 0.75 } else { 0.81 })
      let w = px((1.0 - t) * (if inner { 2 } else { 4 })).max(1)
      for i = -0.9; i <= 0.9; i = i + 1.0 / height {
        let x = px(x1 * (1.0 - i * i).sqrt() + (if inner { -11 } else { 4 }))
        let y = px(height * i)
        if inner && @math.sin(y * 0.21 + t * 7) < 0.48 {
          continue
        }
        box(c, x, y, w, 1, if inner { fx_white } else { tint })
        if !inner {
          box(c, x + w, y, 1, 1, fx_white)
        }
      }
    }
  }
  c.restore()
}

///|
/// A parry flashes a hollow hexagon plus an extra ring. Guard flashes only
/// the hexagon, leaving the player visible through its transparent center.
fn fx_shield(
  c : Context,
  x : Double,
  y : Double,
  t : Double,
  parry : Bool,
) -> Unit {
  let r = 11.0 + 36.0 * (1.0 - (1.0 - t) * (1.0 - t))
  c.save()
  c.alpha(1.0 - t)
  for j in 0..<6 {
    let a = j.to_double() * fx_pi / 3
    let b = (j + 1).to_double() * fx_pi / 3
    let ax = @math.cos(a)
    let ay = @math.sin(a)
    let bx = @math.cos(b)
    let by = @math.sin(b)
    polygon(
      c,
      [
        x + ax * r * 0.78,
        y + ay * r,
        x + bx * r * 0.78,
        y + by * r,
        x + bx * (r - 3) * 0.78,
        y + by * (r - 3),
        x + ax * (r - 3) * 0.78,
        y + ay * (r - 3),
      ],
      if j % 2 != 0 {
        fx_aqua
      } else {
        fx_white
      },
    )
  }
  if parry {
    fx_ring(c, x, y, r + 12, fx_white)
  }
  c.restore()
}

///|
fn Effect::impact(self : Effect, c : Context, t : Double) -> Unit {
  let e = self.event
  let shield = e.name == "parry" || e.name == "block"
  let x = e.x
  let y = -e.y
  if shield {
    fx_shield(c, x, y, t, e.name == "parry")
  }
  if t > 0.59 {
    return
  }
  let r = @scenery.seeded(self.seed)
  let s = if e.finisher {
    1.22
  } else if e.light {
    0.65
  } else if e.ex {
    1.18
  } else if !shield && e.damage < 9 {
    0.74
  } else {
    1.0
  }
  let color = if shield {
    fx_aqua
  } else if e.armor {
    "#ffd159"
  } else {
    fx_yellow
  }
  let spike = (1.0 - t * 1.6) * s
  let punch = if shield { 0.71 } else { 1.0 }
  for i in 0..<15 {
    let a = i.to_double() * 2.4 + 0.18
    let toward_face = @math.sin(a) < -0.22 &&
      @math.cos(a) * e.dir.to_double() > 0.26
    let base = (22.0 + r() * 24) *
      punch *
      (if i % 3 != 0 { 1.0 } else { 1.28 }) *
      s *
      (if toward_face { 0.51 } else { 1.0 })
    let width = spike * (if i % 2 != 0 { 5.5 } else { 7.5 })
    let len = (0.91 + 0.19.min(t * 1.59)) * base
    let start = base * t * 0.88
    if !e.light && t < 0.26 {
      fx_ray(c, x, y, a, start, len + 2, width + 1, "#40212c9e")
    }
    fx_ray(
      c,
      x,
      y,
      a,
      start,
      len,
      width,
      if i % 4 != 0 {
        color
      } else {
        self.color
      },
    )
    if t < 0.37 {
      fx_ray(c, x, y, a, start, len * 0.72, width * 0.67, fx_white)
    }
  }
  if t < 0.4 {
    disk(c, x, y, 17.0 * spike, color)
    disk(c, x, y, 13.0 * spike, fx_white)
    if e.finisher || e.ex {
      fx_ring(c, x, y, 20.0 + t * 93, fx_white, width=2)
    }
  }
}

///|
fn Effect::sparks(self : Effect, c : Context, t : Double) -> Unit {
  let e = self.event
  let r = @scenery.seeded(self.seed + 3159)
  let shield = e.name == "block" || e.name == "parry" || e.armor
  let shatter = e.name == "break"
  let n = if shatter {
    23
  } else if e.ex || e.finisher {
    32
  } else if e.light {
    10
  } else {
    21
  }
  let size = if e.light { 0.72 } else if e.ex { 1.35 } else { 1.0 }
  let fade = 1.0 - t
  let f = 1.0 - @math.pow(fade, 1.48)
  let colors = if shatter {
    [fx_aqua, "#72baff", fx_white]
  } else if shield {
    [fx_aqua, fx_white, self.color]
  } else {
    [fx_yellow, fx_white, self.color, fx_hot, fx_aqua]
  }
  for j in 0..<n {
    let a = r() * fx_tau
    let dist = (18.0 + r() * 58) * size * (0.16 + 0.84 * f)
    let drift = e.dir.to_double() *
      (if shield { -1 } else { 1 }) *
      ((9.0 + r() * 21) * f)
    let x = e.x + @math.cos(a) * dist + drift
    let y0 = -e.y + (@math.sin(a) - 0.33) * dist + 48.0 * t * t
    let y = if y0 > 0 { -y0 * 0.33 } else { y0 }
    let col = colors[j % colors.length()]
    let width = (2.0 + r() * 3.1) * fade.sqrt()
    if width < 0.77 {
      continue
    }
    if shatter {
      let k = width * 1.66
      let dx = k * @math.cos(j.to_double() + t * 7)
      polygon(c, [x, y - k, x + dx, y + k * 0.34, x - dx * 0.66, y + k], col)
    } else if j % 4 == 0 {
      fx_ray(c, x, y, a, 0, width * 3.4, width * 0.64, col)
    } else if j % 4 == 1 && t > 0.2 {
      @scenery.spark(c.scene(), x, y, px(width * 0.72), col, false)
    } else {
      box(c, x, y, width, width, col)
    }
  }
}

///|
/// Grass, neon, timber, ice and lava fragments share a ballistic path.
let fx_soils : ReadOnlyArray[ReadOnlyArray[String]] = [
  ["#b7ff55", "#69bf3a", "#e3ffad"],
  ["#fc78cb", "#7888f5", "#fbe9ff"],
  ["#ffb062", "#a65837", "#ffe695"],
  ["#dcfaff", "#72c6e2", "#ffffff"],
  ["#ffbf27", "#ff571c", "#fffc95"],
]

///|
fn Effect::debris(
  self : Effect,
  c : Context,
  t : Double,
  stage : Int32,
) -> Unit {
  let e = self.event
  let rng = @scenery.seeded(self.seed)
  let palette = fx_soils.get(stage).unwrap_or(fx_soils[0])
  let wall = e.name == "wall"
  let size = if e.slam || wall {
    1.46
  } else if e.name == "dash" {
    1.13
  } else {
    0.82
  }
  let dist = 1.0 - (1.0 - t) * (1.0 - t)
  c.save()
  c.translate(px(e.x), if wall { -px(e.y) } else { 0 })
  if wall {
    c.rotate(e.dir.to_double() * fx_pi * 0.5)
  }
  if e.slam || wall {
    let r = (15.0 + dist * 56) * size
    c.alpha(@math.pow(1.0 - t, 1.46))
    for k in [-1.0, 1.0] {
      polygon(
        c,
        [k * r, 0, k * r * 0.39, 3, k * r * 0.45, 0, k * r * 0.31, -4],
        palette[2],
      )
      polygon(
        c,
        [
          k * 19,
          -1,
          k * (25.0 + 27.0 * dist),
          -21.0 * dist,
          k * (27.0 + 17.0 * dist),
          0,
        ],
        palette[0],
      )
    }
  }
  let count = if e.slam { 24 } else { 11 }
  for j in 0..<count {
    let d = if j % 2 != 0 { 1.0 } else { -1.0 }
    let x = d * (12.0 + rng() * 35 * dist * size)
    let h = -(6.0 + rng() * 20) * 4 * t * (1.0 - t) * size
    let w = (2.0 + rng() * 5) * (1.0 - t)
    c.alpha(0.9 * (1.0 - t))
    if j % 3 != 0 {
      box(c, x, h - 2, w, 2.0 + (j % 3).to_double(), palette[j % 3])
    } else if t < 0.72 {
      disk(c, x, h * 0.19 - 1, (w * 1.38).max(1), palette[2], ratio=0.51)
    }
  }
  c.restore()
}
