///|
test "deep links take precedence over local choices and browser preferences" {
  assert_true(resolve_language("en", "zh", ["zh-CN"]) == "en")
  assert_true(resolve_language("zh-Hant-TW", "en", ["en-GB"]) == "zh")
  assert_true(resolve_language("", "zh", ["en-US"]) == "zh")
  assert_true(resolve_language("xx", "", ["ja-JP", "zh-HK", "en-US"]) == "zh")
  assert_true(resolve_language("de", "", ["fr-FR"]) == "en")
  assert_true(resolve_language("EN-us", "", []) == "en")
  assert_true(resolve_language("", "", ["zh_CN"]) == "zh")
  assert_true(resolve_language("zhwrong", "en", []) == "en")
}

///|
fn has_han(value : String) -> Bool {
  for ch in value {
    if ch >= '一' && ch <= '龥' {
      return true
    }
  }
  false
}

///|
test "translations share placeholders and include every stage, mode and track" {
  for key, pair in messages {
    let (zh, en) = pair
    assert_true(zh != "" && en != "", msg=key)
    assert_true(has_han(zh) && !has_han(en), msg=key)
    for token in ["{n}", "{side}", "{name}", "{move}"] {
      assert_true(zh.contains(token) == en.contains(token), msg=key)
    }
  }
  for group in [modes, levels, tracks, stages, faders] {
    for id in group {
      assert_true(messages.contains(id), msg=id)
    }
  }
  for id in modes {
    assert_true(messages.contains(id + "Info"))
  }
  assert_true(tracks.length() == stages.length() + 1)
}

///|
test "fighter descriptions and special names follow the active locale" {
  let before = language()
  defer set_language(before)
  assert_true(profiles.length() == @engine.roster.length())
  for lang in ["zh", "en", "zh"] {
    set_language(lang)
    let names : Map[String, Bool] = Map([])
    for i, fighter in @engine.roster {
      let entry = bio(i)
      for field in [entry.title, entry.special, entry.super_name, entry.tip] {
        assert_true(
          field != "" && has_han(field) == (lang == "zh"),
          msg=fighter.id,
        )
        assert_true(!names.contains(field), msg=field)
        names[field] = true
      }
    }
    assert_true(!count_label("round", 2).contains("{n}"))
    assert_true(fmt("portrait", "{name}", "Zig").contains("Zig"))
  }
}

///|
test "selection pages wrap in both directions" {
  assert_true(wrap(-1, page_count()) == page_count() - 1)
  assert_true(wrap(page_count(), page_count()) == 0)
  assert_true(wrap(-6, @engine.roster.length()) == 18)
}
