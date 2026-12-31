///|
test "track selection follows the arena unless locked" {
  let s = Sound::new(false, 72, 90, -1)
  assert_true(s.current() == 0)
  for i in 0..<5 {
    s.battle(true, false, i)
    assert_true(s.current() == i + 1)
    s.battle(true, true, i)
    assert_true(s.current() == i + 1)
  }
  s.configure(false, 10, 23, 4)
  s.battle(true, false, 0)
  assert_true(s.current() == 4)
  s.configure(false, -5, 101, 99)
  assert_true(s.music == 10 && s.effects == 23 && s.current() == 4)
  s.battle(false, false, 0)
  s.configure(false, 72, 90, -1)
  assert_true(s.current() == 0)
}

///|
test "cue offsets stay inside the two banks" {
  for _, cue in cues {
    assert_true(cue.offset >= 0.0 && cue.offset + cue.duration <= 14.4)
    assert_true(cue.bank == 0 || cue.bank == 1)
    assert_true(cue.gain > 0.0 && cue.speed > 0.0)
  }
}

///|
test "a finishing hit layers stereo attack, bass and an exclusive knockout accent" {
  let m = @engine.Match::new(0, 7, "versus", 1, skip_intro=true)
  m.players[0].x = 103.0
  m.players[1].x = 177.0
  m.players[1].hp = 4
  m.tick(@engine.HEAVY, 0)
  for _ in 0..<20 {
    m.tick(0, 0)
  }
  let hits = m.drain().filter(e => e.name == "hit")
  assert_true(hits.length() == 1)
  let mix = mix_event(hits[0])
  assert_true(mix.layers.any(l => l.name == "blast"))
  assert_true(mix.layers.any(l => l.name == "slam"))
  assert_true(
    mix.layers.all(l => {
      cues.contains(l.name) && l.rate > 0.0 && l.gain > 0.0 && l.pan < 0.0
    }),
  )
  assert_true(mix.layers[0].pan < mix.layers[1].pan)
  assert_true(mix.ducking is Some((gain, time)) && gain < 0.5 && time < 1.0)
}

///|
test "offline capture preserves same-frame ordering and trims skipped actions" {
  let sound = Sound::new(true, 72, 90, -1)
  sound.capture()
  sound.timestamp(0, true)
  sound.play("confirm")
  sound.timestamp(18, false)
  sound.play("heavy")
  sound.duck(0.64, 0.11)
  sound.battle(true, false, 4)
  sound.timestamp(18, true)
  sound.play("punch")
  sound.duck(0.18, 0.45)
  let tape = sound.tape.unwrap()
  assert_true(tape.timeline.length() == 2)
  assert_true(tape.timeline[0].length() == 1)
  let frame = tape.timeline[18]
  assert_true(frame.length() == 3)
  assert_true(frame[0] is Battle(true, false, 4))
  assert_true(frame[1] is Play(voice) && voice.cue.offset == 1.197)
  assert_true(frame[2] is Duck(to, duration) && to == 0.18 && duration == 0.45)
  sound.capture()
  assert_true(sound.tape.unwrap().timeline.is_empty())
}

///|
test "export writes interleaved little-endian PCM" {
  assert_true(
    pcm([1.0F, 0.25F], [-1.0F, -0.125F]) == "AACAPwAAgL8AAIA+AAAAvg==",
  )
}

///|
test "no recording returns an empty result without creating a context" {
  let sound = Sound::new(true, 72, 90, -1)
  let mut result = "pending"
  sound.export_mix(1, fn(text) { result = text })
  assert_true(result == "")
}
