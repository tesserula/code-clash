///|
fn canvas(width : Int32, height : Int32) -> Surface {
  let layer = new_surface()
  layer.set_width(width)
  layer.set_height(height)
  layer.ctx().smooth(false)
  layer
}

///|
fn poster(id : String, width : Int32, height : Int32) -> Ctx {
  let surface = canvas(width * 2, height * 2)
  surface.set_id(id)
  surface.hide()
  surface.attach()
  let c = surface.ctx()
  c.scale(2)
  c.baseline("middle")
  c
}

///|
fn Ctx::tile(
  self : Ctx,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  ink : String,
) -> Unit {
  self.fill(ink)
  self.rect(x, y, w, h)
}

///|
fn Ctx::panel(
  self : Ctx,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  ink : String,
) -> Unit {
  self.fill(ink)
  self.rect(x + 4, y, w - 8, h)
  self.rect(x, y + 4, w, h - 8)
  self.rect(x + 2, y + 2, w - 4, h - 4)
}

///|
fn Ctx::label(
  self : Ctx,
  words : String,
  x : Int32,
  y : Int32,
  size : Int32,
  ink : String,
  align~ : String = "left",
) -> Unit {
  self.fill(ink)
  self.align(align)
  self.font("\{size}px Pixel,monospace")
  self.text(words, x, y)
}

///|
fn Ctx::logo(
  self : Ctx,
  x : Int32,
  y : Int32,
  width : Int32,
  round~ : Bool = false,
) -> Unit {
  let image = logo()
  let height = (width * image.height()).to_double() / image.width().to_double()
  self.draw_scaled(
    image,
    x,
    y,
    width,
    if round {
      height.round()
    } else {
      height
    },
  )
}

///|
fn main {
  @ui.set_language(language())
  let zh = @ui.language() == "zh"
  banner(zh)
  roster(zh)
  arenas(zh)
}
