// Playwright's virtual clock only controls time in this page. Each jump
// still invokes the application's own requestAnimationFrame callback.

///|
extern "js" fn Page::install_clock(self : Page) -> @js_async.Promise[Unit] =
  #| p => p.clock.install({time:new Date(0)})

///|
extern "js" fn Page::stop_clock(self : Page) -> @js_async.Promise[Unit] =
  #| p => p.clock.pauseAt(new Date(60000))

///|
pub async fn Page::manual_clock(self : Page) -> Unit {
  self.install_clock().wait()
  self.stop_clock().wait()
}

///|
extern "js" fn Page::skip(self : Page, ms : Int32) -> @js_async.Promise[Unit] =
  #| (p,ms) => p.clock.fastForward(ms)

///|
pub async fn Page::advance(
  self : Page,
  steps : Int32,
  step_ms~ : Int32 = 100,
) -> Unit {
  for _ in 0..<steps {
    self.skip(step_ms).wait()
  }
}
