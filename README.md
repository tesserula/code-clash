# Code Clash · 代码擂台

**[Play now](https://tesserula.github.io/code-clash/?lang=en)** · [中文在线玩](https://tesserula.github.io/code-clash/?lang=zh) · [中文说明](README.zh-CN.md) · [Download the offline game and source](https://github.com/tesserula/code-clash/archive/refs/heads/main.zip)

Can Rust's returning gear catch MoonBit mid-kick? Pick one of 24 programming languages and take on the CPU or a friend across five pixel-art arenas. Each fighter has a signature move and an EX super.

[![MoonBit lands a flying kick on Rust](preview/en/duel.png)](https://tesserula.github.io/code-clash/?lang=en)

[46-second gameplay video (Chinese UI)](preview/Code-Clash.mp4) · [Fighter select](preview/en/title.png) · [Fighter guide](preview/en/fighters.png) · [Move preview](preview/en/skill.png) · [Full roster](preview/en/roster.png) · [Stages and music](preview/en/arenas.png)

The [default link](https://tesserula.github.io/code-clash/) follows your browser's language preferences and falls back to English. Use the **中文 / EN** button on the select screen, the language button in the pause menu, or press **G** on either screen. Your fighters, match progress and audio settings stay intact. The game remembers your choice when local storage is available. Share a link ending in `?lang=en` or `?lang=zh` to open a specific language.

To play offline, unzip the download and open **`index.html`**. You can copy that single file to another computer. It includes both languages, all music and sound effects, fonts and game logic.

## Your first fight

Press **Enter** to start as Rust against MoonBit. Press **L** to throw the gear, then hold **D** to chase it. Once you're in range, hold **J** to chain three light hits, or switch to **K** after the first or second hit. Tap **S** right before MoonBit's kick lands to parry and strike back.

Try MoonBit's **L** kick into **K** on hit, or use Zig's rising sting to clear PHP's ground shock wave. JavaScript calls down lightning on a delay, Kotlin slips behind opponents, and Ruby steals health. Both sides can pick the same language. The fighter on the right gets an alternate palette.

## Game modes

Press **V** or use the controller button at the top left. Choose a mode, CPU level and stage, then press **Confirm**.

| Mode | How to play |
| --- | --- |
| VS CPU | Pick an opponent and choose Easy, Normal or Hard. Win two 60-second rounds. |
| Local VS | Share a keyboard, two gamepads or a touchscreen. First to two rounds wins. Both players use the same device. |
| Arcade | Choose your first rival, then face four more distinct opponents. Win one round per stage. Retry the current stage if you lose. |
| Training | Unlimited time and EX, regenerating health and shorter cooldowns. Press **T** or tap **Dummy** to cycle through Idle, Guard and Spar. |

Arcade visits the five stages in order. Other modes let you choose the arena. If time runs out, the fighter with the higher percentage of health wins. A draw triggers an extra round without changing the score.

## Controls

| Action | 1P | 2P | Standard gamepad |
| --- | --- | --- | --- |
| Move | A / D | ← / → | Left stick or D-pad |
| Jump | W | ↑ | Up |
| Guard | S | ↓ | Down or LB |
| Light | J | 1 | A |
| Heavy | K | 2 | B |
| Special | L | 3 | X |
| EX super | I or Space | 4 | Y |
| Start / Pause | Enter / Esc or P | Same | Start |

2P can also use numpad 1–4 and numpad 0 for EX. Touch devices get multi-touch buttons. Rotate to landscape for two players. Connect gamepads and press a button to activate them. Controller support depends on your browser and device.

- **Fighter select** — Press A / D for 1P and ← / → for the opponent. Q / E change pages, 1–8 select a portrait, and R picks a random pair. Tap a fighter or their name to choose a side, then a portrait to change fighters. Right-click a portrait to set the opponent directly.
- **Fighter guide** — Press B to open or close. Choose a fighter with the arrow keys. Press Z for a close-up, L to try a Special and I for a Super. Press 1 or 2 to assign the fighter or Enter to pick for the current side. On a controller, use RB for a close-up and X / Y for previews.
- **Controller menus** — Move left or right to change your fighter. Hold LB to change the opponent. RB turns the page, X shuffles, Y opens modes, Select opens the guide, A confirms and B goes back.
- **Shortcuts** — H shows controls and both fighters' moves. Esc goes back or pauses, N opens music settings, M mutes, and F toggles fullscreen. G switches languages at fighter select or while paused. Switching windows pauses the match.
- **Attack** — Double-tap a direction to dash. You can attack once per jump. The short blue bar shows when your Special is ready. Fill the yellow EX meter to use a Super.
- **Defense** — Hold Guard to block. Repeated hits drain your guard and can break it. Guard in the six simulation frames before impact to parry, build energy and briefly power up your next hit.

## Fighters

[![All 24 programming language fighters](preview/en/roster.png)](https://tesserula.github.io/code-clash/?lang=en)

| Language | Fighter | Special | EX super | How the special works |
| --- | --- | --- | --- | --- |
| Rust | Ironclaw | Ownership Wheel | Borrow Breaker | Throw a gear that can hit again on its way back. |
| Python | Coil Mage | Slice Fangs | Infinite Loop | Fire two venomous fangs at different speeds. |
| JavaScript | Volt Cat | Async Bolt | Event Storm | Mark the ground under your rival for a delayed strike. |
| Go | Speedy Gopher | Goroutine Rush | Parallel Frenzy | Send two goroutine doubles charging forward. |
| C++ | Armored Knight | Template Slash | Overclock Blade | Launch a nearby rival with a sweeping slash. |
| Java | Heatwave Boxer | Steam Burst | JVM Overload | Catch airborne rivals in a multi-hit jet of steam. |
| TypeScript | Dusk Owl | Type Tracker | Type Lock | Fire an arrow that curves to follow your rival’s height. |
| MoonBit | Moonshadow Hare | Lunar Kick | Crescent Blitz | Dash in with a flying kick. Chain into Heavy on hit. |
| C | Ironhorn Rhino | Pointer Rush | Memory Blast | Wind up, then charge through one incoming hit. |
| C# | Jade Drake | Delegate Blade | Dragonfire Zone | Throw a blade that bounces off the ground. |
| Swift | Scarlet Hunter | Swift Ascent | Sonic Streak | Rise into an uppercut to intercept jumps or juggle. |
| Kotlin | Prism Fox | Null Shift | Coroutine Mirage | Blink past your rival and strike from behind. |
| PHP | Mighty Elephant | Array Quake | Full Stack Fault | Stomp to send a shock wave along the ground. |
| Ruby | Crystal Bat | Gem Drain | Crimson Gem | Recover a little health when the red crystal hits. |
| Lua | Starlit Familiar | Moonfall | Full Moon | Call down a moonstone at a steep angle. |
| Zig | Spark Bee | Zigzag Sting | Zero-Cost Flash | Rise over low shots, then dive in with a sting. |
| Dart | Ninja Frog | Triple Dart | Dart Storm | Fan out three darts. Land multiple hits up close. |
| Scala | Scarlet Drake | Flame Steps | Lava Spiral | Raise three pillars of fire in quick succession. |
| Elixir | Violet Wisp | Pipe Portal | Eternal Phoenix | Open a portal behind your rival to fire at their back. |
| Haskell | Lambda Ram | Lazy Orb | Recursion Loop | Launch a hovering orb that speeds toward its target. |
| R | Stats Raccoon | Bell Curve | Limit Theorem | Lob two bouncing balls in an arc. |
| Julia | Tri-Bloom | Multi Dispatch | Singular Bloom | Launch three colored seeds at different speeds. |
| OCaml | Dune Wanderer | Pattern Storm | Desert Surge | Release a slow-moving whirlwind. |
| Bash | Terminal Bot | Command Beam | Superuser | Aim, then fire a beam across the entire stage. |

## Art, arenas and music

In the fighter guide, tap the portrait or press **Z** to see Go's goggles, TypeScript's quiver or Bash's blinking cursor. Swipe across the portrait or use the arrow keys to browse. Move previews use the same hit detection as a match, without changing your picks or stats.

Click or press a key to enable audio. Press **N** or click the speaker to adjust music and sound effects separately. Music follows the stage by default. Pick a track to loop it or select **Auto** to follow the stage again. Press **M** to mute or unmute. Your browser saves volume, track, mute and difficulty preferences when local storage is available.

| Stage | Track | Look for |
| --- | --- | --- |
| Fighter Select | Boot Sequence | Idle poses and move previews |
| Crescent Forest | Moonlit Woods | A waterfall, a lantern-lit bridge and fireflies |
| Neon Terminal | Neon Pulse | Air traffic, elevated trains and rooftop cables |
| Sunset Harbor | Sunset Route | Distant sails, cranes and reflections |
| Aurora Fields | Aurora Echo | Northern lights, snow and chimney smoke |
| Magma Core | Core Overload | Mountain ridges, eruptions and drifting embers |

The scenery moves in layers as fighters jump and move. Hits, blocks, parries, guard breaks and knockouts each have distinct timing and sound. Wall impacts throw debris, and landings kick up dust or ice. Compatible dual-rumble controllers respond to hits. The system's reduced motion preference disables screen shake, impact zoom, parallax and rumble.

## Development

The game, tools and tests are written in [MoonBit](https://www.moonbitlang.com/). The browser build compiles MoonBit to JavaScript. Small [foreign function bindings](https://docs.moonbitlang.com/en/latest/language/ffi.html) connect it to Canvas, Web Audio and browser events. The HTML template and stylesheet live in `src/`. The root `index.html` is generated and can be opened directly.

For development, install the [MoonBit toolchain](https://www.moonbitlang.com/download/) and Node.js 22 or later. In a POSIX shell, run `npm ci` from the project root, then `npm start`. The npm scripts look for `moon` in `~/.moon/bin` and on your PATH. To work on combat without installing Node packages, run `moon test engine --target wasm-gc`.

| Command | Purpose |
| --- | --- |
| `npm start` | Start the development build at http://127.0.0.1:4764/ and refresh after edits. |
| `npm run build` | Rebuild the self-contained offline `index.html`. |
| `npm run build:pages` | Build the static site in `dist/` with separately loaded fonts and audio. |
| `npm test` | Type-check all packages with warnings as errors. Test input, audio, translations, all 576 matchups and 1,728 seeded CPU battles. |
| `npm run test:browser` | Test the current offline file with the network disabled. |
| `npm run test:pages` | Test the production game in Chrome under a local Pages-style subdirectory. |
| `npm run balance -- 16 1` | Simulate 16 fights per side for every distinct pair at CPU level 1. Levels range from 0 to 2. Results describe CPU play only. |
| `npm run verify` | Rebuild both editions and run unit and browser tests. Requires Chrome. Set `CHROME_PATH` to override the executable. Playwright Firefox and WebKit are also tested if installed. |
| `npm run screenshots` | Replay scripted inputs in Chrome to capture the menu, guide, preview and battle. |
| `npm run poster` | Use Chrome to render the full roster and arena posters from the game. |
| `npm run gallery` | Capture menus, hits, touch controls, stages and all 24 specials in `.cache/gallery/`. |
| `npm run atlas -- idle punch` | Export sprite sheets for selected poses. Use `npm run proof -- rust moonbit` to inspect a pair of fighters. |
| `npm run capture -- 390x844 1280x720` | Capture the offline game at specific viewport sizes. |
| `npm run record` | Render a 60 fps gameplay video with synchronized Web Audio. Requires Chrome and FFmpeg with libx264 and AAC. |
| `npm run bundle` | Build the offline file and package it with documentation, sources, tests, assets and previews. Requires zip and unzip. |

Preview tools and CPU statistics default to Chinese. Set `GAME_LANG=en` to use English, for example `GAME_LANG=en npm run poster`. English previews go in `preview/en/`.

### Wasm GC experiment

`npm run build:wasm` creates a playable offline page at `_build/wasm/index.html` and a release binary at `_build/wasm/game.wasm`. The page embeds the binary, browser bindings and assets. Use a browser with Wasm GC and [JS string builtins](https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html). The default offline page and Pages workflow still use the JavaScript backend.

The MoonBit packager splits the existing browser bindings into typed imports and their host implementations in a temporary build tree. It runs `moon build game/client --target wasm-gc --release` there. Keeping the bindings in moonfmt blocks lets both builds share one API. The recording tools stay outside the Wasm player.

| Command | Measurement |
| --- | --- |
| `npm run test:wasm` | Build Wasm GC, test the engine and exercise the offline player in the installed browsers. |
| `npm run bench:engine` | Compare release engines in one Node/V8 process. Each pass checks the same 1,728 seeded rounds. |
| `npm run bench:frames -- 6` | Build both players and alternate six fresh Chrome pages per backend. Each page replays 660 warm-up frames and 660 measured frames with audio off. |
| `FRAMEBENCH_LIVE=1 npm run bench:frames -- 2` | Also measure browser animation frame intervals during a separate real-time replay. |

Measurements and screenshots go to `.cache/framebench/`. The frame timer includes simulation and Canvas commands. It ends before GPU presentation. First-screen timing ends when the initial drawing callback returns.

## GitHub Pages

Each push to `main` runs the [Pages workflow](.github/workflows/pages.yml), which sets up MoonBit, installs locked npm dependencies, runs tests and publishes the contents of `dist/`. The site contains just the game page, fonts and audio. For a fork, select **GitHub Actions** under **Settings → Pages**. Run `PAGES_URL=https://tesserula.github.io/code-clash/ npm run test:pages` to check the live game. Run `npm run verify` before committing changes to keep the standalone file up to date.

## Source and credits

- [engine](engine/) runs the 60 Hz simulation, CPU decisions, hit detection and skills. Edit [roster.mbt](engine/roster.mbt) to tune a fighter.
- [game/client](game/client/) starts the browser game. [game](game/) handles input, procedural sprites, the camera, hit effects and HUD. [study.mbt](game/study.mbt) uses the same match engine for move previews.
- [ui](ui/) contains menus, both languages and [fighter bios](ui/profiles.mbt). [scenery](scenery/) draws the five arenas and [audio](audio/) mixes the tracks and effects in `assets/`.
- [tools](tools/) contains the server, packager, balance simulator and media exporters. The [studio entry point](tools/studio/) keeps recording controls out of player builds. [qa](qa/) tests both releases with Playwright.

The pixel art is drawn on Canvas. Sound generated the music and effects for this game. The interface uses TakWolf's Fusion Pixel Font under the [SIL Open Font License 1.1](assets/Fusion-Pixel-LICENSE.txt).
