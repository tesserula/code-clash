///|
test "a tap between ticks is consumed once, even if the key is already up" {
  let input = Input::new(false)
  assert_true(input.press("KeyJ"))
  input.held.remove("KeyJ")
  assert_true(input.press("ArrowDown"))
  assert_eq(input.sample(), (@engine.LIGHT, @engine.GUARD))
  assert_eq(input.sample(), (0, @engine.GUARD))
  assert_false(input.press("KeyG"))
  input.clear()
  assert_eq(input.sample(), (0, 0))
}

///|
test "aliases for super remain independent, and both players can move" {
  let input = Input::new(false)
  for code in ["Space", "KeyI", "KeyD", "Numpad0", "Numpad4", "ArrowLeft"] {
    assert_true(input.press(code))
  }
  let both = (@engine.SUPER | @engine.RIGHT, @engine.SUPER | @engine.LEFT)
  assert_eq(input.sample(), both)
  input.held.remove("Space")
  input.held.remove("Numpad4")
  assert_eq(input.sample(), both)
  input.held.remove("KeyI")
  input.held.remove("Numpad0")
  assert_eq(input.sample(), (@engine.RIGHT, @engine.LEFT))
}

///|
test "arcade starts at the selected opponent and never repeats later rivals" {
  let random = @scenery.seeded(2027)
  for first in 0..<@engine.roster.length() {
    for rival in 0..<@engine.roster.length() {
      let path = ladder(first, rival, random)
      assert_eq(path.length(), 5)
      assert_eq(path[0], rival)
      for i in 1..<5 {
        assert_true(path[i] != first)
        assert_true(path[i] >= 0 && path[i] < @engine.roster.length())
        for j in 0..<i {
          assert_true(path[i] != path[j])
        }
      }
    }
  }
}

///|
test "saved settings only accept integral values inside the allowed range" {
  let cases : Array[(Json, Int32)] = [
    (0, 0),
    (100, 100),
    (1.5, 72),
    (-1, 72),
    (101, 72),
    ("1", 72),
    (false, 72),
  ]
  for item in cases {
    assert_eq(option_int(item.0, 0, 100, 72), item.1)
  }
}
