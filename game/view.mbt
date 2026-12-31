///|
priv struct Alert {
  side : Int32
  key : String
  seconds : Int32
  mut life : Int32
}

///|
priv struct BattleView {
  world : Surface
  mut fx : Effects
  mut zoom : Double
  mut pan : Double
  mut rise : Double
  mut offset : Double
  alerts : Array[Alert]
  calls : Array[Int32]
  ultimate : Array[Bool]
}

///|
fn BattleView::new() -> BattleView {
  {
    world: surface(800, 332),
    fx: Effects::new(),
    zoom: 1,
    pan: 0,
    rise: 0,
    offset: 0,
    alerts: [],
    calls: [0, 0],
    ultimate: [false, false],
  }
}

///|
fn Game::hints(self : Game, m : @engine.Match) -> Unit {
  let keys = [
    [["A", "D"], ["W"], ["S"], ["J"], ["K"], ["L"], ["I"]],
    [["←", "→"], ["↑"], ["↓"], ["1"], ["2"], ["3"], ["4"]],
  ]
  let hints = by_id("battle-hints")
  let mut body = ""
  for i in 0..<(if m.mode == "versus" { 2 } else { 1 }) {
    body += "<div class=\"keyline\">"
    for j, k in ["move", "jump", "guard", "light", "heavy", "skill", "ex"] {
      let label = if k == "skill" {
        @ui.bio(m.players[i].id).special
      } else {
        @ui.t(k)
      }
      body += "<span>" + @ui.keys(keys[i][j]) + "<em>" + label + "</em></span>"
    }
    body += "</div>"
  }
  if m.practice {
    let label = @ui.t(["still", "guard", "spar"][m.dummy])
    body += "<button id=\"dummy\">" +
      @ui.t("dummy") +
      " · " +
      label +
      "  [T]</button>"
  }
  hints.html(body)
  if m.practice {
    by_id("dummy").on("click", _ => self.dummy())
  }
}

///|
fn BattleView::localize(self : BattleView, m : @engine.Match) -> Unit {
  for i in 0..<2 {
    if self.calls[i] > 0 {
      let bio = @ui.bio(m.players[i].id)
      by_id("banner")
      .child(i)
      .text(if self.ultimate[i] { bio.super_name } else { bio.special })
    }
  }
}

///|
fn BattleView::event(
  self : BattleView,
  e : @engine.Event,
  m : @engine.Match,
) -> Unit {
  self.fx.add(e, m)
  let side = e.side
  if e.name == "ready" {
    self.alerts.clear()
    self.fx = Effects::new()
    self.zoom = 1
    self.pan = 0
    self.rise = 0
    self.offset = 0
    by_id("banner").html("<div></div><div></div>")
    self.calls.fill(0)
  }
  if e.name is ("cast" | "super") {
    let b = by_id("banner").child(side)
    let ex = e.ex || e.name == "super"
    self.ultimate[side] = ex
    self.calls[side] = if e.name == "super" { 76 } else { 52 }
    self.localize(m)
    b.attr("data-kind", if ex { "superName" } else { "move" })
    b.css("--tint", if ex { fx_yellow } else { teams[side] })
    b.toggle("call", true)
  }
  if e.armor || e.name is ("low" | "locked" | "parry" | "break") {
    let key = if e.armor { "armor" } else { e.name }
    if !self.alerts.any(a => {
        a.side == side && a.key == key && a.seconds == e.seconds
      }) {
      self.alerts.push({ side, key, seconds: e.seconds, life: 40, })
    }
  }
}

///|
fn Game::advance(self : Game, m : @engine.Match) -> Unit {
  self.menu.round = m.round
  let view = self.view
  view.fx.update(m)
  for alert in view.alerts {
    alert.life -= 1
  }
  view.alerts.retain(a => a.life > 0)
  for i in 0..<2 {
    if view.calls[i] > 0 {
      view.calls[i] -= 1
      if view.calls[i] == 0 {
        by_id("banner").child(i).toggle("call", false)
      }
    }
  }
  for e in m.drain() {
    view.event(e, m)
    self.input.feedback(m, e)
    self.sound.event(e)
  }
  view.follow(self.v, m.players[0], m.players[1])
}

// Ease into close-ups slowly, but move back fast enough to follow a launch.

///|
fn BattleView::follow(
  self : BattleView,
  v : Layout,
  a : @engine.Player,
  b : @engine.Player,
) -> Unit {
  let g = v.ground
  let close = if g > 360 { 1.74 } else { 1.16 }
  let ideal = ((v.w - 8) / ((a.x - b.x).abs() + 150))
    .min(((g - 53) / (a.y.max(b.y) + 96)).max(0.89))
    .min(close.min(1.1 + (v.w - 480) / 700 + (g - 220) / 480))
  self.zoom += (ideal - self.zoom) *
    (if ideal > self.zoom { 0.041 } else { 0.15 })
  let slack = ((480.0 * self.zoom - v.w) / 2).max(0)
  let center = 240.0 - (a.x + b.x) * 0.5
  let target = (center * self.zoom).max(-slack).min(slack)
  self.offset += (target - self.offset) * 0.165
  self.pan += ((center * 0.84).max(-114).min(114) - self.pan) * 0.092
  self.rise += ((a.y + b.y) * 0.046 - self.rise) * 0.123
}

// Fighters, ground shadows and contact effects share a single pixel grid.
// One final transform applies camera movement to the entire combat layer.

///|
fn BattleView::combat(
  self : BattleView,
  m : @engine.Match,
  response : Response,
) -> Unit {
  let c = self.world.ctx()
  let fx = self.fx
  c.clear(800, 332)
  c.save()
  c.translate(160, 254)
  for p in m.players {
    @scenery.shadow(
      c.scene(),
      p.x,
      0,
      r=if @engine.roster[p.id].id == "rust" { 43 } else { 33 },
      dist=p.y,
    )
  }
  fx.behind(c, m)
  let a = m.players[0]
  let b = m.players[1]
  let last = m.phase == "ko" && m.end_frame < 7 && m.winner >= 0
  let front = if last {
    m.winner
  } else if a.attack is Some(_) || a.y != 0 {
    0
  } else {
    1
  }
  for i in [1 - front, front] {
    let p = m.players[i]
    fx.contact(c, p)
    let anim = @engine.animation(p, m)
    let stride : Double = match anim {
      "walk" => 3
      "idle" => 10
      _ => 6
    }
    let frame = (fx.pose_time / stride).floor().to_int() + p.side * 2
    let hit = p.side == response.target
    let dx = if hit && anim == "hurt" { response.offset } else { 0.0 }
    c.save()
    if p.inv > 0 && p.down > 0 && fx.tick % 5 < 2 {
      c.alpha(0.48)
    }
    fighter(
      c,
      p.id,
      anim,
      frame,
      p.x + dx,
      -p.y,
      dir=p.dir,
      flash=if hit { response.flash } else { 0 },
      alt=a.id == b.id && i == 1,
    )
    c.restore()
  }
  fx.front(c, m)
  for item in self.alerts {
    let p = m.players[item.side]
    let life = item.life.to_double()
    c.alpha((life / 12).min(1))
    heading(
      c,
      numbered(item.key, item.seconds),
      p.x,
      -p.y - 91 + life * 0.2,
      1,
      if item.key == "parry" {
        fx_aqua
      } else {
        fx_yellow
      },
      lean=0,
    )
  }
  c.restore()
}

///|
fn BattleView::draw(
  self : BattleView,
  c : Context,
  v : Layout,
  m : @engine.Match,
  time : Double,
) -> Unit {
  let reduced = still()
  let response = self.fx.camera(reduced)
  let a = m.players[0].x
  let b = m.players[1].x
  let lo = a.min(b)
  let hi = a.max(b)
  let w = v.w
  let g = v.ground
  let zoom = (self.zoom * (1 + response.zoom)).min((w - 6) / (hi - lo + 148))
  let (focus, fy) = match self.fx.pulse {
    Some(p) => (p.x, p.y)
    _ => (240.0, 0.0)
  }
  let desired = w / 2 -
    240 * zoom +
    self.offset +
    (240 - focus) * (zoom - self.zoom)
  let shift = desired.min(w - (hi + 74) * zoom).max((74 - lo) * zoom)
  let x0 = px(shift + response.dx)
  let offset = shift + 240 * zoom - w / 2
  let scene = c.scene()
  @scenery.draw(
    scene,
    time,
    g.to_int(),
    m.stage,
    false,
    pan=self.pan,
    offset~,
    raise_y=self.rise,
    zoom=self.zoom,
    push=response.zoom,
    sx=response.dx,
    sy=response.dy,
    still=reduced,
  )
  self.fx.focus(c, focus * zoom + x0, g - fy * zoom, w, v.h, response.burst)
  if !reduced && self.fx.light > 0.015 {
    box(c, 0, 0, w, v.h, "rgba(255,239,124,\{self.fx.light})")
  }
  self.combat(m, response)
  c.save()
  c.translate(x0, g + response.dy)
  c.scale(zoom, zoom)
  c.draw(self.world, -160, -254)
  c.restore()
  @scenery.foreground(
    scene,
    time,
    g.to_int(),
    m.stage,
    false,
    pan=self.pan,
    offset~,
    raise_y=self.rise,
    zoom=self.zoom,
    push=response.zoom,
    sx=response.dx,
    sy=response.dy,
    still=reduced,
  )
  hud(c, m, self.fx.tick, v)
  if m.charge >= 0 {
    super_cut(c, m.players[m.charge], v)
  }
  notices(c, m, v)
}
