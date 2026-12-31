///|
test "all screenshots and scene cuts fit in the output timeline" {
  let cues = timeline()
  let mut prior = -1
  let mut advancing = false
  let mut skipped = 0
  let stages : Array[Int32] = []
  for c in cues {
    assert_true(c.frame >= prior && c.frame < FRAMES)
    match c.action {
      "intro" | "fight" => stages.push(c.stage)
      "mute" => advancing = true
      "advance" if advancing => skipped += c.a
      "unmute" => advancing = false
      _ => ()
    }
    prior = c.frame
  }
  assert_eq(stages, [0, 1, 2, 3, 4, 0])
  assert_true(!advancing && skipped == 180)
  for (frame, _) in shots {
    assert_true(frame >= 0 && frame < FRAMES)
  }
}

///|
/// Each input sequence must still connect after changes to speed, reach or
/// hit stop. The final cut must show a knockout, not an unfinished round.
test "the recorded inputs still land attacks and end on a knockout" {
  let durations = [924, 300, 300, 258, 300]
  for index, track in tracks {
    let m = @engine.Match::new(
      track.first,
      track.second,
      "versus",
      1,
      skip_intro=true,
    )
    let mut left = 0
    let mut right = 0
    let mut command = 0
    for frame in 0..<durations[index] {
      while command < track.pads.length() {
        let (when, a, b) = track.pads[command]
        if when > frame {
          break
        }
        assert_eq(when, frame)
        left = a
        right = b
        command += 1
      }
      m.tick(left, right)
    }
    assert_eq(command, track.pads.length())
    assert_true(m.stats.any(s => s.damage > 0))
    if index == 0 {
      assert_eq(m.phase, "ko")
    }
  }
}
