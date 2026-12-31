// The single offline response never exposes the project directory.
// Compile on refresh so a failed edit can be fixed without restarting.
///|
#external
priv type Request

///|
#external
priv type Response

///|
#external
priv type Server

///|
#external
priv type Result

///|
#module("node:http")
extern "js" fn server(handle : (Request, Response) -> Unit) -> Server = "createServer"

///|
extern "js" fn Server::listen(
  self : Server,
  port : Int32,
  host : String,
  ready : () -> Unit,
) -> Unit = "(s,p,h,f)=>s.listen(p,h,f)"

///|
extern "js" fn Request::url(self : Request) -> String = "r=>r.url"

///|
extern "js" fn Response::set(
  self : Response,
  key : String,
  value : String,
) -> Unit = "(r,k,v)=>r.setHeader(k,v)"

///|
extern "js" fn Response::status(self : Response, code : Int32) -> Unit = "(r,s)=>r.statusCode=s"

///|
extern "js" fn Response::send(self : Response, value : String) -> Unit = "(r,s)=>r.end(s)"

///|
#module("node:child_process")
extern "js" fn spawn(cmd : String, args : FixedArray[String]) -> Result = "spawnSync"

///|
extern "js" fn Result::ok(self : Result) -> Bool = "r=>r.status===0"

///|
extern "js" fn Result::errors(self : Result) -> String = "r=>String(r.error||r.stderr)"

///|
#module("node:fs")
extern "js" fn read(path : String, encoding : String) -> String = "readFileSync"

///|
fn handle(req : Request, res : Response) -> Unit {
  let path = req.url().split("?").next().unwrap_or("")
  res.set("Cache-Control", "no-store")
  if path != "/" && path != "/index.html" {
    res.status(404)
    res.send("Not found")
    return
  }
  let steps : Array[FixedArray[String]] = [
    ["build", "game/client", "--target", "js", "--release", "--no-render"],
    ["run", "tools/pack", "--target", "js", "--release", "--", "dev"],
  ]
  for args in steps {
    let result = spawn("moon", args)
    if !result.ok() {
      res.status(500)
      res.set("Content-Type", "text/plain; charset=utf-8")
      res.send(result.errors())
      return
    }
  }
  res.set("Content-Type", "text/html; charset=utf-8")
  res.send(read("_build/dev.html", "utf8"))
}

///|
fn main {
  let raw = @env.get_env_var("PORT").unwrap_or("4764")
  let port = @string.parse_int(raw[:]) catch { _ => 0 }
  guard port > 0 && port <= 65535 else { abort("Invalid PORT") }
  server(handle).listen(port, "127.0.0.1", fn() {
    println("Code Clash · http://127.0.0.1:\{port}/")
  })
}
