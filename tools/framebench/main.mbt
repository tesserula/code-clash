// Compare the two shipped offline pages. Each visit gets a fresh browser
// context, an initial native RAF, and a complete unmeasured pass. The timed
// pass starts with Restart so fighter and scenery caches remain warm.

///|
const FRAME_COUNT = 660

///|
const GROUP = 30

///|
fn check_pixels(
  rgb : FixedArray[Double],
  baseline : FixedArray[Double]?,
) -> Unit raise {
  assert_eq(rgb.length(), 80 * 45 * 3)
  let colors : Map[Int32, Bool] = Map([])
  for i in 0..<(rgb.length() / 3) {
    let k = i * 3
    let key = rgb[k].to_int() * 65536 +
      rgb[k + 1].to_int() * 256 +
      rgb[k + 2].to_int()
    colors[key] = true
  }
  assert_true(
    colors.length() > 32,
    msg="The arena canvas is blank or incomplete",
  )
  if baseline is Some(reference) {
    let mut delta = 0.0
    for i, value in rgb {
      delta += (value - reference[i]).abs()
    }
    let error = delta / rgb.length().to_double()
    println(
      "  Canvas RGB mean absolute error versus first run  \{fixed(error)} / 255",
    )
    assert_true(
      error < 8.0,
      msg="The arena frames differ. Inspect the saved screenshots.",
    )
  }
}

///|
async fn replay(p : @driver.Page) -> Array[Double] {
  p.press("Enter")
  ignore(batch(p, -2, 0).wait())
  let times : Array[Double] = []
  // Short batches let Chromium consume pending drawing commands between
  // tasks. Driver traffic and input dispatch never enter the frame timer.
  for start = 0; start < FRAME_COUNT; start = start + GROUP {
    let samples = batch(p, start, GROUP).wait()
    for ms in samples {
      times.push(ms)
    }
    match start + GROUP {
      30 => assert_eq(p.count("#banner :nth-child(2).call[data-kind=move]"), 1)
      90 => assert_eq(p.count("#banner :first-child.call[data-kind=move]"), 1)
      450 =>
        assert_eq(p.count("#banner :first-child.call[data-kind=superName]"), 1)
      630 =>
        assert_eq(p.count("#banner :nth-child(2).call[data-kind=superName]"), 1)
      _ => ()
    }
  }
  assert_eq(times.length(), FRAME_COUNT)
  assert_eq(p.count("#fight:not([hidden])"), 1)
  assert_eq(p.count("#curtain:not([hidden])"), 0)
  times
}

///|
async fn trial(
  browser : @driver.Browser,
  backend : String,
  path : String,
  run : Int32,
  dir : String,
) -> (Trial, FixedArray[Double]) {
  let page = browser.new_page(
    width=1280,
    height=720,
    locale="en-US",
    offline=true,
  )
  defer @async.protect_from_cancel(() => page.close())
  page.timeout(15000)
  let errors : Array[String] = []
  page.on_error(fn(msg) {
    println(msg)
    errors.push(msg)
  })
  install(page, "_build/js/release/build/tools/framebench/probe/probe.js").wait()
  page.go(path_url(path).href())
  // DOMContentLoaded alone does not mean an async WebAssembly module ran.
  await_first(page).wait()
  page.visible("#portraits .face")
  page.ready_fonts()
  let initial = batch(page, -1, 0).wait()
  if run == 1 && backend == "JS" {
    println(browser_info(page).wait())
  }
  assert_eq(page.attr("#sound", "aria-pressed"), "false")
  page.click("#mode")
  page.click("[data-key=versus]")
  page.click("[data-cmd=apply]")
  page.click("#start")
  ignore(replay(page))
  page.press("Escape")
  page.click("[data-cmd=retry]")
  let frames = replay(page)
  if run == 1 {
    page.screenshot("\{dir}/\{backend}.png")
  }
  let pixels = batch(page, -3, 0).wait()
  if @env.get_env_var("FRAMEBENCH_LIVE") == Some("1") {
    page.press("Escape")
    page.click("[data-cmd=retry]")
    page.press("Enter")
    ignore(batch(page, -2, 0).wait())
    let gaps = live(page, FRAME_COUNT).wait().iter().collect()
    assert_eq(gaps.length(), FRAME_COUNT)
    assert_eq(page.count("#fight:not([hidden])"), 1)
    assert_eq(page.count("#curtain:not([hidden])"), 0)
    check_pixels(batch(page, -3, 0).wait(), Some(pixels))
    write("\{dir}/\{backend}-\{run}-raf.json", @json.to_json(gaps).stringify())
    let late = gaps.filter(t => t > 25.0).length()
    let hz = fixed(1000.0 / average(gaps))
    println(
      "  Native RAF  \{hz} Hz, \{late}/\{FRAME_COUNT} intervals above 25 ms",
    )
  }
  assert_true(errors.is_empty(), msg=errors.join("\n"))
  let result = Trial::{
    backend,
    run,
    ready_ms: initial[0],
    first_ms: initial[1],
    draw_ms: initial[2],
    frames_ms: frames,
  }
  (result, pixels)
}

///|
async fn main {
  let args = @env.args()
  let smoke = args.contains("--smoke")
  let rounds = match args.get(2) {
    Some("--smoke") => 1
    Some(value) => @string.parse_int(value[:])
    None => 4
  }
  assert_true(
    rounds > 0 && (smoke || rounds % 2 == 0),
    msg="Choose an even number of rounds for balanced order.",
  )
  let js = ("JS", @env.get_env_var("FRAMEBENCH_JS").unwrap_or("index.html"))
  let wasm = (
    "Wasm-GC",
    @env.get_env_var("FRAMEBENCH_WASM").unwrap_or("_build/wasm/index.html"),
  )
  let dir = @env.get_env_var("FRAMEBENCH_OUT").unwrap_or(
    if smoke {
      ".cache/framebench-smoke"
    } else {
      ".cache/framebench"
    },
  )
  for path in (if smoke { [js.1] } else { [js.1, wasm.1] }) {
    assert_true(
      @driver.exists(path),
      msg="Build " + path + " before running the benchmark.",
    )
  }
  let browser = @driver.launch()
  defer @async.protect_from_cancel(() => browser.close())
  let all : Array[Trial] = []
  let mut reference : FixedArray[Double]? = None
  println(
    "Offline 1280×720, muted, local VS, 60 Hz fixed replay, \{FRAME_COUNT} warm-up + \{FRAME_COUNT} timed callbacks per fresh page",
  )
  for i in 0..<rounds {
    let order = if smoke {
      [js]
    } else if i % 2 == 0 {
      [js, wasm]
    } else {
      [wasm, js]
    }
    for entry in order {
      let (label, path) = entry
      println("Round \{i+1}/\{rounds} · \{label} · \{path}")
      let (result, pixels) = trial(browser, label, path, i + 1, dir)
      check_pixels(pixels, reference)
      if reference is None {
        reference = Some(pixels)
      }
      all.push(result)
    }
  }
  report(all, smoke)
  write(dir + "/samples.json", @json.to_json(all).stringify())
  println("Screenshots and raw samples saved in " + dir)
}
