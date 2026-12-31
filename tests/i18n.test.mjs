import test from 'node:test'
import assert from 'node:assert/strict'
import { resolveLanguage, messages, setLanguage, t } from '../src/i18n.js'
import { roster, modes, levels } from '../src/roster.js'
import { tracks } from '../src/cues.js'
import { stageNames } from '../src/stages.js'

test('language links take precedence over saved choices, then browser preferences', () => {
  assert.equal(resolveLanguage('en', 'zh', ['zh-CN']), 'en')
  assert.equal(resolveLanguage('zh-Hant-TW', 'en', ['en-GB']), 'zh')
  assert.equal(resolveLanguage(null, 'zh', ['en-US']), 'zh')
  assert.equal(resolveLanguage('xx', false, ['ja-JP', 'zh-HK', 'en-US']), 'zh')
  assert.equal(resolveLanguage('de', {}, ['fr-FR']), 'en')
  assert.equal(resolveLanguage('EN-us', null, []), 'en')
  assert.equal(resolveLanguage(undefined, null, ['zh_CN']), 'zh')
})

test('both translations cover the same values, modes, stages and soundtrack', () => {
  const slots = (text) => (text.match(/\{\w+\}/g) || []).sort()
  for (const [id, [zh, en]] of Object.entries(messages)) {
    assert.ok(zh?.trim() && en?.trim(), id)
    assert.deepEqual(slots(en), slots(zh), id)
    assert.match(zh, /\p{Script=Han}/u, id)
    assert.doesNotMatch(en, /\p{Script=Han}/u, id)
  }
  for (const locale of ['zh', 'en']) {
    setLanguage(locale)
    for (const key of [
      ...modes,
      ...modes.map((x) => x + 'Info'),
      ...levels,
      ...stageNames,
      ...tracks.map((track) => track[1]),
    ])
      assert.ok(t(key).length, key)
    assert.ok(t('selected', { side: '2P', name: 'Dart' }).includes('Dart'))
  }
})

test('all 24 fighter bios and both moves switch in place without changing game data', () => {
  const fields = ['title', 'move', 'superName', 'tip']
  const stats = () =>
    roster.map(({ id, name, short, color, style, code, power, speed, life }) => [
      id,
      name,
      short,
      color,
      style,
      code,
      power,
      speed,
      life,
    ])
  const snapshot = stats()
  assert.equal(roster.length, 24)
  for (const lang of ['zh', 'en', 'zh']) {
    setLanguage(lang)
    assert.deepEqual(stats(), snapshot)
    for (const field of fields) {
      const names = roster.map((fighter) => fighter[field])
      assert.equal(new Set(names).size, 24, field)
      for (const name of names) {
        assert.ok(name.length)
        assert.equal(/\p{Script=Han}/u.test(name), lang === 'zh', name)
      }
    }
  }
})
