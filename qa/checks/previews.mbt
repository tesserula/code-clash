// The engine tests verify all 48 moves actually hit the training target.
// Here we check the guide draws each preview and returns to its idle state.

///|
async fn previews(site : Target, browser : @driver.Browser) -> Unit {
  let p = site.tab(browser)
  p.manual_clock()
  site.open(p)
  p.press("m")
  p.press("b")
  for i in 0..<24 {
    assert_eq(p.attr("#guideGrid .selected", "data-index"), i.to_string())
    let still = p.canvas_png("#profile canvas")
    for pair in [("l", "skill"), ("i", "ex")] {
      let (key, action) = pair
      p.press(key)
      p.advance(8)
      assert_eq(p.attr("#profile", "data-move"), action)
      let animated = p.canvas_png("#profile canvas")
      assert_true(
        still != animated,
        msg="No movement in preview \{i} \{action}",
      )
      p.advance(19)
      assert_eq(p.attr("#profile", "data-move"), "")
    }
    p.press("ArrowRight")
  }
  assert_eq(p.text("#profile h2"), "Rust")
  p.press("Escape")
  assert_eq(p.attr(".challenger.left .name", "aria-label"), "1P Rust")
  assert_eq(p.attr(".challenger.right .name", "aria-label"), "CPU MoonBit")
  p.close()
  site.check()
  println(
    "✓ Fighter guide · 48 animated previews, automatic reset and unchanged selections",
  )
}
