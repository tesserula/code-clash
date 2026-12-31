///|
/// Number of visible cards per page. The CSS lays them out in two rows on phones.
const PAGE_SIZE = 8

///|
fn page_count() -> Int32 {
  (@engine.roster.length() + PAGE_SIZE - 1) / PAGE_SIZE
}

///|
/// Attach the permanent controls once. Dynamic portraits are refreshed when
/// the selection changes, without replacing the focused top-level controls.
pub fn Menu::mount(self : Menu) -> Unit {
  by_id("title").prepend((self.hooks.logo)(false))
  by_id("versus").append((self.hooks.logo)(true))
  for i, arrow in all("#picker .page") {
    let direction = if i == 0 { -1 } else { 1 }
    arrow.html(icon(if direction < 0 { "left" } else { "right" }))
    arrow.on_click(fn() { self.turn(direction) })
  }
  for i in 0..<page_count() {
    let dot = element("button")
    dot.on_click(fn() { self.turn(i - self.page) })
    by_id("pages").append(dot)
  }
  for side in 0..<2 {
    let block = element("div")
    block.attr(
      "class",
      if side == 0 {
        "challenger left"
      } else {
        "challenger right"
      },
    )
    let markup =
      $|<button class="change">\{icon("left")}</button>
      $|<button class="name"></button>
      $|<button class="change">\{icon("right")}</button>
      $|<button class="artHit" tabindex="-1"></button>
    block.html(markup)
    block.find(".change").on_click(fn() { self.cycle(side, -1) })
    block.find(".name + .change").on_click(fn() { self.cycle(side, 1) })
    block.find(".name").on_click(fn() { self.focus(side, true) })
    block.find(".artHit").on_click(fn() { self.focus(side, true) })
    by_id("names").append(block)
  }
  for i, hint in all(".selectHint") {
    hint.on_click(fn() { self.focus(i, false) })
  }
  by_id("start").on_click(fn() { self.emit("start") })
  by_id("mode").on_click(fn() { self.modes() })
  by_id("guide").on_click(fn() { self.guide() })
  by_id("help").on_click(fn() { self.help() })
  by_id("sound").on_click(fn() { self.mixer() })
  by_id("full").on_click(fn() { self.emit("fullscreen") })
  by_id("language").on_click(fn() { self.toggle_language() })
  by_id("github").html(icon("star") + "<span>GitHub</span>" + icon("external"))
  by_id("pause").html(icon("pause"))
  by_id("pause").on_click(fn() { self.pause() })
  by_id("curtain").on("click", fn(event) {
    if event.direct() && self.panel != "result" {
      self.back()
    }
  })
  by_id("game").on("pointerdown", _ => self.keyboard = false)
  self.localize()
}

///|
fn language_switch(short : Bool) -> String {
  if language() == "zh" {
    let label = if short { "EN" } else { "English" }
    return "<span lang=\"en\">" + label + "</span>"
  }
  "<span lang=\"zh-CN\">中文</span>"
}

///|
fn Menu::toggle_language(self : Menu) -> Unit {
  set_language(if language() == "zh" { "en" } else { "zh" })
  self.localize()
  self.emit("language")
  if self.panel == "pause" {
    self.pause_panel()
    if self.keyboard {
      query("#modal [data-cmd=language]").focus()
    }
  }
  self.play("select", rate=1.2)
}

///|
pub fn Menu::localize(self : Menu) -> Unit {
  query("html").attr("lang", if language() == "zh" { "zh-CN" } else { "en" })
  query("head title").text(t("title"))
  query("meta[name=description]").attr("content", t("description"))
  for node in all("[data-label]") {
    let label = t(node.attr_value("data-label"))
    node.attr("aria-label", label)
    let hint = node.attr_value("data-hint")
    let key = node.attr_value("data-keyhint")
    if hint != "" {
      node.attr("title", t(hint))
    }
    if key != "" {
      node.attr("title", label + " (" + key + ")")
    }
  }
  query("#title b").text(t("subtitle"))
  by_id("language").html(icon("globe") + language_switch(true))
  by_id("guide").html(icon("book") + "<span>" + t("guide") + "</span>")
  for i, node in all("#pages button") {
    node.attr("aria-label", count_label("page", i + 1))
  }
  by_id("live").text("")
  by_id("toast").text("")
  self.refresh()
}

///|
pub fn Menu::turn(self : Menu, delta : Int32) -> Unit {
  self.page = wrap(self.page + delta, page_count())
  self.play("select", rate=1.08)
  self.cards()
}

///|
fn Menu::focus(self : Menu, side : Int32, animate : Bool) -> Unit {
  self.side = side
  let id = self.picks[side]
  self.page = id / PAGE_SIZE
  if animate {
    self.anim[side] = self.time
  }
  self.play(if animate { "swing" } else { "select" }, rate=1.3)
  self.refresh()
  if animate {
    self.toast(@engine.roster[id].name + " · " + bio(id).special)
  }
}

///|
pub fn Menu::pick(self : Menu, side : Int32, id : Int32) -> Unit {
  let idx = wrap(id, @engine.roster.length())
  self.side = side
  self.picks[side] = idx
  self.page = idx / PAGE_SIZE
  self.anim[side] = self.time
  self.play("select", rate=if side == 0 { 1.04 } else { 0.91 })
  self.refresh()
  let message = fmt("selected", "{side}", self.tag(side))
  by_id("live").text(
    message.replace(old="{name}", new=@engine.roster[idx].name),
  )
}

///|
pub fn Menu::cycle(self : Menu, side : Int32, delta : Int32) -> Unit {
  self.pick(side, self.picks[side] + delta)
}

///|
pub fn Menu::random(self : Menu) -> Unit {
  let n = @engine.roster.length()
  let a = (random_float() * n.to_double()).to_int()
  let b = 1 + (random_float() * (n - 1).to_double()).to_int()
  self.picks[0] = a
  self.picks[1] = (a + b) % n
  self.page = a / PAGE_SIZE
  self.side = 0
  self.anim[0] = self.time
  self.anim[1] = self.time
  self.play("confirm", rate=1.22)
  self.refresh()
}

///|
pub fn Menu::refresh(self : Menu) -> Unit {
  let start = match self.mode {
    "arcade" => "arcadeStart"
    "training" => "trainStart"
    _ => "battleStart"
  }
  by_id("mode").html(
    icon("pad") + "<span>" + t(self.mode) + "</span>" + icon("down"),
  )
  by_id("start").html(icon("play") + "<span>" + t(start) + "</span>")
  by_id("help").html(icon("help"))
  self.sound_label()
  self.fullscreen_label()
  by_id("game").attr("data-side", self.side.to_string())
  for i, block in all("#names .challenger") {
    let who = @engine.roster[self.picks[i]]
    let profile = bio(self.picks[i])
    let tag = self.tag(i)
    let button = block.find(".name")
    let cap = element("span")
    cap.attr("class", "tag")
    cap.append((self.hooks.bitmap)(tag, "#001f17", ""))
    let shadow = if i == 0 { "#388052" } else { "#8e2a50" }
    button.html("")
    button.append(cap)
    button.append((self.hooks.bitmap)(who.name, "#fffde8", shadow))
    button.attr("aria-label", tag + " " + who.name)
    button.pressed(self.side == i)
    button.attr(
      "title",
      "\{who.name} · \{profile.title}\n\{profile.special} · \{profile.tip}",
    )
    block.find(".artHit").attr("aria-label", t("select") + " " + tag)
    block.find(".change").attr("aria-label", fmt("previous", "{side}", tag))
    block.find(".name + .change").attr("aria-label", fmt("next", "{side}", tag))
    let hint = query(".selectHint[data-side='\{i}']")
    hint.pressed(self.side == i)
    let arrows = keys(if i == 0 { ["A", "D"] } else { ["←", "→"] })
    let markup =
      $|\{arrows}<span class="words">\{t("select")} <strong>\{tag}</strong></span>
    hint.html(markup)
  }
  self.cards()
}

///|
fn Menu::cards(self : Menu) -> Unit {
  let group = by_id("portraits")
  group.html("")
  for i in 0..<PAGE_SIZE {
    let idx = self.page * PAGE_SIZE + i
    if idx >= @engine.roster.length() {
      break
    }
    let fighter = @engine.roster[idx]
    let info = bio(idx)
    let card = element("button")
    card.attr("class", "face")
    card.attr("aria-label", fighter.name)
    card.attr("title", "\{fighter.name} · \{info.special}\n\{info.tip}")
    let markup =
      #|<span class="bust"></span><span class="fLabel"></span>
    card.html(markup)
    let dir = if i < 4 { 1 } else { -1 }
    card.find(".bust").append((self.hooks.portrait)(idx, dir, false))
    let tint = if self.picks[0] == idx {
      "#caff39"
    } else if self.picks[1] == idx {
      "#ff508e"
    } else {
      "#c4e6d6"
    }
    card.find(".fLabel").append((self.hooks.bitmap)(fighter.short, tint, ""))
    for j in 0..<2 {
      if self.picks[j] == idx {
        card.attr(if j == 0 { "data-left" } else { "data-right" }, "")
        let flag = element("span")
        flag.attr("class", if j == 0 { "flag" } else { "flag cpu" })
        flag.append((self.hooks.bitmap)(self.tag(j), "#001712", ""))
        flag.on("click", fn(event) {
          event.stop()
          self.focus(j, true)
        })
        card.append(flag)
      }
    }
    card.on_click(fn() { self.pick(self.side, idx) })
    card.on("contextmenu", fn(event) {
      event.prevent()
      self.pick(1, idx)
    })
    group.append(card)
  }
  for i, dot in all("#pages button") {
    dot.toggle("active", self.page == i)
    dot.attr("aria-current", if self.page == i { "page" } else { "false" })
  }
}
