// Browser boundary. Canvas elements supplied by the renderer are plain DOM
// nodes, so menus have no dependency on the drawing or audio backend.

///|
#external
pub type Element

///|
#external
priv type DomEvent

///|
extern "js" fn element(tag : String) -> Element =
  #| tag => document.createElement(tag)

///|
extern "js" fn by_id(id : String) -> Element =
  #| id => document.getElementById(id)

///|
extern "js" fn query(selector : String) -> Element =
  #| selector => document.querySelector(selector)

///|
extern "js" fn all(selector : String) -> FixedArray[Element] =
  #| selector => Array.from(document.querySelectorAll(selector))

///|
extern "js" fn Element::find(self : Element, selector : String) -> Element =
  #| (el, selector) => el.querySelector(selector)

///|
extern "js" fn Element::matches(self : Element, selector : String) -> Bool =
  #| (el, selector) => el.matches(selector)

///|
extern "js" fn Element::closest(self : Element, selector : String) -> Bool =
  #| (el, selector) => !!el.closest(selector)

///|
extern "js" fn Element::html(self : Element, value : String) -> Unit =
  #| (el, value) => { el.innerHTML = value }

///|
extern "js" fn Element::text(self : Element, value : String) -> Unit =
  #| (el, value) => { el.textContent = value }

///|
extern "js" fn Element::attr(
  self : Element,
  key : String,
  value : String,
) -> Unit =
  #| (el, key, value) => el.setAttribute(key, value)

///|
extern "js" fn Element::remove_attr(self : Element, key : String) -> Unit =
  #| (el, key) => el.removeAttribute(key)

///|
extern "js" fn Element::attr_value(self : Element, key : String) -> String =
  #| (el, key) => el.getAttribute(key) ?? ""

///|
extern "js" fn Element::style(
  self : Element,
  key : String,
  value : String,
) -> Unit =
  #| (el, key, value) => el.style.setProperty(key, value)

///|
extern "js" fn Element::toggle(
  self : Element,
  name : String,
  on : Bool,
) -> Unit =
  #| (el, name, on) => el.classList.toggle(name, on)

///|
extern "js" fn Element::hide(self : Element, hidden : Bool) -> Unit =
  #| (el, hidden) => { el.hidden = hidden }

///|
extern "js" fn Element::inert(self : Element, value : Bool) -> Unit =
  #| (el, value) => { el.inert = value }

///|
extern "js" fn Element::append(self : Element, child : Element) -> Unit =
  #| (el, child) => el.append(child)

///|
extern "js" fn Element::prepend(self : Element, child : Element) -> Unit =
  #| (el, child) => el.prepend(child)

///|
extern "js" fn Element::replace(self : Element, other : Element) -> Unit =
  #| (el, other) => el.replaceWith(other)

///|
extern "js" fn Element::focus(self : Element) -> Unit =
  #| el => el.focus()

///|
extern "js" fn Element::click(self : Element) -> Unit =
  #| el => el.click()

///|
extern "js" fn Element::scroll(self : Element, amount : Int32) -> Unit =
  #| (el, amount) => el.scrollBy(0, amount)

///|
extern "js" fn Element::top(self : Element) -> Unit =
  #| el => { el.scrollTop = 0 }

///|
extern "js" fn Element::set_value(self : Element, value : Int32) -> Unit =
  #| (el, n) => { el.valueAsNumber = n }

///|
extern "js" fn Element::read_value(self : Element) -> Int32 =
  #| el => el.valueAsNumber

///|
extern "js" fn Element::capture(self : Element, event : DomEvent) -> Unit =
  #| (el, event) => el.setPointerCapture(event.pointerId)

///|
extern "js" fn Element::on(
  self : Element,
  name : String,
  listener : (DomEvent) -> Unit,
) -> Unit =
  #| (el, name, listener) => el.addEventListener(name, listener)

///|
extern "js" fn DomEvent::x(self : DomEvent) -> Double =
  #| event => event.clientX

///|
extern "js" fn DomEvent::direct(self : DomEvent) -> Bool =
  #| event => event.target === event.currentTarget

///|
extern "js" fn DomEvent::stop(self : DomEvent) -> Unit =
  #| event => event.stopPropagation()

///|
extern "js" fn DomEvent::prevent(self : DomEvent) -> Unit =
  #| event => event.preventDefault()

///|
extern "js" fn active() -> Element =
  #| () => document.activeElement

///|
extern "js" fn fullscreen() -> Bool =
  #| () => !!document.fullscreenElement

///|
extern "js" fn later(callback : () -> Unit, delay : Int32) -> Int32 =
  #| (callback, delay) => setTimeout(callback, delay)

///|
extern "js" fn cancel_timer(timer : Int32) -> Unit =
  #| id => clearTimeout(id)

///|
extern "js" fn random_float() -> Double =
  #| () => Math.random()

///|
fn Element::pressed(self : Element, on : Bool) -> Unit {
  self.attr("aria-pressed", on.to_string())
}

///|
fn Element::on_click(self : Element, f : () -> Unit) -> Unit {
  self.on("click", _ => f())
}

///|
/// DOM handles are host references. Wasm GC ref.eq cannot compare externrefs.
extern "js" fn Element::same(self : Element, other : Element) -> Bool =
  #| (a, b) => a === b
