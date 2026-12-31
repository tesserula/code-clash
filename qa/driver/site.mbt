// Intercept the local Pages origin in the browser. The web build still
// resolves every relative URL from its production /code-clash/ subpath.

///|
#external
priv type Route

///|
extern "js" fn Page::intercept(
  self : Page,
  pattern : String,
  respond : (Route) -> @js_async.Promise[Unit],
) -> @js_async.Promise[Unit] =
  #| (page, pattern, respond) => page.route(pattern, respond)

///|
extern "js" fn Route::path(self : Route) -> String =
  #| route => new URL(route.request().url()).pathname

///|
extern "js" fn Route::send_file(
  self : Route,
  path : String,
) -> @js_async.Promise[Unit] =
  #| (route, path) => route.fulfill({ path })

///|
extern "js" fn Route::missing(self : Route) -> @js_async.Promise[Unit] =
  #| route => route.fulfill({ status: 404 })

///|
pub async fn Page::serve_pages(self : Page, dir : String) -> Unit {
  self
  .intercept("http://localhost/**", fn(route) {
    let path = route.path()
    if path == "/code-clash/" || path == "/code-clash/index.html" {
      return route.send_file(dir + "/index.html")
    }
    if path.has_prefix("/code-clash/assets/") &&
      !path.contains("..") &&
      !path.contains("\\") {
      let file = dir + path.replace(old="/code-clash/", new="/")
      if exists(file) {
        return route.send_file(file)
      }
    }
    route.missing()
  })
  .wait()
}

///|
pub extern "js" fn Page::on_error(
  self : Page,
  callback : (String) -> Unit,
) -> Unit =
  #| (p, cb) => p.on("pageerror", error => cb(error.message))

///|
pub extern "js" fn Page::on_request(
  self : Page,
  callback : (String) -> Unit,
) -> Unit =
  #| (p, cb) => p.on("request", request => cb(request.url()))

///|
pub extern "js" fn Page::on_response(
  self : Page,
  callback : (String, Int32) -> Unit,
) -> Unit =
  #| (p, cb) => p.on("response", response => cb(response.url(),response.status()))

///|
extern "js" fn Page::load_fonts(self : Page) -> @js_async.Promise[Unit] =
  #| p => p.evaluate(() => document.fonts.ready.then(() => undefined))

///|
pub async fn Page::ready_fonts(self : Page) -> Unit {
  self.load_fonts().wait()
}

///|
extern "js" fn Page::font_available(
  self : Page,
  font : String,
  sample : String,
) -> @js_async.Promise[Bool] =
  #| (p, font, sample) => p.evaluate(([f,s]) => document.fonts.check(f,s), [font,sample])

///|
pub async fn Page::has_font(
  self : Page,
  font : String,
  sample : String,
) -> Bool {
  self.font_available(font, sample).wait()
}
