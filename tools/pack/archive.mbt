///|
/// Only package source, docs and the selected media. Local development builds,
/// captures, dependencies and caches never go into the archive.
fn include_package(entries : Array[String], dir : String) -> Unit {
  let is_package = exists("\{dir}/moon.pkg")
  let files = list(dir)
  files.sort()
  for name in files {
    if name.has_prefix(".") || name == "_build" || name == "node_modules" {
      continue
    }
    let path = "\{dir}/\{name}"
    let info = lstat(path)
    if info.is_directory() {
      include_package(entries, path)
    } else if is_package &&
      info.is_file() &&
      (
        name == "moon.pkg" ||
        name.has_suffix(".mbt") ||
        name.has_suffix(".mbti")
      ) {
      entries.push(path)
    }
  }
}

///|
fn release_files() -> Array[String] {
  let files = [
    "index.html", "README.md", "README.zh-CN.md", "moon.mod", ".github/workflows/pages.yml",
    "package.json", "package-lock.json", ".gitignore", ".gitattributes", "src/screen.html",
    "src/style.css", "assets/Fusion-Pixel-LICENSE.txt", "preview/Code-Clash.mp4",
    "preview/portrait.png", "preview/highlights.webp", "preview/en/highlights.webp",
  ]
  if exists(".prettierrc.json") {
    files.push(".prettierrc.json")
  }
  for dir in ["audio", "engine", "game", "scenery", "ui", "qa", "tools"] {
    include_package(files, dir)
  }
  for key in sounds {
    files.push("assets/\{key}.mp3")
  }
  for
    name in [
      "banner", "play", "language", "star", "title", "duel", "fighters", "roster",
      "arenas", "skill",
    ] {
    files.push("preview/\{name}.png")
    files.push("preview/en/\{name}.png")
  }
  files
}

///|
fn bundle() -> Unit {
  let entries = release_files()
  for path in entries {
    if !exists(path) {
      abort("Missing release file: " + path)
    }
  }
  let destination = "代码擂台-离线游戏与源码.zip"
  let temp = mkdtemp("_build/bundle-")
  defer remove(temp, recursive())
  let file = "\{temp}/release.zip"
  let args = ["-q", "-X", "-9", file]
  args.append(entries)
  @env.set_env_var("COPYFILE_DISABLE", "1")
  exec("zip", FixedArray::from_array(args))
  exec("unzip", ["-tq", file])
  rename(file, destination)
  println("\{entries.length()} files")
  report(destination)
}
