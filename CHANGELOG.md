# Changelog

All notable user-visible changes to this port should be documented here.

## Unreleased

- Started repository documentation and macOS porting notes for Cuyo 2.1.0.
- Added a modern Homebrew macOS build path using `sdl12-compat`, Homebrew LLVM, and an `SDL2_mixer` fallback when SDL_mixer 1.2 is unavailable.
- Fixed the macOS SDLmain startup path so `src/cuyo -h` exits without opening/hanging in Cocoa startup.
- Added `make app` to build an ad-hoc signed, movable `Cuyo.app` bundle with resources and bundled non-system Homebrew dylibs.
- Hardened app bundle creation to avoid overwriting non-Cuyo apps and to use bundled data/translations only when running from an actual `.app` bundle.
- Converted source, build, documentation, and maintainer text files from legacy Latin-1 to UTF-8 while leaving runtime level data and compiled translations unchanged.
- Added an experimental Emscripten/WebAssembly build path with runtime data packaging and a browser HTML shell under `web/`; browser audio is stubbed for the first milestone.
- Added Emscripten SDL compatibility fixes for color keys, ignored events, and the browser main loop while preserving the native SDL loop.
- Fixed browser startup crashes so the Cuyo title/menu renders in a Playwright-verified canvas smoke test.
- Added opt-in browser module music with `WEB_SOUND=1 web/build.sh`, using Emscripten `libmodplug` while leaving browser sound effects muted for now.
- Improved the browser shell so the game canvas fills the available window while preserving its aspect ratio.
- Added a GitHub Pages workflow that builds the audio-enabled WebAssembly package and deploys it from `web/dist/`.
