import { language, setLanguage, t } from '../src/i18n.js'
// Play every pair on both sides with the real AI. A diagnostic for outliers, not a human tier list.
import assert from 'node:assert/strict'
import { Match } from '../src/combat.js'
import { roster, levels } from '../src/roster.js'
import { seeded } from '../src/pixels.js'

setLanguage(process.env.GAME_LANG || 'zh')
const zh = language === 'zh'
const repeats = Number(process.argv[2] ?? 8)
const level = Number(process.argv[3] ?? 1)
assert.ok(Number.isSafeInteger(repeats) && repeats > 0, 'Choose a positive number of runs')
assert.ok(Number.isInteger(level) && levels[level], 'Level must be 0, 1 or 2')
let seed = 11606
const scores = roster.map((f) => ({ name: f.name, wins: 0, rounds: 0, hp: 0 }))
let rounds = 0,
  draws = 0,
  timeouts = 0
for (let n = 0; n < repeats; n++) {
  for (const left of roster)
    for (const right of roster) {
      if (left === right) continue
      const match = new Match({
        first: left.id,
        second: right.id,
        mode: 'versus',
        level,
        skipIntro: true,
        random: seeded(++seed * 91996713),
      })
      const [a, b] = match.players
      while (match.phase === 'fight') {
        assert.ok(match.frame < 9200, 'Round failed to end')
        if (match.chargeTime || match.freeze) match.tick()
        else match.tick(match.ai(a, b), match.ai(b, a))
        match.drain()
      }
      rounds++
      if (match.winner === -1) draws++
      if (match.reason === 'timeout') timeouts++
      for (const p of match.players) {
        const s = scores[roster.indexOf(p.ref)]
        s.rounds++
        s.hp += p.hp / p.max
        if (p.side === match.winner) s.wins++
      }
    }
}
console.log(
  zh ? '电脑强度' : 'CPU level',
  t(levels[level]),
  zh ? '总局数' : 'Rounds',
  rounds,
  zh ? '平局' : 'Draws',
  draws,
  zh ? '超时' : 'Timeouts',
  timeouts,
)
console.table(
  scores
    .sort((a, b) => b.wins - a.wins)
    .map((s) => ({
      [zh ? '语言' : 'Fighter']: s.name,
      [zh ? '场次' : 'Matches']: s.rounds,
      [zh ? '胜率' : 'Win rate']: ((100 * s.wins) / s.rounds).toFixed(1) + '%',
      [zh ? '平均剩余生命' : 'Mean HP left']: ((100 * s.hp) / s.rounds).toFixed(1) + '%',
    })),
)
