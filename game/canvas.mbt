// DOM and Canvas host bindings. All game coordinates are in logical pixels.

///|
#external
priv type Surface

///|
#external
priv type Context

///|
#external
priv type Path

///|
#external
priv type ImageData

///|
extern "js" fn new_surface() -> Surface = "()=>document.createElement('canvas')"

///|
extern "js" fn Surface::set_w(self : Surface, w : Int32) -> Unit = "(s,w)=>s.width=w"

///|
extern "js" fn Surface::set_h(self : Surface, h : Int32) -> Unit = "(s,h)=>s.height=h"

///|
extern "js" fn Surface::width(self : Surface) -> Int32 = "s=>s.width"

///|
extern "js" fn Surface::height(self : Surface) -> Int32 = "s=>s.height"

///|
extern "js" fn Surface::ctx(self : Surface) -> Context = "s=>s.getContext('2d')"

///|
extern "js" fn Context::save(self : Context) -> Unit = "c=>c.save()"

///|
extern "js" fn Context::restore(self : Context) -> Unit = "c=>c.restore()"

///|
extern "js" fn Context::translate(
  self : Context,
  x : Double,
  y : Double,
) -> Unit = "(c,x,y)=>c.translate(x,y)"

///|
extern "js" fn Context::rotate(self : Context, a : Double) -> Unit = "(c,a)=>c.rotate(a)"

///|
extern "js" fn Context::scale(self : Context, x : Double, y : Double) -> Unit = "(c,x,y)=>c.scale(x,y)"

///|
extern "js" fn Context::alpha(self : Context, a : Double) -> Unit = "(c,a)=>c.globalAlpha=a"

///|
extern "js" fn Context::composite(self : Context, op : String) -> Unit = "(c,s)=>c.globalCompositeOperation=s"

///|
extern "js" fn Context::smooth(self : Context, on : Bool) -> Unit = "(c,s)=>c.imageSmoothingEnabled=s"

///|
extern "js" fn Context::fill(self : Context, color : String) -> Unit = "(c,s)=>c.fillStyle=s"

///|
extern "js" fn Context::stroke(self : Context, color : String) -> Unit = "(c,s)=>c.strokeStyle=s"

///|
extern "js" fn Context::line_width(self : Context, w : Double) -> Unit = "(c,w)=>c.lineWidth=w"

///|
extern "js" fn Context::round_ends(self : Context) -> Unit = "c=>c.lineCap=c.lineJoin='round'"

///|
extern "js" fn Context::clear(self : Context, w : Int32, h : Int32) -> Unit = "(c,w,h)=>c.clearRect(0,0,w,h)"

///|
extern "js" fn Context::rect(
  self : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit = "(c,x,y,w,h)=>c.fillRect(x,y,w,h)"

///|
extern "js" fn path2d(svg : String) -> Path = "s=>new Path2D(s)"

///|
extern "js" fn empty_path() -> Path = "()=>new Path2D()"

///|
extern "js" fn Path::ellipse(
  self : Path,
  x : Double,
  y : Double,
  rx : Double,
  ry : Double,
  a : Double,
) -> Unit = "(p,x,y,rx,ry,a)=>p.ellipse(x,y,rx,ry,a,0,Math.PI*2)"

///|
extern "js" fn Context::fill_path(self : Context, p : Path) -> Unit = "(c,p)=>c.fill(p)"

///|
extern "js" fn Context::stroke_path(self : Context, p : Path) -> Unit = "(c,p)=>c.stroke(p)"

///|
extern "js" fn Context::draw(
  self : Context,
  img : Surface,
  x : Double,
  y : Double,
) -> Unit = "(c,i,x,y)=>c.drawImage(i,x,y)"

///|
extern "js" fn Context::blit(
  self : Context,
  img : Surface,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit = "(c,i,x,y,w,h)=>c.drawImage(i,x,y,w,h)"

///|
extern "js" fn Context::crop(
  self : Context,
  img : Surface,
  sx : Double,
  sy : Double,
  sw : Double,
  sh : Double,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit = "(c,i,a,b,d,e,x,y,w,h)=>c.drawImage(i,a,b,d,e,x,y,w,h)"

///|
extern "js" fn Context::pixels(
  self : Context,
  w : Int32,
  h : Int32,
) -> ImageData = "(c,w,h)=>c.getImageData(0,0,w,h)"

///|
extern "js" fn Context::put(self : Context, d : ImageData) -> Unit = "(c,d)=>c.putImageData(d,0,0)"

///|
extern "js" fn ImageData::get(self : ImageData, n : Int32) -> Int32 = "(d,n)=>d.data[n]"

///|
extern "js" fn ImageData::put(self : ImageData, n : Int32, x : Int32) -> Unit = "(d,n,x)=>d.data[n]=x"

///|
extern "js" fn Context::font(self : Context, family : String) -> Unit = "(c,f)=>c.font=f"

///|
extern "js" fn Context::measure(self : Context, text : String) -> Double = "(c,s)=>c.measureText(s).width"

///|
extern "js" fn Context::baseline(self : Context, base : String) -> Unit = "(c,b)=>c.textBaseline=b"

///|
extern "js" fn Context::text(
  self : Context,
  text : String,
  x : Double,
  y : Double,
) -> Unit = "(c,s,x,y)=>c.fillText(s,x,y)"

///|
fn surface(w : Int32, h : Int32) -> Surface {
  let s = new_surface()
  s.set_w(w)
  s.set_h(h)
  s.ctx().smooth(false)
  s
}

///|
fn Context::shape(
  self : Context,
  path : Path,
  ink : String,
  stroke : String,
  width : Double,
) -> Unit {
  if ink != "" {
    self.fill(ink)
    self.fill_path(path)
  }
  if stroke != "" {
    self.line_width(width)
    self.stroke(stroke)
    self.stroke_path(path)
  }
}

///|
fn Context::path(
  self : Context,
  svg : String,
  ink : String,
  outline~ : String = "",
  width~ : Double = 2,
) -> Unit {
  self.shape(path2d(svg), ink, outline, width)
}

///|
fn Context::line(
  self : Context,
  svg : String,
  ink : String,
  width~ : Double = 2,
) -> Unit {
  self.shape(path2d(svg), "", ink, width)
}

///|
fn Context::ellipse(
  self : Context,
  x : Double,
  y : Double,
  rx : Double,
  ry : Double,
  ink : String,
  outline~ : String = "",
  width~ : Double = 2,
  angle~ : Double = 0,
) -> Unit {
  let p = empty_path()
  p.ellipse(x, y, rx, ry, angle)
  self.shape(p, ink, outline, width)
}

///|
fn Context::tile(
  self : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  ink : String,
) -> Unit {
  self.fill(ink)
  self.rect(x, y, w, h)
}

///|
fn Context::group(
  self : Context,
  x : Double,
  y : Double,
  angle : Double,
  paint : () -> Unit,
  sx~ : Double = 1,
  sy~ : Double = 1,
) -> Unit {
  self.save()
  self.translate(x, y)
  if angle != 0 {
    self.rotate(angle)
  }
  if sx != 1 || sy != 1 {
    self.scale(sx, sy)
  }
  paint()
  self.restore()
}

///|
fn px(x : Double) -> Double {
  (x + 0.5).floor()
}

///|
fn box(
  c : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  color : String,
) -> Unit {
  c.tile(px(x), px(y), px(w), px(h), color)
}

// Use a single supersampled scratchpad. Sample the centre of each 3×3
// square without smoothing for the deliberately stepped outlines.

///|
let scratch : Ref[Surface?] = Ref(None)

///|
fn raster(w : Int32, h : Int32, draw : (Context) -> Unit) -> Surface {
  let pad = match scratch.val {
    Some(s) if s.width() >= w * 3 && s.height() >= h * 3 => s
    _ => {
      let s = surface((w * 3).max(640), (h * 3).max(420))
      scratch.val = Some(s)
      s
    }
  }
  let c = pad.ctx()
  c.clear(w * 3, h * 3)
  c.save()
  c.scale(3, 3)
  c.round_ends()
  draw(c)
  c.restore()
  let out = surface(w, h)
  out
  .ctx()
  .crop(
    pad,
    0,
    0,
    (w * 3).to_double(),
    (h * 3).to_double(),
    0,
    0,
    w.to_double(),
    h.to_double(),
  )
  out
}

///|
extern "js" fn Context::scene(self : Context) -> @scenery.Context = "x=>x"

///|
#external
priv type Gradient

///|
extern "js" fn Context::radial(
  self : Context,
  x : Double,
  y : Double,
  r : Double,
  r2 : Double,
) -> Gradient = "(c,x,y,r,t)=>c.createRadialGradient(x,y,r,x,y,t)"

///|
extern "js" fn Context::gradient(
  self : Context,
  y1 : Double,
  y2 : Double,
) -> Gradient = "(c,a,b)=>c.createLinearGradient(0,a,0,b)"

///|
extern "js" fn Gradient::stop(
  self : Gradient,
  n : Double,
  color : String,
) -> Unit = "(g,n,c)=>g.addColorStop(n,c)"

///|
extern "js" fn Context::paint(self : Context, g : Gradient) -> Unit = "(c,g)=>c.fillStyle=g"

///|
extern "js" fn Context::join(self : Context, s : String) -> Unit = "(c,s)=>c.lineJoin=s"

///|
extern "js" fn Surface::as_element(self : Surface) -> @ui.Element = "s=>s"
