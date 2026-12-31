// Canvas is only used as a pixel buffer. All drawing geometry, colors and
// motion are computed in MoonBit at the game's logical resolution.

///|
#external
pub type Context

///|
#external
priv type Gradient

///|
extern "js" fn Context::width(self : Context) -> Int32 =
  #| c => c.canvas.width

///|
extern "js" fn Context::height(self : Context) -> Int32 =
  #| c => c.canvas.height

///|
extern "js" fn new_layer(w : Int32, h : Int32) -> Context =
  #| (w,h) => Object.assign(document.createElement("canvas"), {width:w,height:h}).getContext("2d")

///|
extern "js" fn Context::paint(self : Context, layer : Context) -> Unit =
  #| (c,source) => c.drawImage(source.canvas,0,0)

///|
extern "js" fn Context::save(self : Context) -> Unit =
  #| c => c.save()

///|
extern "js" fn Context::restore(self : Context) -> Unit =
  #| c => c.restore()

///|
extern "js" fn Context::scale(self : Context, x : Double, y : Double) -> Unit =
  #| (c,x,y) => c.scale(x,y)

///|
extern "js" fn Context::translate(
  self : Context,
  x : Double,
  y : Double,
) -> Unit =
  #| (c,x,y) => c.translate(x,y)

///|
extern "js" fn Context::alpha(self : Context, a : Double) -> Unit =
  #| (c,a) => { c.globalAlpha = a }

///|
extern "js" fn Context::fill(self : Context, color : String) -> Unit =
  #| (c,s) => { c.fillStyle = s }

///|
extern "js" fn Context::fill_gradient(self : Context, color : Gradient) -> Unit =
  #| (c,g) => { c.fillStyle = g }

///|
extern "js" fn Context::rect(
  self : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit =
  #| (c,x,y,w,h) => c.fillRect(x,y,w,h)

///|
extern "js" fn Context::linear(
  self : Context,
  y1 : Double,
  y2 : Double,
) -> Gradient =
  #| (c,y1,y2) => c.createLinearGradient(0,y1,0,y2)

///|
extern "js" fn Context::radial(
  self : Context,
  x : Double,
  y : Double,
  r : Double,
) -> Gradient =
  #| (c,x,y,r) => c.createRadialGradient(x,y,0,x,y,r)

///|
extern "js" fn Gradient::stop(
  self : Gradient,
  p : Double,
  line : String,
) -> Unit =
  #| (g,p,s) => g.addColorStop(p,s)

///|
fn round(x : Double) -> Double {
  (x + 0.5).floor()
}

///|
fn box(
  c : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  col : String,
) -> Unit {
  c.fill(col)
  c.rect(round(x), round(y), round(w), round(h))
}

///|
fn tint(
  c : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  g : Gradient,
) -> Unit {
  c.fill_gradient(g)
  c.rect(round(x), round(y), round(w), round(h))
}

///|
/// A private stream for each particle system keeps the same pattern when
/// the canvas is rebuilt, with no effect on match randomness.
pub fn seeded(seed : Double) -> () -> Double {
  let mut state = seed.to_int().reinterpret_as_uint()
  () => {
    state = state * 1664525U + 1013904223U
    state.to_double() / 4294967296.0
  }
}

///|
pub fn spark(
  c : Context,
  x : Double,
  y : Double,
  size : Double,
  color : String,
  diamond : Bool,
) -> Unit {
  box(c, x - size, y, size * 2 + 1, 1, color)
  box(c, x, y - size, 1, size * 2 + 1, color)
  if size >= 3 && diamond {
    box(c, x - 1, y - 1, 3, 3, color)
  }
  if size >= 4 && diamond {
    box(c, x, y, 1, 1, "#ffffed")
  }
}

///|
pub fn disk(
  c : Context,
  x : Double,
  y : Double,
  r : Double,
  col : String,
  ratio~ : Double = 1.0,
) -> Unit {
  let h = round(r * ratio)
  if h < 1 {
    box(c, x - r, y, 2 * r + 1, 1, col)
    return
  }
  for i = -h; i <= h; i = i + 1 {
    let width = round(r * (1.0 - i * i / (h * h)).sqrt())
    box(c, x - width, y + i, 2 * width + 1, 1, col)
  }
}

///|
/// Scan-line fills keep translucent edges on the same grid as the fighters.
/// Vertices are represented by consecutive x,y pairs.
pub fn polygon(c : Context, points : Array[Double], color : String) -> Unit {
  if points.length() < 6 || points.length() % 2 != 0 {
    return
  }
  let mut top = points[1]
  let mut bottom = top
  for i = 3; i < points.length(); i = i + 2 {
    top = top.min(points[i])
    bottom = bottom.max(points[i])
  }
  c.fill(color)
  let cuts : Array[Double] = []
  for y = round(top); y < round(bottom); y = y + 1 {
    cuts.clear()
    let mut j = points.length() - 2
    for i = 0; i < points.length(); i = i + 2 {
      let a = points[i + 1]
      let b = points[j + 1]
      if (a <= y && b > y) || (a > y && b <= y) {
        cuts.push(points[i] + (points[j] - points[i]) * (y - a) / (b - a))
      }
      j = i
    }
    if cuts.length() > 2 {
      cuts.sort()
    }
    for i = 0; i < cuts.length(); i = i + 2 {
      let p = round(cuts[i])
      c.rect(p, y, round(cuts[i + 1]) - p, 1)
    }
  }
}
