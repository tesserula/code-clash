// Stage geography is generated once per viewport. A cached bitmap can share a
// depth with a live layer (window lights, smoke, water, or falling particles).

///|
priv struct Plane {
  depth : Double
  paint : (Context, Double) -> Unit
}

///|
priv struct Scene {
  view : Double
  h : Double
  y : Double
  menu : Bool
  pad : Double
  span : Double
  stage : Int32
  layers : Array[Plane]
}

///|
fn Scene::at(self : Scene, u : Double) -> Double {
  self.pad + round(u * self.view)
}

///|
/// Stable insertion keeps base art below highlights at the same depth.
fn Scene::live(
  self : Scene,
  depth : Double,
  paint : (Context, Double) -> Unit,
) -> Unit {
  let mut index = self.layers.length()
  while index > 0 && self.layers[index - 1].depth > depth {
    index -= 1
  }
  self.layers.insert(index, { depth, paint, })
}

///|
/// The platform has to fill the bottom even at maximum zoom-out on a
/// tall phone. Extra rows use the final color of the ground gradient.
fn Scene::bottom(self : Scene) -> Double {
  self.h + 36.0.max(((self.h - self.y) * 0.14 + 14.0).ceil())
}

///|
fn Scene::layer(self : Scene, depth : Double) -> Context {
  let h = if depth == 1 { self.bottom() } else { self.h + 36 }
  let bitmap = new_layer(self.span.to_int(), h.to_int())
  self.live(depth, (c, _) => c.paint(bitmap))
  bitmap
}

///|
/// Keep a main scene and a second scene for menu thumbnails. Large canvases
/// are released when replaced instead of being retained after each resize.
let scenes : Array[Scene] = []

///|
fn scene(c : Context, ground : Int32, stage : Int32, menu : Bool) -> Scene {
  let stage = stage.clamp(min=0, max=4)
  let view = c.width().to_double()
  let h = c.height().to_double()
  let y = ground.to_double()
  for i, cached in scenes {
    if cached.view == view &&
      cached.h == h &&
      cached.y == y &&
      cached.stage == stage &&
      cached.menu == menu {
      if i != 0 {
        scenes.insert(0, scenes.remove(i))
      }
      return cached
    }
  }
  let pad = if menu { 30.0 } else { 138.0 }
  let s : Scene = {
    view,
    h,
    y,
    menu,
    stage,
    pad,
    span: view + 2.0 * pad,
    layers: [],
  }
  match stage {
    0 => forest(s)
    1 => city(s)
    2 => harbor(s)
    3 => arctic(s)
    _ => magma(s)
  }
  foreground_props(s, stage)
  if scenes.length() == 2 {
    ignore(scenes.pop())
  }
  scenes.insert(0, s)
  s
}

///|
/// Snap the whole layer translation and quantize scale to keep each silhouette
/// sharp. Distance is relative to the fighting plane (depth 1.0).
fn Scene::render(
  self : Scene,
  c : Context,
  time : Double,
  front : Bool,
  pan : Double,
  offset : Double,
  raise_y : Double,
  zoom : Double,
  push : Double,
  sx : Double,
  sy : Double,
  still : Bool,
) -> Unit {
  let drift = if self.menu {
    @math.sin(time * 0.31) * 13 + @math.sin(time * 0.75) * 3
  } else {
    0
  }
  let scale = (zoom - 1).clamp(min=-0.16, max=0.16)
  for layer in self.layers {
    let z = layer.depth
    if front != (z > 1.01) {
      continue
    }
    let near = z >= 0.95
    let shift = if near { offset } else { pan + drift }
    let amount = if still {
      0.0
    } else {
      round((scale * (if near { 0.7 } else { 0.48 }) + push) * z * 100) / 100
    }
    // A preview uses less horizontal padding than the live arena.
    let amount = amount.max((self.view + 2) / self.span - 1)
    let k = 1.0 + amount
    let bound = ((self.span * k - self.view) / 2 - 1).max(0)
    let dx = if still {
      0.0
    } else {
      (shift * z + sx * (0.18 + 0.82 * z)).clamp(min=-bound, max=bound)
    }
    let lift = if near { 0.0 } else { raise_y * 4 * z * (1.0 - z) }
    let dy = if still || z == 0 { 0.0 } else { lift + sy * (0.25 + z * 0.75) }
    c.save()
    c.translate(
      round(self.view / 2 - self.span / 2 * k + dx),
      round(dy - self.y * amount),
    )
    if amount != 0 {
      c.scale(k, k)
    }
    (layer.paint)(c, time)
    c.restore()
  }
}

///|
/// Draw a stage in logical canvas pixels. Time is measured in seconds.
/// Menu previews include the foreground in the same pass.
pub fn draw(
  c : Context,
  time : Double,
  ground : Int32,
  stage : Int32,
  menu : Bool,
  pan~ : Double = 0.0,
  offset~ : Double = 0.0,
  raise_y~ : Double = 0.0,
  zoom~ : Double = 1.0,
  push~ : Double = 0.0,
  sx~ : Double = 0.0,
  sy~ : Double = 0.0,
  still~ : Bool = false,
) -> Unit {
  let s = scene(c, ground, stage, menu)
  s.render(c, time, false, pan, offset, raise_y, zoom, push, sx, sy, still)
  if menu {
    s.render(c, time, true, pan, offset, raise_y, zoom, push, sx, sy, still)
  }
}

///|
/// In a fight, render nearby scenery after the fighters and before the HUD.
pub fn foreground(
  c : Context,
  time : Double,
  ground : Int32,
  stage : Int32,
  menu : Bool,
  pan~ : Double = 0.0,
  offset~ : Double = 0.0,
  raise_y~ : Double = 0.0,
  zoom~ : Double = 1.0,
  push~ : Double = 0.0,
  sx~ : Double = 0.0,
  sy~ : Double = 0.0,
  still~ : Bool = false,
) -> Unit {
  scene(c, ground, stage, menu).render(
    c, time, true, pan, offset, raise_y, zoom, push, sx, sy, still,
  )
}

///|
pub fn shadow(
  c : Context,
  x : Double,
  y : Double,
  r~ : Double = 32.0,
  dist~ : Double = 0.0,
) -> Unit {
  let size = (1.0 - dist / 220).max(0.46)
  for i = 0.0; i < 4; i = i + 1 {
    let w = (r - i * i * 2) * size
    box(
      c,
      x - w,
      y - 1 + i,
      w * 2,
      1,
      if i == 0 {
        "#000b1699"
      } else {
        "#00130994"
      },
    )
  }
}
