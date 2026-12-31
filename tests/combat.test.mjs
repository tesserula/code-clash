import { test } from 'node:test'
import assert from 'node:assert/strict'
import { roster, byId } from '../src/roster.js'
import { Match, keys as K, roundFrames, animation } from '../src/combat.js'
import { seeded } from '../src/pixels.js'
import { ability, meleeStyles } from '../src/skills.js'

function versus(first = 'rust', second = 'moonbit', distance = 74) {
  const m = new Match({ first, second, mode: 'versus', skipIntro: true })
  m.players[0].x = 135
  m.players[1].x = 135 + distance
  return m
}
function frames(m, n, a = 0, b = 0) {
  for (let i = 0; i < n; i++) m.tick(a, b)
}
function until(m, check, cap = 360) {
  for (let i = 0; i < cap; i++) {
    if (check()) return
    m.tick()
  }
  assert.fail('condition was not reached within ' + cap + ' frames')
}
test('24 selectable fighters with independent move profiles', () => {
  assert.equal(roster.length, 24)
  for (const field of ['id', 'name', 'move', 'style', 'superName', 'code']) {
    assert.equal(new Set(roster.map((f) => f[field])).size, 24, field)
  }
  for (const f of roster) {
    assert.equal(byId[f.id], f)
    assert.ok(f.power * f.speed * f.life > 0.85)
    const spec = ability(f.style, false)
    assert.ok(spec.total > spec.active + spec.start)
    assert.equal(meleeStyles.has(f.style), spec.reach > 0)
  }
})

test('normal ranges, attack windup, tilt and hit stop', () => {
  const m = versus()
  const [a, b] = m.players
  m.tick(K.light)
  assert.equal(animation(a, m), 'wind')
  frames(m, 3)
  assert.equal(b.hp, b.max)
  m.tick()
  assert.equal(b.max - b.hp, 6)
  assert.equal(animation(a, m), 'punch')
  assert.equal(animation(b, m), 'hurt')
  const t = m.left,
    x = b.x
  frames(m, m.freeze)
  assert.equal(m.left, t)
  assert.equal(b.x, x)
  frames(m, 60)
  assert.equal(m.stats[0].hits, 1)
  assert.equal(m.stats[0].damage, 6)
  assert.equal(b.hp, b.damageBar)
  const far = versus('c', 'go', 120)
  frames(far, 70, K.light)
  assert.equal(far.stats[0].hits, 0)
  assert.equal(far.players[0].move, null)
})
test('a confirmed hold is capped at three hits and a whiff does not auto-fire', () => {
  const m = versus()
  frames(m, 125, K.light)
  assert.equal(m.stats[0].combo, 3)
  assert.equal(m.stats[0].hits, 3)
  assert.equal(m.players[0].move, null)
  assert.equal(m.players[0].combo, 0)
})
test('jab can cancel into heavy and skill', () => {
  for (const move of [K.heavy, K.skill]) {
    const m = versus('rust', 'c', 65)
    m.tick(K.light)
    frames(m, 8)
    m.tick(move)
    frames(m, 50)
    assert.ok(m.stats[0].combo >= 2)
    assert.ok(m.stats[0].damage > 13)
  }
})
test('guard blocks, perfect guard parries, guard crush eventually breaks a turtle', () => {
  const m = versus()
  frames(m, 9, 0, K.guard)
  m.tick(K.heavy, K.guard)
  frames(m, 17, 0, K.guard)
  assert.equal(m.stats[1].blocks, 1)
  assert.equal(m.players[1].hp, m.players[1].max)
  assert.ok(m.players[1].grit < 100)
  const perfect = versus()
  frames(perfect, 6, K.light, K.guard)
  assert.equal(perfect.stats[1].parries, 1)
  assert.ok(perfect.players[0].stun > 0)
  assert.ok(perfect.players[1].meter >= 20)
  const turtle = versus()
  frames(turtle, 10, 0, K.guard)
  turtle.players[1].grit = 18
  turtle.tick(K.heavy, K.guard)
  frames(turtle, 17, 0, K.guard)
  assert.ok(turtle.stats[0].damage > 0)
  assert.ok(turtle.drain().some((e) => e.type === 'break'))
})
test('a defensive reversal grants one brief damage advantage', () => {
  const m = versus()
  m.tick(K.light, K.guard)
  frames(m, 10, 0, K.guard)
  m.tick(0, K.light)
  frames(m, 7)
  assert.equal(m.stats[1].parries, 1)
  assert.ok(m.stats[1].damage > 6)
  assert.equal(m.players[1].riposte, 0)
})
test('position constraints, jumps, side changes and double taps', () => {
  const m = versus('go', 'ruby', 55)
  m.tick(K.right | K.jump)
  assert.ok(m.players[0].y > 0)
  frames(m, 48, K.right)
  assert.ok(m.players[0].x > m.players[1].x)
  assert.equal(m.players[0].dir, -1)
  assert.equal(m.players[0].y, 0)
  m.tick()
  m.tick(K.right)
  m.tick()
  m.tick(K.right)
  assert.ok(m.players[0].dash > 0)
  frames(m, 240, K.right, K.left)
  assert.equal(m.players[0].x, 448)
  assert.equal(m.players[1].x, 32)
  frames(m, 230, K.left, K.right)
  assert.ok(m.players[0].x - m.players[1].x >= 49)
})
test('every normal spell has a practical range and hits in both directions', () => {
  for (const role of roster) {
    for (const dir of [1, -1]) {
      const m = versus(role.id, 'rust', 75)
      if (dir < 0) [m.players[1].x, m.players[0].x] = [m.players[0].x, m.players[1].x]
      m.tick(K.skill)
      assert.ok(m.players[0].cool > 0)
      frames(m, 229)
      assert.ok(m.stats[0].damage >= 8, role.name + ' ' + dir + ' damage = ' + m.stats[0].damage)
      assert.ok(m.drain().filter((e) => e.type === 'cast').length === 1, role.name)
      assert.equal(m.bolts.length, 0, role.name)
      assert.equal(m.players[0].cool, 0)
    }
  }
})
test('super move requires energy and does more damage than a standard cast at close range', () => {
  for (const f of roster) {
    const m = versus(f.id, 'rust', 75)
    const reg = versus(f.id, 'rust', 75)
    m.tick(K.super)
    assert.equal(m.players[0].move, null)
    assert.ok(m.drain().some((e) => e.type === 'low'))
    m.players[0].meter = 100
    m.tick()
    m.tick(K.super)
    reg.tick(K.skill)
    assert.equal(m.players[0].meter, 0)
    assert.equal(m.charge, 0)
    assert.ok(m.chargeTime > 0)
    frames(m, 245)
    frames(reg, 245)
    assert.ok(
      m.stats[0].damage > reg.stats[0].damage,
      f.id + ' ' + m.stats[0].damage + ' vs ' + reg.stats[0].damage,
    )
    assert.equal(m.stats[0].supers, 1)
    assert.equal(m.charge, null)
    assert.equal(m.bolts.length, 0)
  }
})
test('cooldown, boomerang, lifesteal, teleport, armor and delayed attacks', () => {
  const m = versus('rust', 'c', 198)
  m.tick(K.skill)
  frames(m, 55)
  m.tick(K.skill)
  frames(m, 80)
  assert.equal(m.stats[0].hits, 2)
  assert.ok(m.drain().some((e) => e.type === 'locked'))
  const ruby = versus('ruby', 'c', 176)
  ruby.players[0].hp = 62
  ruby.tick(K.skill)
  frames(ruby, 55)
  assert.ok(ruby.players[0].hp > 62)
  const kt = versus('kotlin', 'c', 178)
  kt.tick(K.skill)
  frames(kt, 22)
  assert.ok(kt.players[0].x > kt.players[1].x)
  assert.equal(kt.players[0].dir, -1)
  const ram = versus('c', 'go', 68)
  ram.tick(K.skill, K.light)
  frames(ram, 25)
  assert.ok(ram.drain().some((e) => e.type === 'hit' && e.armor))
  assert.ok(ram.stats[0].damage > 0)
  const js = versus('js', 'c', 176)
  js.tick(K.skill)
  frames(js, 28)
  assert.equal(js.stats[0].damage, 0)
  frames(js, 20)
  assert.ok(js.stats[0].damage > 0)
  const dodge = versus('js', 'c', 176)
  dodge.tick(K.skill)
  frames(dodge, 14)
  frames(dodge, 64, 0, K.left)
  assert.equal(dodge.stats[0].hits, 0)
})
test('knockouts, simultaneous KOs, rounds, training and timeout', () => {
  const duel = versus()
  for (let n = 1; n <= 2; n++) {
    duel.skipIntro()
    const [a, b] = duel.players
    a.x = b.x - 60
    b.hp = 1
    duel.tick(K.light)
    until(duel, () => duel.phase === 'ko')
    assert.equal(duel.wins[0], n)
    assert.equal(duel.winner, 0)
    until(duel, () => duel.phase !== 'ko')
  }
  assert.equal(duel.phase, 'done')
  const double = versus()
  double.players.forEach((p) => (p.hp = 1))
  double.tick(K.light, K.light)
  frames(double, 10)
  assert.equal(double.winner, -1)
  assert.deepEqual(double.wins, [0, 0])
  const draw = versus()
  frames(draw, roundFrames)
  assert.equal(draw.winner, -1)
  assert.equal(draw.reason, 'timeout')
  const timeout = versus()
  timeout.players[0].hp--
  timeout.left = 1
  timeout.tick()
  assert.equal(timeout.winner, 1)
  const practice = new Match({ mode: 'training', skipIntro: true })
  practice.players[1].hp = 3
  practice.tick(K.super)
  frames(practice, roundFrames + 40)
  assert.equal(practice.phase, 'fight')
  assert.equal(practice.left, roundFrames)
  assert.equal(practice.players[1].hp, practice.players[1].max)
  assert.equal(practice.players[0].meter, 100)
})
test('all AI levels and all fighting styles can finish a match', () => {
  for (let level = 0; level <= 2; level++)
    for (const [i, f] of roster.entries()) {
      const m = new Match({ level, second: f.id, random: seeded(107 + i) })
      until(m, () => m.phase === 'done', 11000)
      assert.equal(m.winner, 1)
      assert.equal(m.wins[1], 2)
      assert.ok(m.stats[1].damage >= 240, f.id)
    }
})
test('all 576 matchups preserve HP, energy and motion constraints', () => {
  const random = seeded(9745)
  const commands = [
    0,
    K.light,
    K.heavy,
    K.right,
    K.left,
    K.jump | K.right,
    K.guard,
    K.skill,
    K.super,
    K.jump | K.left,
  ]
  for (const f of roster)
    for (const foe of roster) {
      const m = versus(f.id, foe.id, 100)
      m.players.forEach((p) => (p.meter = 100))
      let x = 0,
        y = 0
      for (let i = 0; i < 430; i++) {
        if (i % 9 === 0) {
          x = commands[Math.floor(random() * commands.length)]
          y = commands[Math.floor(random() * commands.length)]
        }
        m.tick(x, y)
        for (const p of m.players) {
          assert.ok(p.x >= 32 && p.x <= 448 && p.y >= 0)
          assert.ok(p.hp >= 0 && p.hp <= p.max)
          assert.ok(p.meter >= 0 && p.meter <= 100)
          assert.ok(p.grit >= 0 && p.grit <= 100)
        }
        for (const q of m.bolts) assert.ok(Number.isFinite(q.x + q.y + q.age + q.ttl))
      }
    }
})

test('one held super input survives attack recovery, without repeating in training', () => {
  const m = new Match({ mode: 'training', skipIntro: true })
  m.tick(K.heavy)
  frames(m, 166, K.super)
  assert.equal(m.stats[0].supers, 1)
})

test('MoonBit can follow a landed kick with a heavy from close to maximum range', () => {
  for (const dist of [50, 80, 99, 123, 155, 180, 215]) {
    for (const delay of [0, 3, 6, 8]) {
      const match = versus('moonbit', 'rust', dist)
      match.tick(K.skill)
      until(match, () => match.players[0].move?.hit)
      frames(match, match.freeze + delay)
      match.tick(K.heavy)
      frames(match, 45)
      assert.equal(match.stats[0].combo, 2, 'distance ' + dist + ' delay ' + delay)
    }
  }
  const blocked = versus('moonbit', 'rust', 111)
  frames(blocked, 8, 0, K.guard)
  blocked.tick(K.skill, K.guard)
  for (let i = 0; i < 20 && !blocked.stats[1].blocks; i++) blocked.tick(0, K.guard)
  assert.equal(blocked.stats[1].blocks, 1)
  frames(blocked, blocked.freeze)
  blocked.tick(K.heavy, K.guard)
  frames(blocked, 8)
  assert.equal(blocked.players[0].move.kind, 'skill')
  assert.equal(blocked.stats[0].combo, 0)
})
test('Zig can clear PHP’s ground wave and punish on the descent', () => {
  const m = versus('zig', 'php', 170)
  m.tick(0, K.skill)
  frames(m, 9)
  m.tick(K.skill)
  until(m, () => m.bolts.some((p) => Math.abs(p.x - m.players[0].x) < 8))
  assert.ok(m.players[0].y > 30)
  frames(m, 80)
  assert.equal(m.stats[1].hits, 0)
  assert.ok(m.stats[0].hits > 0)
})
