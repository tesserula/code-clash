///|
test "proof accepts roster IDs and display names" {
  assert_true(fighter_index("rust") == Some(0))
  assert_true(fighter_index("MoonBit") == Some(7))
  assert_true(fighter_index("JavaScript") == fighter_index("js"))
  assert_true(fighter_index("C++") == fighter_index("cpp"))
  assert_true(fighter_index("no-such-fighter") is None)
}

///|
test "capture accepts portrait and landscape sizes" {
  assert_true(dimensions("390x844") == Some((390, 844)))
  assert_true(dimensions("1366x768") == Some((1366, 768)))
  assert_true(dimensions("844X390") == Some((844, 390)))
  for spec in ["0x3", "1x-2", "20", "1x1x1", "../x", "10x"] {
    assert_true(dimensions(spec) is None)
  }
}
