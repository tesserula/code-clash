///|
#external
priv type DirectoryOptions

///|
extern "js" fn recursive() -> DirectoryOptions =
  #| () => ({recursive: true})

///|
#module("node:fs")
extern "js" fn mkdir(path : String, options : DirectoryOptions) -> Unit = "mkdirSync"

///|
#module("node:fs")
extern "js" fn write(path : String, data : Bytes) -> Unit = "writeFileSync"

///|
#module("node:fs")
extern "js" fn rename(source : String, destination : String) -> Unit = "renameSync"

///|
#external
priv type FileUrl

///|
#module("node:url")
extern "js" fn file_url(path : String) -> FileUrl = "pathToFileURL"

///|
extern "js" fn FileUrl::href(self : FileUrl) -> String = "url=>url.href"

///|
extern "js" fn decode_base64(data : String) -> Bytes =
  #| data => Buffer.from(data, "base64")

///|
extern "js" fn freeze_transitions(
  page : @driver.Page,
) -> @js_async.Promise[Unit] =
  #| p => p.addStyleTag({content:"*{transition:none!important}"})

///|
extern "js" fn send_cue(
  page : @driver.Page,
  frame : Int32,
  key : String,
  left : Int32,
  right : Int32,
  stage : Int32,
) -> @js_async.Promise[Unit] =
  #| (p,n,key,a,b,s) => p.evaluate(args => window.clashReplay.enqueue(...args), [n,key,a,b,s])

///|
extern "js" fn advance(
  page : @driver.Page,
  target : Int32,
) -> @js_async.Promise[String] =
  #| (p,t) => p.evaluate(frame => window.clashReplay.advance(frame), t)

///|
extern "js" fn screenshot(page : @driver.Page) -> @js_async.Promise[Bytes] =
  #| p => p.screenshot({type:"png"})

///|
extern "js" fn soundtrack(page : @driver.Page) -> @js_async.Promise[String] =
  #| p => p.evaluate(() => new Promise(window.clashReplay.mix))

///|
#external
priv type Encoder

///|
#external
priv type PipeOptions

///|
extern "js" fn pipe_options() -> PipeOptions =
  #| () => ({stdio:["pipe","inherit","inherit"]})

///|
#module("node:child_process")
extern "js" fn spawn(
  command : String,
  args : FixedArray[String],
  opts : PipeOptions,
) -> Encoder = "spawn"

///|
#module("node:child_process")
extern "js" fn exec(command : String, args : FixedArray[String]) -> Unit = "execFileSync"

///|
extern "js" fn Encoder::close(self : Encoder) -> Unit =
  #| process => process.stdin.end()

///|
extern "js" fn Encoder::exited(self : Encoder) -> @js_async.Promise[Int32] =
  #| p => new Promise(done => p.once("close", code => done(code ?? -1)).once("error", () => done(-1)))

///|
extern "js" fn Encoder::on_error(self : Encoder, cb : (String) -> Unit) -> Unit =
  #| (p,f) => p.stdin.on("error", e => f(e.message))

///|
/// Each write completes before taking the next screenshot, so a slow encoder
/// cannot grow an unbounded queue of PNGs in memory.
extern "js" fn Encoder::send(
  self : Encoder,
  frame : Bytes,
) -> @js_async.Promise[Unit] =
  #| (p,img) => new Promise((ok,fail) => p.stdin.write(img, err => err ? fail(err) : ok()))
