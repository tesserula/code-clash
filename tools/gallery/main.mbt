///|
extern "js" fn prepare(p : @driver.Page) -> @js_async.Promise[Unit] =
  #| p=>p.addStyleTag({content:'*{transition:none!important}'})

///|
extern "js" fn scene(
  p : @driver.Page,
  k : String,
  n : Int32,
) -> @js_async.Promise[Unit] =
  #| (p,k,n)=>p.evaluate(args=>window.clashGallery(...args),[k,n])

///|
extern "js" fn mkdir(path : String) -> @js_async.Promise[Unit] =
  #| path=>import("node:fs/promises").then(fs=>fs.mkdir(path,{recursive:true}))

///|
async fn main {
  let lang = @env.get_env_var("GAME_LANG").unwrap_or("zh")
  let out = @env.get_env_var("OUT").unwrap_or(".cache/gallery")
  let task = @env.args().get(2).unwrap_or("all")
  let browser = @driver.launch()
  defer @async.protect_from_cancel(() => browser.close())
  let page = browser.new_page(locale=lang, width=1440, height=900)
  let errors : Array[String] = []
  page.on_error(msg => errors.push(msg))
  page.go("file://" + @env.current_dir().unwrap() + "/_build/studio.html")
  page.ready_fonts()
  prepare(page).wait()
  mkdir(out).wait()
  async fn snap(key : String, w : Int32, h : Int32, index : Int32) -> Unit {
    page.resize(w, h)
    scene(page, key, index).wait()
    let name = if index < 0 { key } else { "\{key}-\{index}" }
    page.screenshot("\{out}/\{name}.png")
  }
  if task is ("all" | "menu") {
    for key in ["home", "p2", "p3", "mode", "help"] {
      snap(key, 1440, 900, -1)
    }
    snap("help-small", 390, 844, -1)
  }
  if task is ("all" | "action") {
    for
      key in [
        "punch", "wheel", "wheelhit", "kick", "super", "ko", "pause", "next",
      ] {
      snap(key, 1440, 900, -1)
    }
  }
  if task is ("all" | "mobile") {
    for key in ["touch", "dual"] {
      snap(key, 390, 844, -1)
      snap(key + "-land", 844, 390, -1)
    }
  }
  if task is ("all" | "stages") {
    for i in 0..<5 {
      snap("map", 1200, 750, i)
    }
  }
  if task is ("all" | "roster") {
    for i in 0..<24 {
      snap("skill", 960, 540, i)
    }
  }
  assert_true(errors.is_empty(), msg=errors.join("\n"))
  println("Gallery · \{task} · \{out}")
}
