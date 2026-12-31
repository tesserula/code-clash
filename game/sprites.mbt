///|
/// Poses face right before mirroring. Characters with graphic marks have
/// separate frames so the letters still read correctly facing left.
let palette : Array[Array[String]] = [
  tint_rust, tint_python, tint_js, tint_go, tint_cpp, tint_java, tint_ts, tint_moonbit,
  tint_c, tint_cs, tint_swift, tint_kotlin, tint_php, tint_ruby, tint_lua, tint_zig,
  tint_dart, tint_scala, tint_elixir, tint_haskell, tint_r, tint_julia, tint_ocaml,
  tint_bash,
]

///|
fn rotate_tint(img : Surface) -> Surface {
  let out = surface(img.width(), img.height())
  let c = out.ctx()
  c.draw(img, 0, 0)
  let pix = c.pixels(img.width(), img.height())
  for n = 0; n < img.width() * img.height() * 4; n = n + 4 {
    if pix.get(n + 3) != 0 {
      let r = pix.get(n)
      pix.put(n, pix.get(n + 2))
      pix.put(n + 2, pix.get(n + 1))
      pix.put(n + 1, r)
    }
  }
  c.put(pix)
  out
}

///|
fn align_fallen(img : Surface) -> Surface {
  let data = img.ctx().pixels(200, 130)
  let mut lo = 200
  let mut hi = 0
  let mut base = 0
  for i in 0..<26000 {
    if data.get(i * 4 + 3) > 100 {
      lo = lo.min(i % 200)
      hi = hi.max(i % 200)
      base = i / 200
    }
  }
  let out = surface(200, 130)
  out
  .ctx()
  .draw(img, 90.0 - px((lo + hi).to_double() / 2), 123.0 - base.to_double())
  out
}

///|
let sprite_cache : Map[String, Surface] = Map([])

///|
fn sprite(
  i : Int32,
  action : String,
  frame : Int32,
  dir : Int32,
  alt : Bool,
) -> Surface {
  let f = if action == "ko" { 0 } else { (frame % 8 + 8) % 8 }
  let id = @engine.roster[i].id
  let flip = dir < 0 && ["js", "ts", "c", "bash", "r", "haskell"].contains(id)
  let key = "\{i}:\{action}:\{f}:\{flip}:\{alt}"
  if sprite_cache.get(key) is Some(img) {
    return img
  }
  let img = if alt {
    rotate_tint(sprite(i, action, frame, dir, false))
  } else {
    let s = pose(action, f.to_double())
    s.flipped = flip
    let fallen = s.dead && id != "rust"
    let img = raster(200, 130, fn(p) {
      p.group(
        if fallen {
          119
        } else if s.dead {
          100
        } else {
          90
        },
        if fallen {
          61
        } else if s.dead {
          41
        } else {
          124
        },
        if fallen {
          -1.52
        } else if s.dead {
          @math.PI
        } else {
          0
        },
        fn() {
          match id {
            "rust" => crab(p, s)
            "moonbit" => bunny(p, s)
            _ => beast(p, s, palette[i], id)
          }
        },
        sx=if fallen { 0.88 } else { 1 },
        sy=if s.dead { 0.91 } else { 1 },
      )
    })
    if s.dead {
      align_fallen(img)
    } else {
      img
    }
  }
  if sprite_cache.length() >= 520 {
    if sprite_cache.keys().next() is Some(k) {
      sprite_cache.remove(k)
    }
  }
  sprite_cache[key] = img
  img
}

///|
fn fighter(
  c : Context,
  id : Int32,
  action : String,
  frame : Int32,
  x : Double,
  y : Double,
  size~ : Double = 1,
  dir~ : Int32 = 1,
  flash~ : Double = 0,
  alt~ : Bool = false,
) -> Unit {
  let img = sprite(id, action, frame, dir, alt)
  c.save()
  c.translate(px(x), px(y))
  c.scale(size * dir.to_double(), size)
  c.draw(img, -90, -124)
  if flash > 0 {
    c.composite("lighter")
    c.alpha(flash)
    c.draw(img, -90, -124)
  }
  c.restore()
}

///|
let faces : Map[(Int32, Int32, Bool), Surface] = Map([])

///|
let crops : Array[(Double, Double, Double)] = [
  (3, -36, 100),
  (0, -51, 93),
  (0, -46, 80),
  (-1, -51, 88),
  (-1, -51, 85),
  (-2, -57, 92),
  (-2, -49, 85),
  (0, -55, 92),
  (1, -49, 84),
  (0, -48, 92),
  (-1, -48, 88),
  (-2, -49, 90),
  (1, -47, 91),
  (0, -52, 87),
  (-1, -55, 88),
  (-1, -56, 88),
  (-2, -48, 89),
  (-1, -51, 94),
  (1, -55, 88),
  (0, -46, 80),
  (0, -46, 80),
  (0, -54, 88),
  (0, -49, 88),
  (0, -50, 86),
]

///|
fn portrait(id : Int32, dir : Int32, alt : Bool) -> Surface {
  let key = (id, dir, alt)
  if faces.get(key) is Some(img) {
    return img
  }
  let a = surface(80, 60)
  let c = a.ctx()
  let (x, y, d) = crops[id]
  if dir < 0 {
    c.translate(80, 0)
    c.scale(-1, 1)
  }
  c.crop(
    sprite(id, "idle", 0, dir, alt),
    90 + x - d / 2,
    124 + y - (d * 0.375).floor(),
    d,
    (d * 0.75).floor(),
    0,
    0,
    80,
    60,
  )
  faces[key] = a
  a
}

///|
fn copy_image(img : Surface) -> Surface {
  let a = surface(img.width(), img.height())
  a.ctx().draw(img, 0, 0)
  a
}
