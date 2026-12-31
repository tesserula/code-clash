///|
fn haze(c : Context, w : Double, y : Double, h : Double, col : String) -> Unit {
  let g = c.linear(y - h, y)
  g.stop(0.0, col + "00")
  g.stop(0.78, col + "9c")
  g.stop(1.0, col + "b5")
  tint(c, 0.0, y - h, w, h, g)
}

///|
fn sky_dots(
  c : Context,
  w : Double,
  y : Double,
  colors : Array[String],
  seed : Double,
) -> Unit {
  let r = seeded(seed)
  for i = 0.0; i < w * y / 395.0; i = i + 1.0 {
    let x = (r() * w).floor()
    let py = (r() * y).floor()
    let s = r()
    spark(
      c,
      x,
      py,
      if s > 0.975 {
        2.0
      } else if s > 0.95 {
        1.0
      } else {
        0.0
      },
      colors[i.to_int() % colors.length()],
      false,
    )
  }
}

///|
fn beam(
  c : Context,
  x : Double,
  y : Double,
  a : Double,
  b : Double,
  k : Double,
  col : String,
) -> Unit {
  let d = (x - a).abs().max((y - b).abs())
  for i = 0.0; i < d; i = i + 1.0 {
    box(c, x + (a - x) * i / d, y + (b - y) * i / d, k, k, col)
  }
}

///|
fn gradient(
  c : Context,
  w : Double,
  y0 : Double,
  y1 : Double,
  colors : Array[String],
) -> Unit {
  let sky = c.linear(y0, y1)
  for index, color in colors {
    sky.stop(index.to_double() / (colors.length() - 1).to_double(), color)
  }
  tint(c, 0, y0, w, y1 - y0, sky)
}

///|
fn halo(c : Context, x : Double, y : Double, r : Double, tone : String) -> Unit {
  let g = c.radial(x, y, r)
  g.stop(0, tone)
  g.stop(1, "transparent")
  tint(c, x - r, y - r, r * 2, r * 2, g)
}

///|
/// A particle stores a starting location and a phase or velocity parameter.
/// Keeping each layer on a local random stream makes regeneration deterministic.
fn particles(
  n : Double,
  rng : () -> Double,
  w : Double,
  h : Double,
  rate : Double,
) -> Array[(Double, Double, Double)] {
  Array::makei(n.to_int(), _ => (rng() * w, rng() * h, rng() * rate))
}

///|
fn flecks(
  w : Double,
  y : Double,
  seed : Double,
  n : Double,
) -> Array[(Double, Double, Double)] {
  let rng = seeded(seed)
  Array::makei(n.to_int(), _ => (round(w * rng()), round(y * rng()), rng() * 16))
}
