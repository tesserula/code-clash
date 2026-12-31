// Used only by the studio tools. Module scope keeps generated MoonBit code
// separate from the game script, even when both import the same packages.

///|
extern "js" fn Page::module_tag(
  self : Page,
  path : String,
) -> @js_async.Promise[Unit] =
  #| (p, path) => p.addScriptTag({type:"module",path})

///|
pub async fn Page::add_module(self : Page, path : String) -> Unit {
  self.module_tag(path).wait()
}

///|
extern "js" fn Page::canvas_data_url(
  self : Page,
  selector : String,
) -> @js_async.Promise[String] =
  #| (p, sel) => p.locator(sel).evaluate(canvas => canvas.toDataURL("image/png"))

///|
pub async fn Page::canvas_png(self : Page, selector : String) -> String {
  let data = self.canvas_data_url(selector).wait()
  let prefix = "data:image/png;base64,"
  assert_true(data.has_prefix(prefix), msg="Could not encode " + selector)
  data.replace(old=prefix, new="")
}
