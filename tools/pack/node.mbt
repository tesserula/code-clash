// Node's synchronous filesystem and subprocess APIs for the release CLI.

///|
#module("node:fs")
extern "js" fn read_text(path : String, encoding : String) -> String = "readFileSync"

///|
#module("node:fs")
extern "js" fn read_bytes(path : String) -> Bytes = "readFileSync"

///|
#module("node:fs")
extern "js" fn write(path : String, text : String) -> Unit = "writeFileSync"

///|
#module("node:fs")
extern "js" fn copy(source : String, dest : String) -> Unit = "copyFileSync"

///|
#module("node:fs")
extern "js" fn rename(source : String, dest : String) -> Unit = "renameSync"

///|
#module("node:fs")
extern "js" fn exists(path : String) -> Bool = "existsSync"

///|
#module("node:fs")
extern "js" fn list(path : String) -> FixedArray[String] = "readdirSync"

///|
#module("node:fs")
extern "js" fn mkdir(path : String) -> Unit = "mkdirSync"

///|
#module("node:fs")
extern "js" fn mkdtemp(prefix : String) -> String = "mkdtempSync"

///|
#external
priv type RemoveOptions

///|
extern "js" fn recursive() -> RemoveOptions = "() => ({recursive: true, force: true})"

///|
#module("node:fs")
extern "js" fn remove(path : String, options : RemoveOptions) -> Unit = "rmSync"

///|
#external
priv type FileInfo

///|
#module("node:fs")
extern "js" fn lstat(path : String) -> FileInfo = "lstatSync"

///|
extern "js" fn FileInfo::size(self : FileInfo) -> Double = "s => s.size"

///|
#module("node:child_process")
extern "js" fn exec(program : String, args : FixedArray[String]) -> Unit = "execFileSync"

///|
extern "js" fn FileInfo::is_directory(self : FileInfo) -> Bool =
  #| s => s.isDirectory()

///|
extern "js" fn FileInfo::is_file(self : FileInfo) -> Bool =
  #| s => s.isFile()
