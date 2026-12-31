// Production smoke tests. All interactions use visible controls or physical
// keyboard / touchscreen input. No game global or test build is required.

///|
priv struct Target {
  url : String
  offline : Bool
  local_pages : Bool
  errors : Array[String]
  tracks : Map[String, Bool]
}

///|
fn target(pages : Bool) -> Target {
  let (url, local_pages) = if pages {
    match @env.get_env_var("PAGES_URL") {
      Some(base) if base != "" =>
        (if base.has_suffix("/") { base } else { base + "/" }, false)
      _ => ("http://localhost/code-clash/", true)
    }
  } else {
    let path = @env.get_env_var("GAME_PATH").unwrap_or("index.html")
    let full = if path.has_prefix("/") {
      path
    } else {
      @env.current_dir().unwrap() + "/" + path
    }
    ("file://" + full, false)
  }
  { url, offline: !pages, local_pages, errors: [], tracks: Map([]), }
}

///|
async fn Target::tab(
  self : Target,
  browser : @driver.Browser,
  locale~ : String = "en-US",
  touch~ : Bool = false,
) -> @driver.Page {
  let page = browser.new_page(
    locale~,
    width=if touch { 390 } else { 1280 },
    height=if touch { 844 } else { 720 },
    touch~,
    offline=self.offline,
  )
  page.timeout(if self.offline { 8000 } else { 30000 })
  page.on_error(msg => self.errors.push(msg))
  if self.local_pages {
    page.serve_pages(@env.current_dir().unwrap() + "/dist")
  }
  page.on_request(fn(url) {
    if self.offline && url.has_prefix("http") {
      self.errors.push("Unexpected network request " + url)
    }
  })
  page.on_response(fn(url, status) {
    if status >= 400 {
      self.errors.push("\{status} \{url}")
    }
    if url.has_suffix(".mp3") {
      self.tracks[url] = true
      if !url.has_prefix(self.url + "assets/") {
        self.errors.push("Wrong asset base " + url)
      }
    }
  })
  page
}

///|
async fn Target::open(
  self : Target,
  page : @driver.Page,
  suffix~ : String = "",
) -> Unit {
  page.go(self.url + suffix)
  page.visible("#portraits .face")
  page.ready_fonts()
  assert_eq(page.count(".face"), 8)
  assert_true(page.has_font("22px Pixel", "开始对战 Code Clash"))
  self.check()
}

///|
fn Target::check(self : Target) -> Unit raise {
  assert_true(self.errors.is_empty(), msg=self.errors.join("\n"))
}

///|
async fn includes(
  page : @driver.Page,
  selector : String,
  expected : String,
) -> Unit {
  let actual = page.text(selector)
  assert_true(
    actual.contains(expected),
    msg="\{selector} expected \{expected}, got \{actual}",
  )
}

///|
async fn run(engine : String, pages : Bool) -> Unit {
  let browser = @driver.launch(engine~)
  defer @async.protect_from_cancel(() => browser.close())
  let site = target(pages)
  if engine == "chromium" {
    music(site, browser)
    if !pages {
      layout(site, browser)
    }
  }
  desktop(site, browser)
  mobile(site, browser)
  if engine == "chromium" {
    simultaneous_touch(site, browser)
    match_result(site, browser)
    if !pages {
      previews(site, browser)
      arcade(site, browser)
    }
  }
  site.check()
  println("✓ \{engine} · \{site.url}")
}

///|
async fn main {
  let pages = @env.args().contains("pages")
  if pages {
    run("chromium", true)
    return
  }
  let names = @env.get_env_var("ENGINES").unwrap_or("chromium,firefox,webkit")
  for name in names.split(",") {
    let engine = name.trim().to_owned()
    assert_true(
      ["chromium", "firefox", "webkit"].contains(engine),
      msg="Unknown engine " + engine,
    )
    if engine == "chromium" || @driver.installed(engine) {
      run(engine, false)
    } else {
      println("Skipped optional engine " + engine)
    }
  }
}
