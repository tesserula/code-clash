// Compile the player for Wasm GC without maintaining a second copy of the
// browser API. In a private build tree, split each extern "js" declaration
// into a typed MoonBit import and the original host function. The game logic
// stays in MoonBit, including the main loop and all event handlers.

///|
let wasm_dir = "_build/wasm"

///|
let wasm_root = "_build/wasm/project"

///|
priv struct Bindings {
  host : Map[String, String]
}

///|
fn Bindings::add(self : Bindings, key : String, js : String) -> String {
  if self.host.contains(key) {
    abort("Duplicate Wasm binding \{key}")
  }
  self.host[key] = js
  "\"browser\" \"\{key}\""
}

///|
/// JS arrays cannot cross the Wasm GC boundary as MoonBit FixedArrays.
/// Keep them opaque, then copy the elements through typed accessors.
fn Bindings::collection(
  self : Bindings,
  key : String,
  sig : String,
  js : String,
) -> String {
  let name = sig.before("(").unwrap()
  let params = sig.after("(").unwrap().before(") -> FixedArray[").unwrap()
  let item = sig.after("FixedArray[").unwrap().before("]").unwrap()
  let args = params
    .split(",")
    .filter_map(p => p.before(":").map(s => s.trim().to_owned()))
    .collect()
  let list_name = "HostList" + item.to_owned()
  let raw = "read_" + key.to_lower()
  let get = self.add(key, js)
  let count = self.add(key + "_size", "xs=>xs.length")
  let at = self.add(key + "_item", "(xs,i)=>xs[i]")
  let wrapper =
    $|#external
    $|priv type \{list_name}
    $|fn \{raw}(\{params}) -> \{list_name} = \{get}
    $|fn \{list_name}::size(self:\{list_name}) -> Int = \{count}
    $|fn \{list_name}::item(self:\{list_name}, i:Int) -> \{item} = \{at}
    $|fn \{name}(\{params}) -> FixedArray[\{item}] {
    $|  let xs = \{raw}(\{args.join(",")})
    $|  FixedArray::makei(xs.size(), i => xs.item(i))
    $|}
  wrapper
}

///|
/// Each host function occupies one moonfmt block. Leave comments and other
/// declarations untouched. Reject unrecognised bindings at build time.
fn Bindings::block(self : Bindings, pkg : String, block : StringView) -> String {
  guard block.split_once("extern \"js\" fn ") is Some((prefix, definition)) else {
    return block.to_owned()
  }
  let (sig, code) = match definition.split_once(" =\n") {
    Some((sig, body)) => {
      let lines = body
        .trim()
        .split("\n")
        .map(fn(line) {
          guard line.trim().strip_prefix("#|") is Some(raw) else {
            abort("Unsupported host body: \{line}")
          }
          raw.to_owned()
        })
        .collect()
      (sig, lines.join("\n"))
    }
    None => {
      guard definition.split_once(" = \"") is Some((sig, body)) else {
        abort("Unsupported host declaration in \{pkg}: \{definition}")
      }
      let data = @json.parse("\"" + body.trim().to_owned()) catch {
        _ => abort("Invalid host string in \{sig}")
      }
      guard data is String(raw) else { abort("Binding must be a string") }
      (sig, raw)
    }
  }
  let name = sig.before("(").unwrap().replace_all(old="::", new="_")
  let key = "\{pkg}_\{name}"
  let decl = if sig.contains("-> FixedArray[") {
    self.collection(key, sig.to_owned(), code)
  } else {
    "fn \{sig} = \{self.add(key,code)}"
  }
  "\{prefix}\{decl}\n\n"
}

///|
fn Bindings::prepare(self : Bindings, pkg : String) -> Unit {
  let target = wasm_root + "/" + pkg
  mkdir(target)
  let manifest = read_text(pkg + "/moon.pkg", "utf8")
  let config =
    #|options(link: {"wasm-gc": {
    #|  "use-js-builtin-string": true,
    #|  "imported-string-constants": "_",
    #|}})
  write(
    target + "/moon.pkg",
    if pkg == "game/client" {
      manifest + "\n" + config + "\n"
    } else {
      manifest
    },
  )
  let files = list(pkg)
  files.sort()
  for file in files {
    if !file.has_suffix(".mbt") ||
      file.has_suffix("_test.mbt") ||
      file.has_suffix("_wbtest.mbt") {
      continue
    }
    // No export or manual replay control surface in the player.
    if pkg == "game" &&
      file is ("studio.mbt" | "artwork.mbt" | "gallery.mbt" | "replay.mbt") {
      continue
    }
    let path = pkg + "/" + file
    let src = read_text(path, "utf8")
    if src.contains("extern \"js\"") {
      let blocks = src.split("///|").map(b => self.block(pkg, b)).collect()
      write(target + "/" + file, blocks.join("///|"))
    } else {
      copy(path, target + "/" + file)
    }
  }
}

///|
fn compile_wasm() -> Unit {
  if !exists(wasm_dir) {
    mkdir(wasm_dir)
  }
  remove(wasm_root, recursive())
  mkdir(wasm_root)
  copy("moon.mod", wasm_root + "/moon.mod")
  let api : Bindings = { host: Map([]), }
  for pkg in ["engine", "scenery", "ui", "audio", "game", "game/client"] {
    api.prepare(pkg)
  }
  exec("moon", [
    "-C", wasm_root, "build", "game/client", "--release", "--target", "wasm-gc",
    "--no-render",
  ])
  let file = wasm_dir + "/game.wasm"
  copy(
    wasm_root + "/_build/wasm-gc/release/build/game/client/client.wasm",
    file,
  )
  report(file)
  api.player(file)
}

///|
/// Validate the binary before publishing the offline page. Only include
/// functions used by the linked player, excluding the studio audio exporters.
extern "js" fn wasm_imports(bytes : Bytes) -> FixedArray[String] =
  #| bytes => WebAssembly.Module.imports(new WebAssembly.Module(bytes, {
  #|   builtins: ["js-string"], importedStringConstants: "_"
  #| })).filter(entry => entry.module === "browser").map(entry => entry.name)

///|
fn Bindings::player(self : Bindings, file : String) -> Unit {
  let bytes = read_bytes(file)
  let names = wasm_imports(bytes)
  let imports = names
    .iter()
    .map(k => k + ":" + self.host[k])
    .collect()
    .join(",\n")
  let code =
    $|(() => {
    $|  const browser = {\{imports}};
    #|  const data = document.getElementById("game-wasm").textContent;
    #|  const bytes = Uint8Array.fromBase64 ? Uint8Array.fromBase64(data) :
    #|    Uint8Array.from(atob(data), c => c.charCodeAt(0));
    #|  const ffi = {make_closure: (fn, env) => fn.bind(null, env)};
    #|  WebAssembly.instantiate(bytes, {browser, "moonbit:ffi": ffi}, {
    #|    builtins: ["js-string"], importedStringConstants: "_"
    #|  }).then(({instance}) => instance.exports._start()).catch(error => {
    #|    document.getElementById("game").textContent =
    #|      "Wasm GC startup failed · Wasm GC 启动失败 " + error.message;
    #|    throw error;
    #|  });
    #| })();
  write(wasm_dir + "/host.js", code)
  let encoded = @base64.encode(bytes[:])
  let tag = "<script type=\"application/wasm\" id=\"game-wasm\">" +
    encoded +
    "</script>"
  build(wasm_dir + "/index.html", pages=false, studio=false, wasm_tag=tag)
}
