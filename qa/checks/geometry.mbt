// Run in Chromium against the offline build. The companion MoonBit probe
// inspects rendered DOM rectangles and installs a single virtual gamepad.

///|
extern "js" fn layout_issue(
  p : @driver.Page,
  section : String,
) -> @js_async.Promise[String] =
  #| (p, section) => p.evaluate(s => globalThis.measureLayout(s), section)

///|
extern "js" fn set_button(
  p : @driver.Page,
  button : Int32,
) -> @js_async.Promise[Unit] =
  #| (p, button) => p.evaluate(id => globalThis.holdPadButton(id), button)

///|
extern "js" fn animation_frame(p : @driver.Page) -> @js_async.Promise[Unit] =
  #| p => p.evaluate(() => new Promise(done => requestAnimationFrame(done)))

///|
async fn next_frame(p : @driver.Page) -> Unit {
  animation_frame(p).wait()
  animation_frame(p).wait()
}

///|
async fn controller(p : @driver.Page, button : Int32) -> Unit {
  set_button(p, button).wait()
  next_frame(p)
  set_button(p, -1).wait()
  next_frame(p)
}

///|
async fn pad_test(p : @driver.Page) -> Unit {
  controller(p, 8)
  p.visible("#guideGrid")
  controller(p, 5)
  controller(p, 2)
  p.visible("#modal.detail #profile[data-move=skill]")
  controller(p, 3)
  p.visible("#profile[data-move=ex]")
  controller(p, 1)
  controller(p, 15)
  assert_eq(p.attr(".challenger.left .name", "aria-label"), "1P Python")
  controller(p, 9)
  p.visible("#fight")
  controller(p, 9)
  p.visible("#modal.pause")
  controller(p, 0)
  p.hidden("#modal")
  p.press("Escape")
  p.click("[data-cmd=menu]")
  p.visible("#select")
  println(
    "✓ Gamepad · guide, preview, fighter select, start, pause and resume",
  )
}

///|
async fn layout(site : Target, browser : @driver.Browser) -> Unit {
  let select_sizes = [
    (320, 480),
    (320, 568),
    (375, 667),
    (390, 844),
    (430, 932),
    (480, 900),
    (768, 1024),
    (820, 820),
    (960, 880),
    (1024, 768),
    (1140, 800),
    (1280, 720),
    (1366, 768),
    (1440, 900),
    (1920, 1080),
    (2560, 1080),
    (568, 320),
    (667, 375),
    (844, 390),
    (960, 540),
  ]
  let guide_sizes = [
    (320, 480),
    (320, 568),
    (390, 844),
    (660, 700),
    (568, 320),
    (667, 375),
    (844, 390),
    (960, 540),
    (1366, 768),
  ]
  let mixer_sizes = [
    (320, 480),
    (390, 844),
    (568, 320),
    (844, 390),
    (768, 1024),
    (1280, 720),
  ]
  let probe = @env.current_dir().unwrap() +
    "/_build/js/release/build/qa/probe/probe.js"
  let p = site.tab(browser)
  site.open(p)
  p.add_module(probe)
  p.press("m")
  pad_test(p)
  for language in ["en", "zh-CN"] {
    assert_eq(p.attr("html", "lang"), language)
    for
      group in [
        ("select", select_sizes),
        ("guide", guide_sizes),
        ("mixer", mixer_sizes),
      ] {
      let (section, sizes) = group
      match section {
        "guide" => p.press("b")
        "mixer" => p.press("n")
        _ => ()
      }
      for size in sizes {
        let (w, h) = size
        p.resize(w, h)
        next_frame(p)
        let issue = layout_issue(p, section).wait()
        assert_true(
          issue == "",
          msg="\{language} \{w}×\{h} \{section} · \{issue}",
        )
      }
      if section != "select" {
        p.press("Escape")
      }
    }
    p.press("g")
    println(
      "✓ \{language} · 20 selection sizes, 9 guide sizes × 24 profiles, 6 mixer sizes",
    )
  }
  p.close()
  site.check()
}
