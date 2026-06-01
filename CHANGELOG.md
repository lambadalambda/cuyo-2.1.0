# Changelog

All notable user-visible changes to this port should be documented here.

## Unreleased

- Started repository documentation and macOS porting notes for Cuyo 2.1.0.
- Added a modern Homebrew macOS build path using `sdl12-compat`, Homebrew LLVM, and an `SDL2_mixer` fallback when SDL_mixer 1.2 is unavailable.
- Fixed the macOS SDLmain startup path so `src/cuyo -h` exits without opening/hanging in Cocoa startup.
- Added `make app` to build an ad-hoc signed, movable `Cuyo.app` bundle with resources and bundled non-system Homebrew dylibs.
- Hardened app bundle creation to avoid overwriting non-Cuyo apps and to use bundled data/translations only when running from an actual `.app` bundle.
- Converted source, build, documentation, and maintainer text files from legacy Latin-1 to UTF-8 while leaving runtime level data and compiled translations unchanged.
