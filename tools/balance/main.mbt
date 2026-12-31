///|
/// Play each non-mirror pairing on both sides, using the real in-game AI.
/// Run from the repository root: GAME_LANG=en moon run tools/balance -- 8 1
priv struct Score {
  id : Int32
  mut wins : Int32
  mut rounds : Int32
  mut hp : Double
}

///|
fn percent(total : Double, rounds : Int32) -> String {
  let tenths = (total * 1000.0 / rounds.to_double() + 0.5).floor().to_int()
  "\{tenths / 10}.\{tenths % 10}%"
}

///|
fn parse(args : Array[String], index : Int32, default_value : Int32) -> Int32 {
  guard args.get(index) is Some(raw) else { return default_value }
  @string.parse_int(raw[:]) catch {
    _ => -1
  }
}

///|
fn main {
  let args = @env.args()
  let zh = @env.get_env_var("GAME_LANG") != Some("en")
  let repeats = parse(args, 2, 8)
  let level = parse(args, 3, 1)
  if repeats < 1 || level < 0 || level > 2 {
    println(
      if zh {
        "请输入正整数轮数和电脑强度（0、1、2）。"
      } else {
        "Choose a positive run count and a level of 0, 1 or 2."
      },
    )
    @env.exit(2)
  }
  let size = @engine.roster.length()
  let scores = Array::makei(size, id => Score::{
    id,
    wins: 0,
    rounds: 0,
    hp: 0.0,
  })
  let mut draws = 0
  let mut timeouts = 0
  let mut rounds = 0
  let mut seed = 11606
  for _ in 0..<repeats {
    for i in 0..<size {
      for j in 0..<size {
        if i == j {
          continue
        }
        seed += 1
        let m = @engine.Match::new(
          i,
          j,
          "versus",
          level,
          skip_intro=true,
          random=@engine.seeded(seed * 91996713),
        )
        let a = m.players[0]
        let b = m.players[1]
        while m.phase == "fight" {
          if m.frame >= 9200 {
            abort("Round failed to end")
          }
          if m.charge_time > 0 || m.freeze > 0 {
            m.tick(0, 0)
          } else {
            let left = m.ai(a, b)
            m.tick(left, m.ai(b, a))
          }
          ignore(m.drain())
        }
        rounds += 1
        if m.winner < 0 {
          draws += 1
        }
        if m.reason == "timeout" {
          timeouts += 1
        }
        for p in m.players {
          let s = scores[p.id]
          s.rounds += 1
          s.hp += p.hp.to_double() / p.max.to_double()
          if p.side == m.winner {
            s.wins += 1
          }
        }
      }
    }
  }
  if zh {
    let name = ["新手", "普通", "高手"][level]
    println(
      "电脑强度 \{name} 总局数 \{rounds} 平局 \{draws} 超时 \{timeouts}",
    )
    println("| 语言         | 场次    | 胜率     | 平均剩余生命 |")
  } else {
    let name = ["Easy", "Normal", "Hard"][level]
    println(
      "CPU level \{name} Rounds \{rounds} Draws \{draws} Timeouts \{timeouts}",
    )
    println("| Fighter      | Matches | Win rate | Mean HP left |")
  }
  println("|:-------------|--------:|---------:|-------------:|")
  scores.sort_by(fn(a, b) {
    if a.wins != b.wins {
      b.wins - a.wins
    } else {
      a.id - b.id
    }
  })
  for s in scores {
    let name = @engine.roster[s.id].name.pad_end(12, ' ')
    let count = s.rounds.to_string().pad_start(7, ' ')
    let rate = percent(s.wins.to_double(), s.rounds).pad_start(8, ' ')
    let health = percent(s.hp, s.rounds).pad_start(12, ' ')
    println("| \{name} | \{count} | \{rate} | \{health} |")
  }
}
