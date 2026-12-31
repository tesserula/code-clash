// Chromium's WebAudio domain observes buffer creation without replacing
// Web Audio prototypes or adding test-only code to the shipped game.

///|
#external
priv type Session

///|
extern "js" fn Page::session(self : Page) -> @js_async.Promise[Session] =
  #| page => page.context().newCDPSession(page)

///|
extern "js" fn Session::enable_audio(self : Session) -> @js_async.Promise[Unit] =
  #| session => session.send("WebAudio.enable")

///|
extern "js" fn Session::on_node(
  self : Session,
  callback : (String) -> Unit,
) -> Unit =
  #| (session, cb) => session.on("WebAudio.audioNodeCreated", e => cb(e.node.nodeType))

///|
extern "js" fn Session::on_state(
  self : Session,
  callback : (String) -> Unit,
) -> Unit =
  #| (session, cb) => session.on("WebAudio.contextChanged", e => cb(e.context.contextState))

///|
pub async fn Page::observe_audio(
  self : Page,
  on_node : (String) -> Unit,
  on_state : (String) -> Unit,
) -> Unit {
  let session = self.session().wait()
  session.on_node(on_node)
  session.on_state(on_state)
  session.enable_audio().wait()
}
