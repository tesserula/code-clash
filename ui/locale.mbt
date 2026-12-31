///|
/// Language tags are matched on their primary subtags. A direct link takes
/// precedence over the saved language but does not change it.
pub fn resolve_language(
  requested : String,
  saved : String,
  languages : Array[String],
) -> String {
  let candidates = [requested, saved]
  candidates.append(languages)
  for candidate in candidates {
    let code = candidate.to_lower()
    if code == "zh" || code.has_prefix("zh-") || code.has_prefix("zh_") {
      return "zh"
    }
    if code == "en" || code.has_prefix("en-") || code.has_prefix("en_") {
      return "en"
    }
  }
  "en"
}

///|
let current_language : @ref.Ref[String] = @ref.Ref("zh")

///|
pub fn language() -> String {
  current_language.val
}

///|
pub fn set_language(code : String) -> Unit {
  current_language.val = resolve_language(code, "", [])
}

///|
pub fn t(key : String) -> String {
  let pair = messages[key]
  if language() == "zh" {
    pair.0
  } else {
    pair.1
  }
}

///|
fn fmt(key : String, field : String, value : String) -> String {
  t(key).replace_all(old=field, new=value)
}

///|
fn count_label(key : String, n : Int32) -> String {
  fmt(key, "{n}", n.to_string())
}

///|
pub fn bio(id : Int32) -> Bio {
  let pair = profiles[@engine.roster[id].id]
  if language() == "zh" {
    pair.0
  } else {
    pair.1
  }
}
