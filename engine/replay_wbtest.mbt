///|
/// Compare the migration against the original simulation for every ordered
/// matchup, at each of its three CPU levels. The input oracle does not run
/// during hit stop or EX cut-ins, just like a real opponent.
test "1,728 seeded CPU battles retain the original timings and scores" {
  // Columns: frames, events, damage 1/2, hits 1/2, wins 1/2, parries 1/2, supers.
  let expected = [
    [618002, 31853, 60065, 59610, 5325, 5321, 285, 290, 176, 166, 1471],
    [475380, 34603, 59107, 57346, 5317, 5223, 298, 277, 556, 540, 1552],
    [435066, 35644, 56870, 57165, 5026, 4972, 289, 286, 655, 619, 1582],
  ]
  for level, baseline in expected {
    let totals = Array::make(11, 0)
    for i in 0..<roster.length() {
      for j in 0..<roster.length() {
        let m = Match::new(
          i,
          j,
          "versus",
          level,
          skip_intro=true,
          random=seeded(100 + i * 24 + j),
        )
        let a = m.players[0]
        let b = m.players[1]
        let mut events = 0
        while m.phase == "fight" && m.frame < 9200 {
          if m.freeze > 0 || m.charge_time > 0 {
            m.tick(0, 0)
          } else {
            let cmd = m.ai(a, b)
            m.tick(cmd, m.ai(b, a))
          }
          events += m.drain().length()
        }
        assert_true(m.phase == "ko")
        let f = m.stats[0]
        let s = m.stats[1]
        let result = [
          m.frame,
          events,
          f.damage,
          s.damage,
          f.hits,
          s.hits,
          m.wins[0],
          m.wins[1],
          f.parries,
          s.parries,
          f.supers + s.supers,
        ]
        for k, value in result {
          totals[k] += value
        }
      }
    }
    for k, score in totals {
      assert_true(
        score == baseline[k],
        msg="level \{level}, column \{k}, got \{score} expected \{baseline[k]}",
      )
    }
  }
}

///|
test "all CPU levels can win a match with every fighter" {
  for level in 0..<3 {
    for i in 0..<roster.length() {
      let m = Match::new(0, i, "cpu", level, random=seeded(107 + i))
      while m.phase != "done" && m.frame < 11000 {
        m.tick(0, 0)
      }
      assert_true(m.phase == "done")
      assert_true(m.winner == 1 && m.wins[1] == 2)
      assert_true(m.stats[1].damage >= 240)
    }
  }
}

///|
test "all 576 matchups preserve motion and meter constraints" {
  let random = seeded(9745)
  let commands = [
    0,
    LIGHT,
    HEAVY,
    RIGHT,
    LEFT,
    JUMP | RIGHT,
    GUARD,
    SKILL,
    SUPER,
    JUMP | LEFT,
  ]
  for i in 0..<roster.length() {
    for j in 0..<roster.length() {
      let m = Match::new(i, j, "versus", 1, skip_intro=true)
      m.players[0].x = 135.0
      m.players[1].x = 235.0
      for p in m.players {
        p.meter = 100.0
      }
      let mut x = 0
      let mut y = 0
      for frame in 0..<430 {
        if frame % 9 == 0 {
          x = commands[(random() * commands.length().to_double())
            .floor()
            .to_int()]
          y = commands[(random() * commands.length().to_double())
            .floor()
            .to_int()]
        }
        m.tick(x, y)
        for p in m.players {
          assert_true(p.x >= 32.0 && p.x <= 448.0 && p.y >= 0.0)
          assert_true(p.hp >= 0 && p.hp <= p.max)
          assert_true(p.meter >= 0.0 && p.meter <= 100.0)
          assert_true(p.grit >= 0.0 && p.grit <= 100.0)
        }
        for q in m.bolts {
          assert_true((q.x + q.y).is_finite())
        }
      }
    }
  }
}
