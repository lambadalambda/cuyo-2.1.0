# Development Log

## 2026-06-01

- Inspected the Cuyo 2.1.0 source tree before making changes.
- Identified the main build stack as Autotools, C++, SDL 1.2, SDL_mixer, optional zlib, gettext, flex, bison, Perl, and optional OCaml for maintainer data regeneration.
- Noted existing historical macOS handling in `src/pfaditerator.cpp`: defining `MACOSX` makes runtime data resolve from `../Resources/` relative to the executable.
- Added source-structure documentation in `docs/STRUCTURE.md` and project workflow guidance in `AGENTS.md`.
- Initialized a git repository and committed the current source snapshot as `0ddab70 Import Cuyo 2.1.0 source`. The first signed commit attempt failed because this restricted session has no signing-agent socket, so the import commit was made with `--no-gpg-sign` without changing git config.
- Ran `./configure --datadir="$(pwd)/data" --localedir="$(pwd)/locale"`. Configure failed before project dependency checks because the selected C++ compiler cannot create executables.
- `config.log` shows `/usr/bin/g++` dispatching through `xcrun`, which cannot find `clang++`: `xcrun: error: unable to find utility "clang++", not a developer tool or in PATH`.
- `clang++ --version` reports `xcode-select: Failed to locate 'clang++', and no install could be requested (perhaps no UI is present). Please install manually from 'developer.apple.com'.`
- Checked SDL discovery after the compiler failure: `sdl-config` is not on `PATH`, and `pkg-config` has no `sdl`, `sdl12_compat`, or `SDL_mixer` entries.
- Checked Homebrew availability. `brew` exists at `/opt/homebrew/bin/brew`, but `brew list --versions sdl12-compat sdl_mixer` fails in this restricted session with `Operation not permitted` while opening the Homebrew bootsnap cache under `~/Library/Caches/Homebrew`.
- Porting is blocked until the user installs or grants access to working command-line developer tools and SDL 1.2 compatibility dependencies.
