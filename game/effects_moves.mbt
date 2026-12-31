///|
extern "js" fn Context::current_alpha(self : Context) -> Double = "c=>c.globalAlpha"

///|
/// Draw both edges of an arc as one closed outline. The lower part of the arc
/// is flatter so the blade stays within the fighting plane.
fn swoosh(
  c : Context,
  x : Double,
  y : Double,
  d : Double,
  size : Double,
  t : Double,
  color : String,
  kind~ : String = "flat",
) -> Unit {
  let alpha = c.current_alpha()
  c.save()
  c.translate(px(x), px(y))
  c.scale(d, 1)
  let high = kind == "upper"
  c.alpha(alpha * (1.0 - t * 0.54))
  let points : Array[Double] = []
  for k, tint in [fx_yellow, color, fx_white] {
    points.clear()
    let radius = (size - k.to_double() * 5) * (1.0 + t * 0.08)
    let width = if k == 1 { 7.0 } else { 3.0 }
    for i in 0..<38 {
      let f = (if i <= 18 { i } else { 37 - i }).to_double() / 18
      let a = if high {
        1.8 - t * 1.9 - f * 1.68
      } else {
        -1.34 + t * 1.1 + f * 1.72
      }
      let r = radius +
        (0.08 * radius - (if i <= 18 { 0.0 } else { width })) *
        @math.sin(f * fx_pi)
      let sy = @math.sin(a)
      let aspect = if sy > 0 {
        if size > 90 {
          0.375
        } else {
          0.52
        }
      } else if high {
        0.94
      } else {
        0.68
      }
      points.push(r * @math.cos(a))
      points.push(r * sy * aspect)
    }
    polygon(c, points, tint)
  }
  c.restore()
}

///|
fn moon_trail(
  c : Context,
  x : Double,
  y : Double,
  d : Double,
  t : Double,
) -> Unit {
  c.save()
  c.translate(px(x), px(y))
  c.scale(d, 1)
  c.translate(px(t * 14), 0)
  polygon(
    c,
    [
      0, -2, -42, -1, -86, -7, -119, -19, -138, -33, -128, -46, -103, -54, -68, -54,
      -89, -52, -110, -45, -117, -35, -108, -27, -65, -14,
    ],
    fx_aqua,
  )
  polygon(
    c,
    [
      -37, -6, -94, -10, -118, -19, -131, -27, -133, -35, -124, -41, -126, -33, -113,
      -26, -96, -20,
    ],
    fx_yellow,
  )
  polygon(
    c,
    [
      4, -6, -36, -8, -79, -20, -99, -31, -104, -38, -98, -44, -82, -46, -91, -40,
      -90, -34, -69, -22, -25, -10,
    ],
    fx_yellow,
  )
  polygon(
    c,
    [3, 0, -43, -3, -101, -20, -113, -26, -108, -20, -76, -10, -40, -2],
    fx_white,
  )
  polygon(c, [-63, -27, -75, -36, -105, -37, -83, -33], fx_aqua)
  for i in 0..<8 {
    box(
      c,
      (-74 - i * 8).to_double(),
      (-4 - i % 3 * 13 - i * 4).to_double(),
      11,
      1,
      if i % 3 == 0 {
        fx_white
      } else {
        "#ff4792"
      },
    )
  }
  c.restore()
}

///|
fn fx_sword(
  c : Context,
  x : Double,
  y : Double,
  d : Double,
  t : Double,
  color : String,
) -> Unit {
  c.save()
  c.translate(px(x), px(y))
  c.scale(d, 1)
  c.rotate(-1.35 + t * 1.92)
  polygon(
    c,
    [
      28, -4, 47, -5, 47, -16, 54, -16, 57, -10, 92, -9, 114, 0, 92, 9, 57, 10, 54,
      16, 47, 16, 47, 4, 28, 4,
    ],
    fx_ink,
  )
  polygon(c, [50, -7, 91, -7, 109, 0, 91, 7, 50, 7], fx_white)
  polygon(c, [52, -3, 91, -5, 109, 0, 90, 4, 51, 6], color)
  box(c, 29, -2, 19, 5, fx_yellow)
  box(c, 49, -14, 5, 28, fx_hot)
  box(c, 51, -13, 3, 26, fx_yellow)
  for i in [0.0, 1.0] {
    box(c, 60.0 + i * 10, -1, 7, 2, fx_white)
    box(c, 62.0 + i * 10, -3, 2, 7, fx_white)
  }
  c.restore()
}

///|
fn fx_strike(c : Context, p : @engine.Player, a : @engine.Move) -> Unit {
  let t = (a.f - a.start).to_double() / (a.active + 3).to_double()
  let x = p.x
  let y = -p.y - 35
  let d = p.dir.to_double()
  let col = @engine.roster[p.id].color
  if a.style == "slash" {
    fx_sword(c, x, y, d, t, col)
  }
  if a.kind == "heavy" ||
    a.kind == "finish" ||
    a.style == "upper" ||
    a.style == "slash" {
    let size = if a.style == "slash" { 99.0 } else { 72.0 }
    let kind = if a.style == "upper" || a.kind == "heavy" {
      "upper"
    } else {
      "flat"
    }
    swoosh(c, x, y, d, size, t, col, kind~)
  } else if a.drive != 0 {
    match a.style {
      "dash" => ()
      "steam" => {
        for i in 0..<11 {
          let z = ((a.f * 3 + i * 7) % 64).to_double()
          c.alpha(1.0 - z / 70)
          disk(
            c,
            x + d * (36.0 + z * 0.53 + @math.sin(i.to_double()) * 14),
            y - z + 9,
            7.0 + z * 0.11,
            if i % 4 != 0 {
              fx_white
            } else {
              fx_hot
            },
          )
        }
        c.alpha(1)
      }
      _ => {
        swoosh(c, x, y + 2, d, 75, t, col)
        for j in 0..<4 {
          box(
            c,
            x - d * (33 + j * 8).to_double(),
            y + (j * 8).to_double(),
            d * 29,
            2,
            if j % 2 != 0 {
              fx_yellow
            } else {
              col
            },
          )
        }
      }
    }
  } else if a.style == "" {
    box(c, x + 15.0 * d, y - 3, 31.0 * d, 2, fx_white)
    box(c, x + 25.0 * d, y + 5, 25.0 * d, 1, col)
  }
}

///|
/// Each variant of Rust's gear has twenty rotation frames, shared by the
/// projectile and the badge that spins off when Rust takes a heavy hit.
let fx_gears : Map[Int32, Surface] = Map([])

///|
fn fx_gear(c : Context, age : Int32, ex : Bool) -> Unit {
  let frame = age / 2 % 20
  let key = frame + (if ex { 20 } else { 0 })
  let gear = match fx_gears.get(key) {
    Some(gear) => gear
    None => {
      let gear = raster(44, 44, p => {
        p.group(22, 22, frame.to_double() * fx_pi / 10, () => {
          let color = if ex { fx_acid } else { fx_white }
          for i in 0..<18 {
            p.group(0, 0, i.to_double() * fx_pi / 9, () => {
              p.path("M-3 -16L0 -21L3 -16Z", color)
            })
          }
          p.ellipse(0, 0, 17, 17, color)
          p.ellipse(0, 0, 14, 14, fx_ink)
          p.path(
            "M-9 -9H4Q12 -9 9 -1L6 1L10 7H6L2 2H-2V5H1V9H-10V5H-7V-5H-9Z", color,
          )
          p.tile(-2, -5, 7, 4, fx_ink)
          for i in 0..<4 {
            p.group(0, 0, i.to_double() * fx_pi * 0.5, () => {
              p.ellipse(0, -15, 1.5, 1.5, fx_ink)
            })
          }
        })
      })
      fx_gears[key] = gear
      gear
    }
  }
  c.draw(gear, -22, -22)
}

///|
fn fx_emblem(
  c : Context,
  id : Int32,
  x : Double,
  y : Double,
  d : Double,
  t : Double,
) -> Unit {
  let character = @engine.roster[id]
  c.save()
  c.alpha(((1.0 - t) * 2.6).min(1))
  c.translate(px(x + (10.0 + t * 55) * d), px(-y - 12 - t * 135 + 91.0 * t * t))
  for offset in [-6.0, 0.0, 6.0] {
    polygon(
      c,
      [
        -d * 6,
        offset,
        -d * 17,
        offset + 4,
        -d * 31,
        offset + 15,
        -d * 17,
        offset + 2,
      ],
      if offset == 0 {
        fx_aqua
      } else {
        character.color
      },
    )
  }
  if character.id == "rust" {
    fx_gear(c, px(-d * t * 18 + 36).to_int(), false)
  } else {
    let w = (character.short.length() * 6 + 5).to_double()
    c.rotate(d * (0.3 - t * 0.8))
    box(c, -w / 2 - 1, -7, w + 2, 15, fx_ink)
    box(c, -w / 2, -6, w, 13, character.color)
    letters(c, character.short, 0, -3, 1, fx_ink, align="center")
  }
  c.restore()
}
