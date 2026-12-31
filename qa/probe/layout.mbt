///|
fn select_panel() -> String {
  for button in all("#select button, #select a[href]") {
    let box = button.box()
    let label = button.attr("aria-label")
    if box.w() <= 0 ||
      box.h() <= 0 ||
      box.x() < -0.5 ||
      box.y() < -0.5 ||
      box.right() > width() + 0.5 ||
      box.bottom() > height() + 0.5 {
      return label + " lies outside the viewport"
    }
    if !button.contains_point(box.x() + box.w() / 2, box.y() + box.h() / 2) {
      return label + " is covered"
    }
  }
  let title = query("#title canvas").box()
  let guide = query("#guide").box()
  if title.y() + 5 < guide.bottom() &&
    title.x() + title.w() * 0.06 < guide.right() {
    return "Title overlaps Guide"
  }
  if query("#picker").box().y() < query("#game").css_number("--ground") {
    return "Fighter picker overlaps the arena"
  }
  let github = query("#github").box()
  for row in ["#picker", "#pages", ".actions"] {
    if github.overlaps(query(row).box()) {
      return "GitHub link overlaps " + row
    }
  }
  ""
}

///|
fn Bounds::overlaps(self : Bounds, b : Bounds) -> Bool {
  self.right() > b.x() + 1 &&
  self.x() < b.right() - 1 &&
  self.bottom() > b.y() + 1 &&
  self.y() < b.bottom() - 1
}

// Check long and short localized skill names, including the enlarged view.
// Clicking a card here is synchronous, so every measurement belongs to the
// requested fighter and no stale title can silently pass.

///|
fn profiles(detail : Bool) -> String {
  let modal = query("#modal")
  for card in all("#guideGrid button") {
    let name = card.attr("aria-label")
    card.click()
    let boundary = modal.box()
    let image = query("#profile canvas").box()
    if name != query("#profile h2").text() {
      return "Wrong profile for " + name
    }
    if modal.scroll_width() > modal.client_width() ||
      query(".assign").box().bottom() > boundary.bottom() + 0.5 {
      return name + " overflows Guide"
    }
    if image.w() < 20 || image.h() < 20 {
      return name + " has no portrait"
    }
    if detail {
      if image.w() < 100 ||
        image.h() < 60 ||
        image.right() > boundary.right() + 0.5 ||
        image.overlaps(query(".bio").box()) ||
        image.overlaps(query(".moves").box()) {
        return name + " overlaps its detail panel"
      }
      for action in ["skill", "ex"] {
        query("[data-preview=" + action + "]").click()
        if query("#profile").attr("data-move") != action {
          return name + " failed to start preview " + action
        }
      }
    }
  }
  ""
}

///|
fn guide() -> String {
  if all("#guideGrid button").length() != 24 {
    return "Incomplete fighter list"
  }
  let small = profiles(false)
  if small != "" {
    return small
  }
  query("#zoomGuide").click()
  let full = profiles(true)
  query("#zoomGuide").click()
  full
}

///|
fn mixer() -> String {
  let modal = query("#modal")
  if modal.scroll_width() > modal.client_width() + 1 ||
    modal.scroll_height() > modal.client_height() + 1 {
    return "Mixer overflows its panel"
  }
  ""
}

///|
extern "js" fn install_check(check : (String) -> String) -> Unit =
  #| check => globalThis.measureLayout=check

///|
fn main {
  install_check(section => {
    match section {
      "select" => select_panel()
      "guide" => guide()
      "mixer" => mixer()
      _ => "Unknown section " + section
    }
  })
  virtual_pad()
}
