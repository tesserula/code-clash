///|
test "the same host binding supplies the import signature and the JS implementation" {
  let api : Bindings = { host: Map([]), }
  let listener =
    #|extern "js" fn Node::on(
    #|  self : Node,
    #|  name : String,
    #|  cb : (Event) -> Unit,
    #|) -> Unit =
    #|  #| (el, name, cb) => el.addEventListener(name, cb)
  let output = api.block("ui", listener[:])
  assert_true(output.contains("cb : (Event) -> Unit"))
  assert_true(output.contains("= \"browser\" \"ui_Node_on\""))
  assert_eq(
    api.host["ui_Node_on"].trim().to_owned(),
    "(el, name, cb) => el.addEventListener(name, cb)",
  )
  let code = "fn answer() -> Int { 42 }"
  assert_eq(api.block("ui", code[:]), code)
}

///|
test "host arrays are copied into GC arrays through typed accessors" {
  let api : Bindings = { host: Map([]), }
  let binding =
    #|extern "js" fn pads() -> FixedArray[Pad] = "()=>navigator.getGamepads()"
  let output = api.block("game", binding[:])
  assert_true(output.contains("FixedArray::makei"))
  assert_true(output.contains("fn pads() -> FixedArray[Pad]"))
  assert_eq(api.host["game_pads"], "()=>navigator.getGamepads()")
  assert_eq(api.host["game_pads_item"], "(xs,i)=>xs[i]")
}
