///|
#external
priv type FileUrl

///|
#module("node:url")
extern "js" fn file_url(path : String) -> FileUrl = "pathToFileURL"

///|
extern "js" fn FileUrl::href(self : FileUrl) -> String = "url => url.href"

///|
#external
priv type Options

///|
extern "js" fn recursive() -> Options = "() => ({recursive:true})"

///|
#module("node:fs")
extern "js" fn mkdir(path : String, options : Options) -> Unit = "mkdirSync"

///|
#module("node:fs")
extern "js" fn write(path : String, data : String, encoding : String) -> Unit = "writeFileSync"

///|
extern "js" fn render_atlas(
  page : @driver.Page,
  pose : String,
  frame : Int32,
  dir : Int32,
  scale : Double,
) -> @js_async.Promise[String] =
  #| (p, ...args) => p.evaluate(a => window.clashArtwork.atlas(...a).toDataURL(), args)

///|
extern "js" fn render_proof(
  page : @driver.Page,
  ids : FixedArray[Int32],
) -> @js_async.Promise[String] =
  #| (p, ids) => p.evaluate(a => window.clashArtwork.proof(a).toDataURL(), Array.from(ids))

///|
extern "js" fn observe_console(
  page : @driver.Page,
  callback : (String, String) -> Unit,
) -> Unit =
  #| (p, cb) => p.on("console", msg => cb(msg.type(), msg.text()))
