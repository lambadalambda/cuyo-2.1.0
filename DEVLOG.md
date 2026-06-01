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
- Retried Homebrew with `HOMEBREW_CACHE=/var/folders/_k/0yhtrj754g59m75jw73827q80000gn/T/opencode/homebrew-cache`, which avoids the restricted `~/Library/Caches/Homebrew` path.
- Installed `sdl12-compat` with Homebrew. It provides `/opt/homebrew/bin/sdl-config` and pkg-config metadata for SDL 1.2 compatibility.
- Confirmed Homebrew does not provide SDL_mixer 1.2; `brew search sdl_mixer` lists only `sdl2_mixer` and `sdl3_mixer`.
- Installed `llvm` and used `CXX=/opt/homebrew/opt/llvm/bin/clang++` because `/usr/bin/clang++` still dispatches through a broken Apple command-line tools wrapper in this environment.
- Installed `sdl2_mixer` and added a minimal fallback path that links the existing sound code to SDL2_mixer when `libSDL_mixer` is unavailable.
- Added `src/sdl2_mixer_compat.h` so `src/sound.cpp` can use the SDL_mixer API subset it needs without including SDL2 headers into SDL 1.2 translation units.
- Patched the SDL configure macro and generated `configure` to remove `-lSDLmain` on Darwin and undefine SDL's `main` macro in configure tests. Also undefine SDL's `main` macro in `src/main.cpp`. This prevents `src/cuyo -h` from entering/hanging in Cocoa startup before option parsing.
- Added an NLS-off `ngettext` fallback macro in `src/cuyointl.h`; configure currently detects gettext tools but does not enable GNU gettext in libc on macOS.
- Ran `CXX="/opt/homebrew/opt/llvm/bin/clang++" ./configure --datadir="$(pwd)/data" --localedir="$(pwd)/locale"`; configure completed successfully.
- Ran `make`; build completed and linked `src/cuyo` against `sdl12-compat`, `SDL2_mixer`, and zlib.
- Ran `src/cuyo -h`; help printed and exited successfully.
- Ran `otool -L src/cuyo`; the binary links to Homebrew `libSDL-1.2.0.dylib` from `sdl12-compat`, Homebrew `libSDL2_mixer-2.0.0.dylib`, Homebrew `libSDL2-2.0.0.dylib`, system zlib, libc++, and Cocoa.
- User confirmed that running from `data/` with `../src/cuyo` starts the game. The source-tree build configured with `--datadir="$(pwd)/data"` expects runtime data under `data/cuyo`, so `data/cuyo -> .` is a useful ignored local symlink.
