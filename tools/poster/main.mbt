// Run with GAME_LANG=en for the English versions. OUT redirects both files.

///|
extern "js" fn mkdir(path : String) -> @js_async.Promise[Unit] =
  #| path => import("node:fs/promises").then(fs => fs.mkdir(path, {recursive:true}))

///|
#module("node:fs")
extern "js" fn write(path : String, data : String, encoding : String) -> Unit = "writeFileSync"

///|
async fn main {
  let lang = @ui.resolve_language(
    @env.get_env_var("GAME_LANG").unwrap_or("zh"),
    "",
    [],
  )
  let out = @env.get_env_var("OUT").unwrap_or(
    if lang == "zh" {
      "preview"
    } else {
      "preview/en"
    },
  )
  let root = @env.current_dir().unwrap() + "/_build/"
  let browser = @driver.launch()
  defer @async.protect_from_cancel(() => browser.close())
  let page = browser.new_page(locale=lang, width=1440, height=900)
  let errors : Array[String] = []
  page.on_error(fn(msg) {
    errors.push(msg)
    println(msg)
  })
  page.go("file://" + root + "studio.html?lang=" + lang)
  page.visible("#title canvas")
  page.ready_fonts()
  page.add_module(root + "js/release/build/tools/poster/art/art.js")
  mkdir(out).wait()
  for name in ["banner", "play", "language", "star", "roster", "arenas"] {
    let png = page.canvas_png("#" + name + "-poster")
    assert_true(errors.is_empty(), msg=errors.join("\n"))
    write(out + "/" + name + ".png", png, "base64")
  }
  println("Rendered the README banner, 24 profiles and 5 arenas to " + out)
}
