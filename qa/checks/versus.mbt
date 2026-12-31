// Finish a real local match by walking the first player into range and
// repeating the light combo. The other player stands idle. This exercises
// collision, hitstop, KOs and round transitions in the shipping frame loop.

///|
async fn match_result(site : Target, browser : @driver.Browser) -> Unit {
  let p = site.tab(browser)
  p.manual_clock()
  site.open(p)
  p.press("v")
  p.click("[data-key=versus]")
  p.click("[data-cmd=apply]")
  p.click("#start")
  p.press("Enter")
  p.down("d")
  for _ in 0..<80 {
    p.advance(4)
    if p.count("#scores") > 0 {
      break
    }
    p.down("j")
    p.advance(5)
    p.up("j")
  }
  p.up("d")
  p.visible("#scores")
  assert_eq(p.text("#modal-title"), "1P wins")
  assert_eq(p.text("#scores strong"), "2 - 0")
  assert_eq(p.count("#stats p"), 3)
  p.click("[data-cmd=next]")
  p.hidden("#scores")
  p.visible("#fight")
  p.press("Escape")
  p.click("[data-cmd=menu]")
  p.visible("#select")
  p.close()
  site.check()
  println("✓ Local VS · two KOs, match results and rematch")
}
