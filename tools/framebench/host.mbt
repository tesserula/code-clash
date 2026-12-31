///|
#external
priv type Url

///|
#module("node:url")
extern "js" fn path_url(path : String) -> Url = "pathToFileURL"

///|
extern "js" fn Url::href(self : Url) -> String = "url => url.href"

///|
extern "js" fn install(
  page : @driver.Page,
  path : String,
) -> @js_async.Promise[Unit] =
  #| (p,path) => p.addInitScript({path})

///|
extern "js" fn await_first(page : @driver.Page) -> @js_async.Promise[Unit] =
  #| p => p.waitForFunction(() => typeof window.codeClashFrameBatch === "function", null, {polling:10})

///|
extern "js" fn batch(
  page : @driver.Page,
  start : Int32,
  count : Int32,
) -> @js_async.Promise[FixedArray[Double]] =
  #| (p,start,count) => p.evaluate(([i,n]) => Array.from(window.codeClashFrameBatch(i,n)), [start,count])

///|
extern "js" fn browser_info(page : @driver.Page) -> @js_async.Promise[String] =
  #| p => p.evaluate(() => navigator.userAgent)

///|
extern "js" fn live(
  page : @driver.Page,
  frames : Int32,
) -> @js_async.Promise[FixedArray[Double]] =
  #| (p,n) => p.evaluate(n => new Promise(done => window.codeClashLive(n, done)), n)

///|
#module("node:fs")
extern "js" fn write(path : String, data : String) -> Unit = "writeFileSync"
