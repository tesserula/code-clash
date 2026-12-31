///|
fn fx_lightning(
  c : Context,
  x : Double,
  y : Double,
  color : String,
  shift : Double,
) -> Unit {
  let mut old = 0.0
  for i = 0.0; i < 9; i = i + 1 {
    let k = if i == 8 {
      0.0
    } else {
      px(@math.sin(i * 6.43 + shift * 1.4 + i * 4.1) * 11)
    }
    let y0 = y + i * 17
    polygon(
      c,
      [x + old - 7, y0, x + old + 6, y0, x + k + 7, y0 + 17, x + k - 6, y0 + 17],
      color,
    )
    polygon(
      c,
      [x + old - 3, y0, x + old + 2, y0, x + k + 3, y0 + 17, x + k - 2, y0 + 17],
      fx_white,
    )
    old = k
  }
}

///|
/// Telegraph delayed attacks at their world coordinates before activation.
fn fx_warning(
  c : Context,
  p : @engine.Bolt,
  x : Double,
  y : Double,
  color : String,
) -> Unit {
  c.save()
  c.alpha(0.6 + 0.32 * @math.sin(p.delay.to_double() * 0.65))
  match p.style {
    "delay" | "steps" => {
      let w = px(p.r + 3)
      box(c, x - w, -3, w * 2, 3, color)
      box(c, x - w - 1, -7, 2, 6, fx_white)
      box(c, x + w, -7, 2, 6, fx_white)
      if p.style == "delay" {
        @scenery.spark(c.scene(), x, -111, 5, color, true)
        polygon(c, [x - 6, -32, x + 6, -32, x, -22], fx_yellow)
      }
    }
    "beam" => box(c, p.source, y, p.dir.to_double() * 460, 1, color)
    "portal" => fx_ring(c, x, y, 16, color, width=3)
    _ => ()
  }
  c.restore()
}

///|
fn spell(c : Context, p : @engine.Bolt, m : @engine.Match) -> Unit {
  let owner = m.players[p.owner].id
  let color = @engine.roster[owner].color
  let style = p.style
  let x = px(p.x)
  let y = -px(p.y)
  let a = p.age.to_double()
  let d = p.dir.to_double()
  if p.delay > 0 {
    fx_warning(c, p, x, y, color)
    return
  }
  c.save()
  c.translate(x, y)
  c.scale(d, 1)
  if p.ex && style != "beam" && style != "delay" && style != "steps" {
    c.scale(1.2, 1.2)
  }
  if p.vx != 0 && style != "meteor" {
    c.save()
    c.alpha(0.48)
    let trail = if p.returning { 1.0 } else { -1.0 }
    polygon(
      c,
      [0, -p.h * 0.76, 0, p.h * 0.75, trail * (if p.ex { 66 } else { 38 }), 0],
      color,
    )
    box(c, trail * 30, -10, trail * 11, 2, color)
    box(c, trail * 21, 9, trail * 17, 1, fx_white)
    c.restore()
  }
  match style {
    "wheel" => fx_gear(c, p.age, p.ex)
    "clone" => {
      c.alpha(0.76)
      fighter(c, owner, "walk", p.age / 2, 0, 23, size=0.6)
    }
    "beam" => {
      box(c, -215, -p.h, 445, p.h * 2, color)
      box(c, -215, -p.h * 0.5, 445, p.h, fx_white)
      for i in 0..<14 {
        let y = if i % 2 != 0 { p.h + 4 } else { -p.h - 4 }
        box(
          c,
          (-205 + (p.age * 12 + i * 33) % 427).to_double(),
          y,
          17,
          2,
          fx_acid,
        )
      }
    }
    "delay" => {
      for i in [-1.0, 0.0, 1.0] {
        fx_lightning(
          c,
          i * 11,
          -80,
          if i == 0 {
            fx_white
          } else {
            color
          },
          a + i,
        )
      }
      disk(c, 0, 68, 28, fx_white, ratio=0.25)
    }
    "steps" => {
      let h = p.h * 2.45
      polygon(
        c,
        [
          -22,
          p.h,
          -17,
          -12,
          -11,
          0,
          -8,
          -h * 0.78,
          0,
          -h * 0.45,
          8,
          -h * 0.65,
          12,
          0,
          19,
          -h * 0.25,
          22,
          p.h,
        ],
        color,
      )
      polygon(c, [-15, p.h, -5, -13, 2, 1, 10, -29, 16, p.h], fx_yellow)
      disk(c, 1, p.h - 5, 16, fx_white, ratio=0.45)
    }
    "meteor" => {
      polygon(c, [-41, -54, -19, 0, 14, 5, -9, -46, -14, -23], color)
      disk(c, 0, 0, 19, color)
      disk(c, 0, 0, 15, fx_white)
      disk(c, 7, -5, 13, "#4840b5")
      @scenery.spark(c.scene(), 6, -9, 3, fx_yellow, true)
    }
    "quake" => {
      polygon(c, [-32, 11, 6, -16, 8, -7, 19, -19, 25, 11], color)
      polygon(c, [-20, 10, 16, -10, 17, 10], fx_white)
      box(c, -30, -5, 6, 4, color)
    }
    "sand" =>
      for i = 0.0; i < 12; i = i + 1 {
        let w = 10.0 + i + 4.0 * @math.sin(a * 0.43 + i * 0.7)
        let q = 4.0 * @math.cos(a * 0.2 + i * 0.46)
        box(
          c,
          -w + q,
          28.0 - i * 5,
          w * 2,
          3,
          if i % 3 != 0 {
            color
          } else {
            fx_white
          },
        )
        box(c, q + w + 3, 28.0 - i * 5, 4, 3, fx_yellow)
      }
    "drain" => {
      polygon(c, [-15, -4, -8, -13, 8, -13, 15, -4, 0, 14], fx_white)
      polygon(c, [-12, -3, -6, -11, 6, -11, 12, -3, 0, 11], color)
      polygon(c, [-8, -4, 0, 9, 3, -4], fx_hot)
      @scenery.spark(c.scene(), 5, -8, 3, fx_white, false)
    }
    "homing" | "tri" | "fangs" => {
      c.rotate(@math.atan2(p.vy, p.vx * d))
      polygon(c, [-17, -9, 16, 0, -17, 10, -9, 0], color)
      polygon(
        c,
        [-10, -4, 14, 0, -10, 4, -5, 0],
        if style == "fangs" {
          fx_yellow
        } else {
          fx_white
        },
      )
    }
    _ => {
      let col = if style == "spread" {
        ["#8bfd4f", "#ff4756", "#cb59ff"][p.tag]
      } else {
        color
      }
      let r = p.r + (if p.age % 4 == 0 { 2 } else { 0 })
      disk(c, 0, 0, r, col)
      disk(c, 2, 0, r * 0.62, fx_white)
      if style == "bounce" {
        c.rotate(a * 0.32)
        box(c, -6, -1, 12, 3, fx_ink)
        box(c, -1, -6, 3, 12, fx_ink)
      }
      if style == "lazy" || style == "portal" {
        fx_ring(c, 0, 0, r + 4, col)
      }
    }
  }
  c.restore()
}
