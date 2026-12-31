// Studio canvas and font bindings for the poster renderer.

///|
#external
priv type Surface

///|
#external
priv type Ctx

///|
#external
priv type Gradient

///|
extern "js" fn language() -> String =
  #| () => document.documentElement.lang

///|
extern "js" fn logo() -> Surface =
  #| () => document.querySelector("#title canvas")

///|
extern "js" fn new_surface() -> Surface =
  #| () => document.createElement("canvas")

///|
extern "js" fn Surface::set_width(self : Surface, width : Int32) -> Unit =
  #| (s,w) => s.width=w

///|
extern "js" fn Surface::set_height(self : Surface, height : Int32) -> Unit =
  #| (s,h) => s.height=h

///|
extern "js" fn Surface::width(self : Surface) -> Int32 =
  #| s => s.width

///|
extern "js" fn Surface::height(self : Surface) -> Int32 =
  #| s => s.height

///|
extern "js" fn Surface::set_id(self : Surface, id : String) -> Unit =
  #| (s,id) => s.id=id

///|
extern "js" fn Surface::hide(self : Surface) -> Unit =
  #| s => s.hidden=true

///|
extern "js" fn Surface::attach(self : Surface) -> Unit =
  #| s => document.body.append(s)

///|
extern "js" fn Surface::ctx(self : Surface) -> Ctx =
  #| s => s.getContext("2d")

///|
extern "js" fn Surface::profile(
  self : Surface,
  index : Int32,
  frame : Int32,
) -> Unit =
  #| (s,i,f) => globalThis.drawCodeClashProfile(s,i,f)

///|
extern "js" fn Ctx::scene(self : Ctx) -> @scenery.Context =
  #| c => c

///|
extern "js" fn Ctx::smooth(self : Ctx, enabled : Bool) -> Unit =
  #| (c,enabled) => c.imageSmoothingEnabled=enabled

///|
extern "js" fn Ctx::scale(self : Ctx, n : Int32) -> Unit =
  #| (c,n) => c.scale(n,n)

///|
extern "js" fn Ctx::fill(self : Ctx, color : String) -> Unit =
  #| (c,color) => c.fillStyle=color

///|
extern "js" fn Ctx::rect(
  self : Ctx,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
) -> Unit =
  #| (c,x,y,w,h) => c.fillRect(x,y,w,h)

///|
extern "js" fn Ctx::gradient(self : Ctx, x : Int32, end_x : Int32) -> Gradient =
  #| (c,x,end) => c.createLinearGradient(x,0,end,0)

///|
extern "js" fn Gradient::stop(
  self : Gradient,
  pos : Int32,
  color : String,
) -> Unit =
  #| (g,n,ink) => g.addColorStop(n,ink)

///|
extern "js" fn Ctx::paint(self : Ctx, gradient : Gradient) -> Unit =
  #| (c,g) => c.fillStyle=g

///|
extern "js" fn Ctx::align(self : Ctx, align : String) -> Unit =
  #| (c,align) => c.textAlign=align

///|
extern "js" fn Ctx::baseline(self : Ctx, baseline : String) -> Unit =
  #| (c,base) => c.textBaseline=base

///|
extern "js" fn Ctx::font(self : Ctx, font : String) -> Unit =
  #| (c,font) => c.font=font

///|
extern "js" fn Ctx::text(
  self : Ctx,
  words : String,
  x : Int32,
  y : Int32,
) -> Unit =
  #| (c,words,x,y) => c.fillText(words,x,y)

///|
extern "js" fn Ctx::draw(
  self : Ctx,
  surface : Surface,
  x : Int32,
  y : Int32,
) -> Unit =
  #| (c,s,x,y) => c.drawImage(s,x,y)

///|
extern "js" fn Ctx::draw_scaled(
  self : Ctx,
  surface : Surface,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Double,
) -> Unit =
  #| (c,s,x,y,w,h) => c.drawImage(s,x,y,w,h)
