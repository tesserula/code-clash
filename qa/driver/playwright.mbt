// Narrow Playwright bindings for browser checks. All the control flow lives
// in MoonBit. Promises are awaited using the JS backend's standard library.

///|
#external
priv type Playwright

///|
#external
pub type Browser

///|
#external
pub type Page

///|
extern "js" fn load() -> @js_async.Promise[Playwright] =
  #| () => import("playwright-core")

///|
extern "js" fn Playwright::open(
  self : Playwright,
  engine : String,
) -> @js_async.Promise[Browser] =
  #| (pw, engine) => pw[engine].launch({ headless: true })

///|
extern "js" fn Playwright::open_chrome(
  self : Playwright,
) -> @js_async.Promise[Browser] =
  #| pw => pw.chromium.launch({ headless: true, channel: "chrome" })

///|
extern "js" fn Playwright::open_executable(
  self : Playwright,
  path : String,
) -> @js_async.Promise[Browser] =
  #| (pw, path) => pw.chromium.launch({ headless: true, executablePath: path })

///|
extern "js" fn Playwright::path(self : Playwright, engine : String) -> String =
  #| (pw, engine) => pw[engine].executablePath()

///|
#module("node:fs")
pub extern "js" fn exists(path : String) -> Bool = "existsSync"

///|
pub async fn installed(engine : String) -> Bool {
  let pw = load().wait()
  exists(pw.path(engine))
}

///|
pub async fn launch(engine~ : String = "chromium") -> Browser {
  let pw = load().wait()
  if engine != "chromium" {
    pw.open(engine).wait()
  } else if @env.get_env_var("CHROME_PATH") is Some(path) {
    pw.open_executable(path).wait()
  } else {
    pw.open_chrome().wait()
  }
}

///|
extern "js" fn Browser::finish(self : Browser) -> @js_async.Promise[Unit] =
  #| browser => browser.close()

///|
pub async fn Browser::close(self : Browser) -> Unit {
  self.finish().wait()
}

///|
extern "js" fn Browser::open_tab(
  self : Browser,
  locale : String,
  width : Int32,
  height : Int32,
  touch : Bool,
  offline : Bool,
) -> @js_async.Promise[Page] =
  #| (b, locale, width, height, hasTouch, offline) => b.newPage({ locale, viewport: { width, height }, hasTouch, offline })

///|
pub async fn Browser::new_page(
  self : Browser,
  locale~ : String = "zh-CN",
  width~ : Int32 = 1280,
  height~ : Int32 = 720,
  touch~ : Bool = false,
  offline~ : Bool = false,
) -> Page {
  self.open_tab(locale, width, height, touch, offline).wait()
}

///|
extern "js" fn Page::close_tab(self : Page) -> @js_async.Promise[Unit] =
  #| p => p.close()

///|
pub async fn Page::close(self : Page) -> Unit {
  self.close_tab().wait()
}

///|
pub extern "js" fn Page::timeout(self : Page, ms : Int32) -> Unit =
  #| (p, ms) => p.setDefaultTimeout(ms)

///|
extern "js" fn Page::navigate(
  self : Page,
  url : String,
) -> @js_async.Promise[Unit] =
  #| (p, url) => p.goto(url, { waitUntil: "domcontentloaded" })

///|
pub async fn Page::go(self : Page, url : String) -> Unit {
  self.navigate(url).wait()
}

///|
pub extern "js" fn Page::url(self : Page) -> String =
  #| p => p.url()

///|
extern "js" fn Page::keypress(
  self : Page,
  code : String,
) -> @js_async.Promise[Unit] =
  #| (p, code) => p.keyboard.press(code)

///|
pub async fn Page::press(self : Page, code : String) -> Unit {
  self.keypress(code).wait()
}

///|
extern "js" fn Page::mouse_click(
  self : Page,
  selector : String,
) -> @js_async.Promise[Unit] =
  #| (p, selector) => p.locator(selector).click()

///|
pub async fn Page::click(self : Page, selector : String) -> Unit {
  self.mouse_click(selector).wait()
}

///|
extern "js" fn Page::touch_tap(
  self : Page,
  selector : String,
) -> @js_async.Promise[Unit] =
  #| (p, selector) => p.locator(selector).tap()

///|
pub async fn Page::tap(self : Page, selector : String) -> Unit {
  self.touch_tap(selector).wait()
}

///|
extern "js" fn Page::capture(
  self : Page,
  path : String,
) -> @js_async.Promise[Unit] =
  #| (p, path) => p.screenshot({path})

///|
pub async fn Page::screenshot(self : Page, path : String) -> Unit {
  self.capture(path).wait()
}

///|
extern "js" fn Page::delay(self : Page, ms : Int32) -> @js_async.Promise[Unit] =
  #| (p, ms) => p.waitForTimeout(ms)

///|
pub async fn Page::wait(self : Page, ms : Int32) -> Unit {
  self.delay(ms).wait()
}

///|
extern "js" fn Page::wait_for(
  self : Page,
  selector : String,
  state : String,
) -> @js_async.Promise[Unit] =
  #| (p, selector, state) => p.locator(selector).first().waitFor({state})

///|
pub async fn Page::visible(self : Page, selector : String) -> Unit {
  self.wait_for(selector, "visible").wait()
}

///|
pub async fn Page::hidden(self : Page, selector : String) -> Unit {
  self.wait_for(selector, "hidden").wait()
}

///|
extern "js" fn Page::content(
  self : Page,
  selector : String,
) -> @js_async.Promise[String] =
  #| (p, selector) => p.locator(selector).textContent()

///|
pub async fn Page::text(self : Page, selector : String) -> String {
  self.content(selector).wait()
}

///|
extern "js" fn Page::attribute(
  self : Page,
  selector : String,
  attr : String,
) -> @js_async.Promise[String] =
  #| (p, selector, attr) => p.locator(selector).getAttribute(attr).then(s => s ?? "")

///|
pub async fn Page::attr(
  self : Page,
  selector : String,
  attr : String,
) -> String {
  self.attribute(selector, attr).wait()
}

///|
extern "js" fn Page::number(
  self : Page,
  selector : String,
) -> @js_async.Promise[Int32] =
  #| (p, selector) => p.locator(selector).count()

///|
pub async fn Page::count(self : Page, selector : String) -> Int32 {
  self.number(selector).wait()
}

///|
extern "js" fn Page::key_down(
  self : Page,
  code : String,
) -> @js_async.Promise[Unit] =
  #| (p, code) => p.keyboard.down(code)

///|
pub async fn Page::down(self : Page, code : String) -> Unit {
  self.key_down(code).wait()
}

///|
extern "js" fn Page::key_up(
  self : Page,
  code : String,
) -> @js_async.Promise[Unit] =
  #| (p, code) => p.keyboard.up(code)

///|
pub async fn Page::up(self : Page, code : String) -> Unit {
  self.key_up(code).wait()
}

///|
extern "js" fn Page::set_size(
  self : Page,
  width : Int32,
  height : Int32,
) -> @js_async.Promise[Unit] =
  #| (p, width, height) => p.setViewportSize({width, height})

///|
pub async fn Page::resize(self : Page, width : Int32, height : Int32) -> Unit {
  self.set_size(width, height).wait()
}

///|
extern "js" fn Page::focus_on(
  self : Page,
  selector : String,
) -> @js_async.Promise[Unit] =
  #| (p, selector) => p.locator(selector).focus()

///|
pub async fn Page::focus(self : Page, selector : String) -> Unit {
  self.focus_on(selector).wait()
}
