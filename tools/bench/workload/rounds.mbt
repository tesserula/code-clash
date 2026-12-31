///|
/// 576 ordered pairings at all three levels. Values are read after timing.
/// Columns: frames, events, left/right damage, left/right wins, draws.
let totals : Array[Int32] = Array::make(7, 0)

///|
#export_name("result")
pub fn result(index : Int32) -> Int32 {
  totals[index]
}

///|
/// The initial seed and action order mirror engine/replay_wbtest.mbt.
#export_name("simulate")
pub fn simulate() -> Int32 {
  for k in 0..<totals.length() {
    totals[k] = 0
  }
  let mut checksum = 0
  let count = @engine.roster.length()
  for level in 0..<3 {
    for i in 0..<count {
      for j in 0..<count {
        let m = @engine.Match::new(
          i,
          j,
          "versus",
          level,
          skip_intro=true,
          random=@engine.seeded(100 + i * count + j),
        )
        let a = m.players[0]
        let b = m.players[1]
        let mut events = 0
        while m.phase == "fight" && m.frame < 9200 {
          if m.freeze > 0 || m.charge_time > 0 {
            m.tick(0, 0)
          } else {
            let left = m.ai(a, b)
            m.tick(left, m.ai(b, a))
          }
          events += m.drain().length()
        }
        if m.phase != "ko" {
          return -1
        }
        totals[0] += m.frame
        totals[1] += events
        totals[2] += m.stats[0].damage
        totals[3] += m.stats[1].damage
        totals[4] += m.wins[0]
        totals[5] += m.wins[1]
        if m.winner < 0 {
          totals[6] += 1
        }
        checksum = checksum * 31 + m.frame
        checksum = checksum * 31 + events
        checksum = checksum * 31 + m.stats[0].damage
        checksum = checksum * 31 + m.stats[1].damage
        checksum = checksum * 31 + m.winner
      }
    }
  }
  checksum
}
