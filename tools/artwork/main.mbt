///|
/// After npm run studio:
///   moon run tools/artwork --release -- atlas idle portrait punch
///   moon run tools/artwork --release -- proof rust moonbit go python
/// To capture the current release, use:
///   KEYS=Enter WAIT=300 moon run tools/artwork --release -- capture 1280x720
fn env(key : String, fallback : String) -> String {
  match @env.get_env_var(key) {
    Some(value) if value != "" => value
    _ => fallback
  }
}

///|
fn fighter_index(label : String) -> Int32? {
  let key = label.to_lower()
  @engine.roster.search_by(f => f.id == key || f.name.to_lower() == key)
}

///|
fn dimensions(value : String) -> (Int32, Int32)? {
  guard value.to_lower().split_once("x") is Some((w, h)) else { return None }
  let width = @string.parse_int(w) catch { _ => return None }
  let height = @string.parse_int(h) catch { _ => return None }
  if width > 0 && height > 0 {
    Some((width, height))
  } else {
    None
  }
}

///|
fn png(path : String, url : String) -> Unit raise {
  let prefix = "data:image/png;base64,"
  assert_true(url.has_prefix(prefix), msg="Could not encode " + path)
  write(path, url[prefix.length():].to_owned(), "base64")
  println(path)
}

///|
async fn atlas(
  page : @driver.Page,
  out : String,
  poses : Array[String],
) -> Unit {
  let frame = @string.parse_int(env("FRAME", "0"))
  let dir = @string.parse_int(env("DIR", "1"))
  let scale = @string.parse_double(env("SCALE", "2"))
  assert_true(dir == -1 || dir == 1, msg="DIR must be 1 or -1")
  assert_true(scale.is_finite() && scale > 0, msg="SCALE must be positive")
  if poses.is_empty() {
    poses.push("idle")
  }
  for pose in poses {
    assert_true(
      pose != "" && pose.iter().all(ch => ch >= 'a' && ch <= 'z'),
      msg="Invalid pose " + pose,
    )
    let data = render_atlas(page, pose, frame, dir, scale).wait()
    png("\{out}/\{pose}.png", data)
  }
}

///|
async fn proof(
  page : @driver.Page,
  out : String,
  names : Array[String],
) -> Unit {
  let indices : Array[Int32] = []
  for name in names {
    let id = fighter_index(name)
    assert_true(id is Some(_), msg="Unknown fighter " + name)
    indices.push(id.unwrap())
  }
  let data = render_proof(page, FixedArray::from_array(indices)).wait()
  png(out + "/proof.png", data)
}

///|
async fn capture(page : @driver.Page, sizes : Array[String]) -> Unit {
  let wait = @string.parse_int(env("WAIT", "250"))
  assert_true(wait >= 0, msg="WAIT must be non-negative")
  for key in env("KEYS", "").split(",") {
    if !key.is_empty() {
      page.press(key.to_owned())
    }
  }
  if sizes.is_empty() {
    sizes.push("1280x720")
  }
  // Keep OUT as a filename prefix for capture, e.g. .cache/phone-390x844.png.
  let prefix = env("OUT", ".cache/")
  for size in sizes {
    let dims = dimensions(size)
    assert_true(dims is Some(_), msg="Expected WIDTHxHEIGHT, got " + size)
    let (width, height) = dims.unwrap()
    page.resize(width, height)
    page.wait(wait)
    let file = "\{prefix}\{size}.png"
    page.screenshot(file)
    println(file)
  }
}

///|
async fn main {
  let args = @env.args()
  let cmd = args.get(2).unwrap_or("")
  assert_true(
    ["atlas", "proof", "capture"].contains(cmd),
    msg="moon run tools/artwork --target js --release -- atlas|proof|capture [options]",
  )
  let options = args[3:].to_owned()
  let studio = cmd != "capture"
  let url = if studio {
    let path = "_build/studio.html"
    assert_true(
      @driver.exists(path),
      msg="Build the studio first with npm run studio",
    )
    file_url(path).href()
  } else {
    env("GAME_URL", file_url("index.html").href())
  }
  let browser = @driver.launch()
  defer @async.protect_from_cancel(() => browser.close())
  let page = browser.new_page(locale=env("GAME_LANG", "zh"), offline=studio)
  let errors : Array[String] = []
  page.on_error(message => errors.push(message))
  if !studio {
    observe_console(page, fn(kind, msg) { if kind == "error" { println(msg) } })
  }
  page.go(url)
  page.ready_fonts()
  assert_true(errors.is_empty(), msg=errors.join("\n"))
  if studio {
    let out = env("OUT", ".cache")
    mkdir(out, recursive())
    if cmd == "atlas" {
      atlas(page, out, options)
    } else {
      proof(page, out, options)
    }
  } else {
    capture(page, options)
  }
  assert_true(errors.is_empty(), msg=errors.join("\n"))
}
