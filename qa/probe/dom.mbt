// Browser-side geometry measurements. The probe can only see the public DOM.

///|
#external
priv type Node

///|
#external
priv type Bounds

///|
extern "js" fn query(selector : String) -> Node =
  #| s => document.querySelector(s)

///|
extern "js" fn all(selector : String) -> FixedArray[Node] =
  #| s => Array.from(document.querySelectorAll(s))

///|
extern "js" fn width() -> Double = "() => innerWidth"

///|
extern "js" fn height() -> Double = "() => innerHeight"

///|
extern "js" fn Node::box(self : Node) -> Bounds =
  #| node => node.getBoundingClientRect()

///|
extern "js" fn Node::attr(self : Node, key : String) -> String =
  #| (node,key) => node.getAttribute(key) ?? ""

///|
extern "js" fn Node::text(self : Node) -> String =
  #| node => node.textContent

///|
extern "js" fn Node::click(self : Node) -> Unit =
  #| node => node.click()

///|
extern "js" fn Node::contains_point(
  self : Node,
  x : Double,
  y : Double,
) -> Bool =
  #| (node,x,y) => node.contains(document.elementFromPoint(x,y))

///|
extern "js" fn Node::css_number(self : Node, key : String) -> Double =
  #| (node,key) => parseFloat(node.style.getPropertyValue(key))

///|
extern "js" fn Node::scroll_width(self : Node) -> Int32 = "node => node.scrollWidth"

///|
extern "js" fn Node::scroll_height(self : Node) -> Int32 = "node => node.scrollHeight"

///|
extern "js" fn Node::client_width(self : Node) -> Int32 = "node => node.clientWidth"

///|
extern "js" fn Node::client_height(self : Node) -> Int32 = "node => node.clientHeight"

///|
extern "js" fn Bounds::x(self : Bounds) -> Double = "r => r.left"

///|
extern "js" fn Bounds::y(self : Bounds) -> Double = "r => r.top"

///|
extern "js" fn Bounds::w(self : Bounds) -> Double = "r => r.width"

///|
extern "js" fn Bounds::h(self : Bounds) -> Double = "r => r.height"

///|
extern "js" fn Bounds::right(self : Bounds) -> Double = "r => r.right"

///|
extern "js" fn Bounds::bottom(self : Bounds) -> Double = "r => r.bottom"
