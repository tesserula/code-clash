///|
fn fx_fixture() -> (@engine.Match, @engine.Event) raise {
  let m = @engine.Match::new(7, 0, "versus", 1, skip_intro=true)
  m.players[0].x = 200
  m.players[1].x = 272
  for frame in 0..<40 {
    m.tick(if frame == 0 { @engine.HEAVY } else { 0 }, 0)
    for e in m.drain() {
      if e.name == "hit" {
        return (m, e)
      }
    }
  }
  fail("The heavy strike did not connect.")
}

///|
test "hit stop freezes the pose but the impact keeps aging" {
  let (m, e) = fx_fixture()
  let fx = Effects::new()
  fx.add(e, m)
  let hit = fx.camera(false)
  assert_true(m.freeze > 0 && hit.flash > 0 && hit.target == 1 && hit.dx > 0)
  assert_true(fx.list.length() == 2)
  fx.update(m)
  assert_true(fx.pose_time == 0 && fx.tick == 1 && fx.camera(false).flash > 0)
  m.freeze = 0
  for _ in 0..<30 {
    fx.update(m)
  }
  assert_true(fx.pose_time == 30 && fx.list.is_empty())
  let settled = fx.camera(false)
  assert_true(
    settled.target == -1 &&
    settled.zoom == 0 &&
    settled.dx == 0 &&
    settled.dy == 0,
  )
}

///|
test "the strongest simultaneous contact drives the camera" {
  let (m, e) = fx_fixture()
  let fx = Effects::new()
  fx.add({ ..e, finisher: true, }, m)
  fx.add({ ..e, name: "block", side: 1, dir: -1, }, m)
  let hit = fx.camera(false)
  assert_true(hit.target == 1 && hit.burst == 1 && hit.zoom > 0)
  let still = fx.camera(true)
  assert_true(still.flash > 0 && still.flash < hit.flash && still.target == 1)
  assert_true(
    still.dx == 0 &&
    still.dy == 0 &&
    still.zoom == 0 &&
    still.burst == 0 &&
    still.offset == 0,
  )
}

///|
test "landings only shake the camera on a slam and only vertically" {
  let (m, e) = fx_fixture()
  let fx = Effects::new()
  let land = { ..e, name: "land", slam: false, }
  fx.add(land, m)
  assert_true(fx.pulse is None && weight(land) == 0)
  fx.add({ ..land, slam: true, }, m)
  let slam = fx.camera(false)
  assert_true(slam.dy > 0 && slam.dx == 0 && slam.zoom == 0 && slam.flash == 0)
}
