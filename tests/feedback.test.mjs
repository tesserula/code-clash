import { test } from 'node:test'
import assert from 'node:assert/strict'
import { Match, animation, keys } from '../src/combat.js'
import { battleMix, cues } from '../src/cues.js'
import { impulse, response, weight, vibrate } from '../src/impulse.js'

function swing(key, life = 120, x = 103) {
  const m = new Match({ mode: 'versus', skipIntro: true })
  const [a, b] = m.players
  a.x = x
  b.x = x + 74
  b.hp = life
  for (let i = 0; i < 27 && !m.freeze; i++) m.tick(i ? 0 : key)
  return [m, m.drain().find((e) => e.type === 'hit')]
}
test('hits differ in weight and recover in clear stages without changing positions during hit stop', () => {
  const [light, jab] = swing(keys.light)
  const [heavy, smash] = swing(keys.heavy)
  const [end, final] = swing(keys.heavy, 4)
  assert.ok(jab.light && smash.kind === 'heavy' && final.final)
  assert.ok(light.freeze < heavy.freeze && heavy.freeze < end.freeze)
  assert.ok(weight(jab) < weight(smash) && weight(smash) < weight(final))
  const [a, b] = heavy.players
  const old = [a.x, a.y, b.x, b.y]
  while (heavy.freeze) heavy.tick()
  assert.deepEqual([a.x, a.y, b.x, b.y], old)
  const sequence = new Set()
  for (let i = 0; i < 38; i++) {
    sequence.add(animation(a, heavy))
    heavy.tick()
  }
  for (const pose of ['smash', 'follow', 'recover', 'idle']) assert.ok(sequence.has(pose))
  assert.ok(heavy.drain().some((e) => e.type === 'land' && e.slam))
})
test('KO holds the finishing pose, launches once, hits a corner and lands before scoring', () => {
  const [m] = swing(keys.heavy, 5, 367)
  const [a, b] = m.players
  assert.equal(m.phase, 'ko')
  while (m.freeze) {
    assert.equal(animation(a, m), 'smash')
    assert.equal(animation(b, m), 'hurt')
    m.tick()
  }
  for (let i = 0; i < 70; i++) m.tick()
  const events = m.drain()
  assert.equal(events.filter((e) => e.type === 'wall').length, 1)
  assert.equal(events.filter((e) => e.type === 'land' && e.slam).length, 1)
  assert.equal(animation(b, m), 'ko')
  assert.equal(animation(a, m), 'win')
  assert.deepEqual(m.wins, [1, 0])
})
test('opposite hits reverse the camera impulse and reduced motion removes the kick', () => {
  const [, hit] = swing(keys.heavy)
  const p = impulse(hit, 65),
    q = impulse({ ...hit, dir: -hit.dir }, 65)
  assert.ok(response(p, 66, false).dx > 0)
  assert.equal(response(p, 66, false).dx, -response(q, 66, false).dx)
  assert.equal(response(q, 66, true).zoom, 0)
  assert.equal(response(p, 66, true).dx, 0)
  assert.equal(response(p, 94, false).dy, 0)
  const seen = []
  const pad = { vibrationActuator: { playEffect: (mode, data) => seen.push([mode, data]) } }
  vibrate(pad, weight(hit), true)
  vibrate(pad, weight(hit))
  assert.equal(seen[0][0], 'dual-rumble')
  assert.ok(seen[0][1].strongMagnitude > seen[1][1].strongMagnitude)
  assert.doesNotThrow(() => vibrate(null, 1))
})
test('stereo hits mix a transient with a low thump, reserved KO sound and a short music duck', () => {
  const layers = [],
    dips = []
  const sound = { play: (...args) => layers.push(args), duck: (...args) => dips.push(args) }
  const [, e] = swing(keys.heavy, 4)
  battleMix(e, sound)
  assert.ok(layers.some(([name]) => name === 'blast'))
  assert.ok(layers.some(([name]) => name === 'slam'))
  assert.ok(layers.every(([name, rate, level, pan]) => cues[name] && rate > 0 && level > 0 && pan < 0))
  assert.ok(dips[0][0] < 0.5 && dips[0][1] < 1)
  for (const [key, [start, length, gain, pitch]] of Object.entries(cues))
    assert.ok(start + length <= 14.4 && gain > 0 && pitch > 0, key)
})
