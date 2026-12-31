///|
/// Both release artifacts run in one Node isolate. No host callbacks occur
/// during a sweep. The WASM module needs no imports.
#external
priv type Backend

///|
#module("node:child_process")
extern "js" fn exec(program : String, args : FixedArray[String]) -> Bytes = "execFileSync"

///|
#module("node:fs")
extern "js" fn read(path : String) -> Bytes = "readFileSync"

///|
#external
priv type Url

///|
#module("node:url")
extern "js" fn file_url(path : String) -> Url = "pathToFileURL"

///|
extern "js" fn load_js(url : Url) -> @js_async.Promise[Backend] =
  #| url => import(url.href)

///|
extern "js" fn load_wasm(bytes : Bytes) -> Backend =
  #| bytes => new WebAssembly.Instance(new WebAssembly.Module(bytes)).exports

///|
extern "js" fn Backend::simulate(self : Backend) -> Int32 = "m => m.simulate()"

///|
extern "js" fn Backend::result(self : Backend, index : Int32) -> Int32 = "(m, i) => m.result(i)"

///|
extern "js" fn millis() -> Double = "() => performance.now()"

///|
extern "js" fn host() -> String =
  #| () => [process.version, process.versions.v8, process.platform, process.arch].join(" ")
