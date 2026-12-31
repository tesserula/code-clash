///|
async fn wait_for_sources(
  page : @driver.Page,
  count : () -> Int32,
  minimum : Int32,
) -> Unit {
  for _ in 0..<300 {
    if count() >= minimum {
      return
    }
    page.wait(40)
  }
  fail("Expected at least \{minimum} Web Audio sources. Saw \{count()}.")
}

///|
async fn music(site : Target, browser : @driver.Browser) -> Unit {
  let p = site.tab(browser)
  let mut sources = 0
  let mut running = false
  p.observe_audio(
    fn(kind) { if kind == "AudioBufferSource" { sources += 1 } },
    fn(state) { if state == "running" { running = true } },
  )
  site.open(p)
  assert_eq(site.tracks.length(), 0)
  assert_eq(sources, 0)
  p.click("#sound")
  assert_eq(p.count("[data-song]"), 6)
  // A lobby loop and the menu click both require decoded buffers.
  wait_for_sources(p, () => sources, 2)
  assert_true(running)
  let tracks = [
    "Boot Sequence", "Moonlit Woods", "Neon Pulse", "Sunset Route", "Aurora Echo",
    "Core Overload",
  ]
  for i, title in tracks {
    if i != 0 {
      let n = sources
      let song = "[data-song='\{i}']"
      p.click(song)
      assert_eq(p.attr(song, "aria-pressed"), "true")
      wait_for_sources(p, () => sources, n + 1)
    }
    includes(p, "#playing", title)
  }
  assert_eq(site.tracks.length(), if site.offline { 0 } else { 8 })
  p.click("#autoMusic")
  assert_eq(p.attr("#autoMusic", "aria-pressed"), "true")
  p.click("#mute")
  assert_eq(p.attr("#mute", "aria-pressed"), "false")
  includes(p, "#playing", "Sound off")
  p.press("m")
  p.focus("#mix-music")
  p.press("ArrowLeft")
  assert_eq(p.text("#amount-music"), "71%")
  p.click(".mixFoot .primary")
  site.open(p)
  p.press("n")
  assert_eq(p.text("#amount-music"), "71%")
  p.click("[data-cmd=reset]")
  assert_eq(p.text("#amount-music"), "72%")
  assert_eq(p.text("#amount-effects"), "90%")
  p.press("Escape")
  p.close()
  site.check()
  println(
    "✓ Web Audio · lobby and fight tracks, effects, mute, volume and storage",
  )
}
