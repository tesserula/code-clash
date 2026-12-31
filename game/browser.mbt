// The browser boundary. Hold DOM handles only at the leaf of the renderer.

///|
#external
priv type Node

///|
#external
priv type BrowserEvent

///|
extern "js" fn by_id(id : String) -> Node = "s=>document.getElementById(s)"

///|
extern "js" fn canvas(id : String) -> Surface = "s=>document.getElementById(s)"

///|
extern "js" fn Node::hide(self : Node, b : Bool) -> Unit = "(el,b)=>el.hidden=b"

///|
extern "js" fn Node::html(self : Node, s : String) -> Unit = "(el,s)=>el.innerHTML=s"

///|
extern "js" fn Node::text(self : Node, s : String) -> Unit = "(el,s)=>el.textContent=s"

///|
extern "js" fn Node::content(self : Node) -> String = "el=>el.textContent"

///|
extern "js" fn Node::attr(self : Node, k : String, v : String) -> Unit = "(el,k,v)=>el.setAttribute(k,v)"

///|
extern "js" fn Node::remove_attr(self : Node, k : String) -> Unit = "(el,k)=>el.removeAttribute(k)"

///|
extern "js" fn Node::toggle(self : Node, k : String, b : Bool) -> Unit = "(el,k,b)=>el.classList.toggle(k,b)"

///|
extern "js" fn Node::css(self : Node, k : String, v : String) -> Unit = "(el,k,v)=>el.style.setProperty(k,v)"

///|
extern "js" fn Node::child(self : Node, n : Int32) -> Node = "(el,n)=>el.children[n]"

///|
extern "js" fn Node::on(
  self : Node,
  k : String,
  cb : (BrowserEvent) -> Unit,
) -> Unit = "(el,k,f)=>el.addEventListener(k,f)"

///|
extern "js" fn on_window(
  k : String,
  cb : (BrowserEvent) -> Unit,
  capture~ : Bool = false,
) -> Unit = "(k,f,c)=>window.addEventListener(k,f,c)"

///|
extern "js" fn on_document(k : String, cb : () -> Unit) -> Unit = "(k,f)=>document.addEventListener(k,f)"

///|
extern "js" fn on_font(cb : () -> Unit) -> Unit = "f=>document.fonts?.addEventListener('loadingdone',f)"

///|
extern "js" fn BrowserEvent::cancel(self : BrowserEvent) -> Unit = "e=>e.preventDefault()"

///|
extern "js" fn BrowserEvent::code(self : BrowserEvent) -> String = "e=>e.code"

///|
extern "js" fn BrowserEvent::modified(self : BrowserEvent) -> Bool = "e=>e.ctrlKey||e.altKey||e.metaKey"

///|
extern "js" fn BrowserEvent::repeat_key(self : BrowserEvent) -> Bool = "e=>e.repeat"

///|
extern "js" fn BrowserEvent::slider(self : BrowserEvent) -> Bool = "e=>e.target.type==='range'"

///|
extern "js" fn BrowserEvent::pointer(self : BrowserEvent) -> Int32 = "e=>e.pointerId"

///|
extern "js" fn BrowserEvent::touched(self : BrowserEvent) -> Bool = "e=>e.pointerType==='touch'"

///|
extern "js" fn BrowserEvent::button(self : BrowserEvent) -> String = "e=>e.target.closest('button[data-act]')?.id||''"

///|
extern "js" fn BrowserEvent::under(self : BrowserEvent) -> String = "e=>document.elementFromPoint(e.clientX,e.clientY)?.closest('button[data-act]')?.id||''"

///|
extern "js" fn Node::capture(self : Node, id : Int32) -> Unit = "(el,i)=>el.setPointerCapture(i)"

///|
extern "js" fn Node::width(self : Node) -> Double = "el=>el.getBoundingClientRect().width"

///|
extern "js" fn Node::height(self : Node) -> Double = "el=>el.getBoundingClientRect().height"

///|
extern "js" fn touch_device() -> Bool = "()=>matchMedia('(pointer:coarse)').matches||(navigator.maxTouchPoints>0&&innerWidth<1100)"

///|
extern "js" fn still() -> Bool = "()=>matchMedia('(prefers-reduced-motion: reduce)').matches"

///|
extern "js" fn now() -> Double = "()=>performance.now()"

///|
extern "js" fn next_frame(cb : (Double) -> Unit) -> Unit = "f=>requestAnimationFrame(f)"

///|
extern "js" fn random_number() -> Double = "()=>Math.random()"

///|
extern "js" fn inactive() -> Bool = "()=>document.hidden"

///|
extern "js" fn fullscreen(failed : () -> Unit) -> Unit = "f=>{try{(document.fullscreenElement?document.exitFullscreen():document.documentElement.requestFullscreen()).catch(f)}catch{f()}}"

///|
extern "js" fn requested_language() -> String = "()=>new URL(location.href).searchParams.get('lang')||''"

///|
extern "js" fn has_language() -> Bool = "()=>new URL(location.href).searchParams.has('lang')"

///|
extern "js" fn browser_languages() -> FixedArray[String] = "()=>Array.from(navigator.languages||[navigator.language])"

///|
extern "js" fn update_language(lang : String) -> Unit = "s=>{try{let u=new URL(location.href);u.searchParams.set('lang',s);history.replaceState(history.state,'',u)}catch{}}"

///|
extern "js" fn read_setting(key : String) -> String = "k=>{try{return localStorage.getItem(k)||''}catch{return ''}}"

///|
extern "js" fn save_setting(key : String, value : String) -> Unit = "(k,v)=>{try{localStorage.setItem(k,v)}catch{}}"

///|
fn load_option(key : String) -> Json {
  @json.parse(read_setting("clash:" + key)) catch {
    _ => Json::null()
  }
}

///|
fn option_int(
  value : Json,
  low : Int32,
  high : Int32,
  default_value : Int32,
) -> Int32 {
  match value {
    Number(n, ..) if n >= low.to_double() &&
      n <= high.to_double() &&
      n.floor() == n => n.to_int()
    _ => default_value
  }
}

///|
fn restore(menu : @ui.Menu) -> Unit {
  let lang = match load_option("language") {
    String(s) => s
    _ => ""
  }
  @ui.set_language(
    @ui.resolve_language(
      requested_language(),
      lang,
      browser_languages().iter().collect(),
    ),
  )
  menu.difficulty = option_int(load_option("difficulty"), 0, 2, 1)
  if load_option("audio") is False {
    menu.enabled = false
  }
  if load_option("mix") is Object(mix) {
    menu.music = option_int(
      mix.get("music").unwrap_or(Json::null()),
      0,
      100,
      menu.music,
    )
    menu.effects = option_int(
      mix.get("effects").unwrap_or(Json::null()),
      0,
      100,
      menu.effects,
    )
    menu.track = option_int(
      mix.get("track").unwrap_or(Json::null()),
      -1,
      5,
      menu.track,
    )
  }
}

///|
fn numbered(key : String, n : Int32) -> String {
  @ui.t(key).replace_all(old="{n}", new=n.to_string())
}
