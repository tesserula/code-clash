// Chromium can dispatch several contacts simultaneously over CDP.

///|
#external
priv type Box

///|
#external
priv type Touch

///|
extern "js" fn Page::bounds(
  self : Page,
  selector : String,
) -> @js_async.Promise[Box] =
  #| (p,s) => p.locator(s).boundingBox()

///|
extern "js" fn Box::x(self : Box) -> Double = "b => b.x"

///|
extern "js" fn Box::y(self : Box) -> Double = "b => b.y"

///|
extern "js" fn Box::width(self : Box) -> Double = "b => b.width"

///|
extern "js" fn Box::height(self : Box) -> Double = "b => b.height"

///|
extern "js" fn point(x : Double, y : Double, id : Int32) -> Touch =
  #| (x,y,id) => ({x,y,id})

///|
extern "js" fn Session::dispatch(
  self : Session,
  kind : String,
  contacts : FixedArray[Touch],
) -> @js_async.Promise[Unit] =
  #| (s,type,touchPoints) => s.send("Input.dispatchTouchEvent",{type,touchPoints})

///|
fn Box::contact(self : Box, id : Int32, offset~ : Double = 0.5) -> Touch {
  point(self.x() + self.width() * offset, self.y() + self.height() / 2, id)
}

///|
pub async fn Page::swipe_left(self : Page, selector : String) -> Unit {
  self.visible(selector)
  let session = self.session().wait()
  let rect = self.bounds(selector).wait()
  session.dispatch("touchStart", [rect.contact(1, offset=0.78)]).wait()
  session.dispatch("touchMove", [rect.contact(1, offset=0.25)]).wait()
  session.dispatch("touchEnd", []).wait()
}

///|
pub async fn Page::touch_chord(
  self : Page,
  first : String,
  second : String,
) -> Unit {
  self.visible(first)
  self.visible(second)
  let session = self.session().wait()
  let a = self.bounds(first).wait().contact(0)
  let b = self.bounds(second).wait().contact(1)
  session.dispatch("touchStart", [a, b]).wait()
  self.visible(first + ".press")
  self.visible(second + ".press")
  session.dispatch("touchEnd", []).wait()
  self.hidden(first + ".press")
  self.hidden(second + ".press")
}
