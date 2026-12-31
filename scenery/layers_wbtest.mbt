///|
test "the floor covers a tall viewport at maximum zoom-out" {
  let s : Scene = {
    view: 480,
    h: 1039,
    y: 627,
    menu: false,
    pad: 138,
    span: 756,
    stage: 0,
    layers: [],
  }
  let scale = 1.0 + round(-0.16 * 0.7 * 100) / 100
  let shake = -6.0
  let bottom = round(shake - s.y * (scale - 1)) + s.bottom() * scale
  assert_true(bottom >= s.h)
}

///|
test "regenerating a scene replays the same local random stream" {
  let first = seeded(1009)
  let weather = seeded(794)
  let expected = Array::makei(50, _ => first())
  let second = seeded(1009)
  for value in expected {
    ignore(weather())
    assert_true(value >= 0 && value < 1 && second() == value)
  }
}
