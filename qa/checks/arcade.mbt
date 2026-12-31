// An ordinary controller can decide when to attack by looking at the visible
// touch buttons. No hidden AI state, player coordinates or damage are read.

///|
async fn arcade(site : Target, browser : @driver.Browser) -> Unit {
  let p = site.tab(browser, touch=true)
  p.manual_clock()
  p.resize(844, 390)
  site.open(p)
  p.press("m")
  p.press("v")
  p.click("[data-key=arcade]")
  p.click("[data-level='0']")
  p.click("[data-cmd=apply]")
  p.click("#start")
  let defeated : Array[String] = []
  let mut expected = "MoonBit"
  for _ in 0..<16 {
    let stage = defeated.length() + 1
    p.press("Escape")
    assert_eq(p.text("#modal .subheading"), "Stage \{stage} / 5")
    p.click("[data-cmd=help]")
    let title = p.text(".moveCard:last-child h3")
    let foe = title.split(" · ").next().unwrap().to_owned()
    assert_eq(foe, expected)
    assert_true(!defeated.contains(foe))
    p.press("Escape")
    p.press("Escape")
    p.press("Enter")
    for _ in 0..<180 {
      if p.count("#scores") != 0 {
        break
      }
      let attack = if p.count("#p0super.full") > 0 {
        "i"
      } else if p.count("#p0skill.cool") > 0 {
        "j"
      } else {
        "l"
      }
      p.down(attack)
      p.advance(3)
      p.up(attack)
      p.advance(1)
    }
    let line = p.text("#modal .subheading")
    match p.text("#modal-title") {
      "Game Over" => assert_eq(line, "Stage \{stage} / 5")
      "Stage Clear!" => {
        defeated.push(foe)
        assert_true(line.has_prefix("Up next · "))
        expected = line.replace(old="Up next · ", new="")
      }
      "Arcade Clear!" => {
        defeated.push(foe)
        assert_eq(stage, 5)
        assert_true(line.contains("Rust"))
        break
      }
      status => fail("Unexpected arcade result " + status)
    }
    p.click("[data-cmd=next]")
  }
  assert_eq(defeated.length(), 5)
  p.press("Escape")
  p.visible("#select")
  p.close()
  site.check()
  println(
    "✓ Arcade · five distinct opponents, next-stage prompts and final results",
  )
}
