# Web Build Notes

These notes track the experimental Emscripten/WebAssembly browser port.

## Goal

The first target is a preservation-oriented WebAssembly build of the existing C++ code. This keeps the original parser, level behavior, SDL-style rendering, and asset loading as the reference implementation before considering any native JavaScript rewrite.

## Dependencies

Install Emscripten and make sure its tools are on `PATH`:

```sh
emcc --version
emconfigure --version
emmake --version
node --version
```

## Build

Use the helper script to configure and build out-of-tree, package the runtime data into Emscripten's virtual filesystem, and copy browser-facing files into `web/dist/`:

```sh
web/build.sh
```

This old Autotools tree cannot be configured in-tree and out-of-tree at the same time. If a native source-tree build was configured first, run `make distclean` before `web/build.sh`.

The helper cleans compiled objects in the out-of-tree `src` build before each web build. This is intentional because options such as `WEB_SOUND=1` change compile-time flags, and the legacy Makefiles do not otherwise notice that existing `.o` files are stale.

The script writes `web/dist/index.html`, `web/dist/cuyo.js`, `web/dist/cuyo.wasm`, and `web/dist/cuyo.data`. Serve the directory over HTTP rather than opening it through `file://`:

```sh
python3 -m http.server --directory web/dist 8000
```

Then open `http://localhost:8000/`.

The browser shell scales the canvas to the largest size that fits the current viewport while preserving the canvas's runtime aspect ratio. The log panel stays hidden until Cuyo or Emscripten prints output.

Browser music is available as an opt-in experimental build:

```sh
WEB_SOUND=1 web/build.sh
```

This keeps SDL 1 video/input and uses Emscripten's `libmodplug` port to decode `data/sounds/cuyo.it` through SDL audio. Sound effects are still muted in this mode. Browsers block WebAudio until a user gesture, so click the page once after it loads to unlock music playback.

## GitHub Pages

The repository includes a Pages workflow at `.github/workflows/pages.yml`. On pushes to `main`, it installs Emscripten, runs `WEB_SOUND=1 web/build.sh`, verifies the package with `node cuyo.js -h`, uploads `web/dist/`, and deploys the playable browser build to GitHub Pages.

Live build: <https://lambadalambda.github.io/cuyo-2.1.0/>

## Manual Configure Probe

The manual configure command is useful while debugging configure or compiler probes. Use an out-of-tree build so the native macOS configuration remains intact:

```sh
mkdir build-web
cd build-web
PATH="$(pwd)/../web:$PATH" emconfigure ../configure \
  --disable-sdltest \
  --datadir=/data \
  --localedir=/locale \
  SDL_CONFIG="$(pwd)/../web/sdl-config-emscripten" \
  CXXFLAGS="-Wall -W -ansi -fexceptions" \
  LIBS="-sUSE_ZLIB=1"
```

The scripts under `web/` are configure shims for Emscripten's SDL 1 port. They also satisfy the existing SDL_mixer configure checks while the default browser build uses sound stubs; pass `WEB_SOUND=1` to enable the experimental music-only backend.

## Current Milestones

- Build a Node-runnable `cuyo -h` output. Done with `build-web/src/cuyo`.
- Package runtime data into Emscripten's virtual filesystem. Done in `web/build.sh` by preloading `.ld`, `pics/`, and `sounds/` into `/data/cuyo`.
- Refactor the blocking SDL main loop into a browser-compatible tick using `emscripten_set_main_loop`. Done for Emscripten builds; native builds keep the original blocking loop.
- Open the title/menu in a browser canvas. Done with a Playwright screenshot smoke test against `web/dist/` served over HTTP.
- Scale the browser canvas to fit desktop and mobile viewports without stretching. Done in `web/index.html`.
- Play the title music in the browser. Done experimentally with `WEB_SOUND=1`; Playwright verified WebAudio transitions from `suspended` to `running` after a click.
- Deploy a playable browser build through GitHub Pages. Workflow added; deployment runs on pushes to `main` once Pages is enabled on the GitHub repository.

## Current Limitations

- Browser sound effects are still muted. The optional browser audio path currently plays module music only, using `libmodplug` rather than SDL_mixer.
- Browser title/menu startup has been smoke-tested with Playwright, but interactive gameplay and level loading still need manual or automated browser verification.
