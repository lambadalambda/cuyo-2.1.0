# Cuyo Source Structure

This repository contains Cuyo 2.1.0, an Autotools-era C++ puzzle game built around SDL 1.2 and SDL_mixer. Most identifiers and comments are German. The executable is `src/cuyo` when built in-tree.

## Top-Level Layout

- `configure.ac`, `Makefile.am`, `acinclude.m4`, `sdl.m4`: Autotools inputs. The distributed `configure` and `Makefile.in` files are already checked into the release tarball.
- `src/`: C++ game, parser, SDL UI, sound, image loading, and level execution code.
- `data/`: Runtime level descriptions, generated summary data, image assets, and sound assets installed under the package data directory.
- `datasrc/`: Maintainer-side data/source generation helpers. Regeneration can require OCaml and the custom make scripts here.
- `docs/`: Man pages and project documentation.
- `icons/`: Desktop launcher metadata and icons.
- `po/`: gettext translations and compiled message catalogs.

## Build System

The release is configured with `./configure` and built with `make`.

Important build inputs:

- C++ compiler, `make`, Autotools if regenerating `configure` files.
- SDL 1.2 and SDL_mixer. The current configure checks are in `configure.ac` via `AM_PATH_SDL_CUYO(1.2.0)` and direct `SDL_mixer` checks. On modern Homebrew, the port can use `sdl12-compat` plus an `SDL2_mixer` fallback because SDL_mixer 1.2 is no longer packaged.
- zlib, optional at build time, enables loading `.xpm.gz` assets.
- gettext tooling for translations.
- flex and bison when regenerating `src/scanner.cc`, `src/parser.cc`, or `src/parser.h` from `src/scanner.ll` and `src/parser.yy`.
- Perl for `data/genSummary.pl`.
- OCaml only for `--enable-datasrc-maintainer-mode` and source-data regeneration.

Useful legacy commands:

- `./configure --datadir=$(pwd)/data --localedir=$(pwd)/locale`: configure for local data lookup as described in `README`.
- `make`: build.
- `make app`: build `Cuyo.app` for moving into `/Applications`.
- `make -C src run`: run the built game in debug mode.
- `./autogen.sh`: regenerate Autotools files when changing `configure.ac` or `Makefile.am`.

## Text Encoding

Source, build, documentation, and maintainer text files are maintained as UTF-8. Runtime level data under `data/` and translation catalogs under `po/` preserve their original encodings unless they are deliberately migrated with parser, font, and gettext verification.

## Runtime Data Lookup

Runtime assets are found through `PfadIterator` in `src/pfaditerator.cpp`.

- Passed level files can make their own directory the search base.
- Installed builds use the compiled `PKGDATADIR` value.
- macOS builds first search `Contents/Resources` when the executable is inside an app bundle, then fall back to `PKGDATADIR` for source-tree and installed command-line runs.
- For source-tree builds configured with `--datadir=$(pwd)/data`, Automake expands runtime data to `$(datadir)/cuyo`. Create `data/cuyo -> .` or run with an equivalent local data layout.

Modern macOS porting should preserve this behavior for app bundles while also making local development builds easy to run from the source tree.

## Core Source Areas

- `src/main.cpp`: Program entry point, gettext initialization, command-line parsing, global path setup, UI startup/shutdown.
- `src/ui.cpp`, `src/blatt.*`, `src/menueintrag.*`, `src/punktefeld.*`, `src/font.*`: Main SDL event loop, screens/menus, score display, and text rendering.
- `src/sdltools.*`: SDL 1.2 video setup, surface creation, scaling, clipping, update regions, and window title handling.
- `src/sound.*`: SDL_mixer setup, music playback, sample loading, and stereo panning.
- `src/cuyo.*`: High-level game state machine, game startup/shutdown, level progression, scoring, debug controls, and coordination between UI and game fields.
- `src/spielfeld.*`, `src/blop.*`, `src/blopgitter.*`, `src/fall.*`, `src/sorte.*`, `src/nachbariterator.*`, `src/ort.*`: Playfield model, pieces, falling logic, tile types, neighbor traversal, and positions.
- `src/leveldaten.*`, `src/datendatei.*`, `src/knoten.*`, `src/definition.*`, `src/code.*`, `src/variable.*`: Level data loading, parsed configuration tree, level definitions, and interpreted level behavior.
- `src/parser.yy`, `src/scanner.ll`, generated `src/parser.cc`, `src/parser.h`, `src/scanner.cc`: Custom `.ld` level language parser and lexer.
- `src/bilddatei.*`, `src/bildstapel.*`, `src/maske.*`, `src/xpmladen.*`: Image loading, masks, image stacks, and XPM/XPM.GZ handling.
- `src/prefsdaten.*`, `src/configdatei.*`: User preferences and config-file handling.
- `src/cuyointl.*`: gettext wrappers and translation helpers.
- `src/global.*`, `src/stringzeug.*`, `src/fehler.*`, `src/version.*`, `src/aufnahme.*`: Shared globals, string wrapper/helpers, error handling, feature-version selection, and recording/replay support.

## Data Files

- `data/summary.in` and `data/summary.ld`: Master summary of level packs and levels.
- `data/*.ld`: Level packs and shared level definitions.
- `data/pics/`: PNG, XPM, and XPM.GZ images loaded by level and UI code.
- `data/sounds/`: WAV samples and module music.
- `data/used_*.sh`, `data/genSummary.pl`: Scripts used by the data makefile to derive generated lists and summaries.
- `macos/build-app.sh`: Creates a macOS `.app` bundle with runtime resources and non-system Homebrew dylibs.

## macOS Porting Notes

The code already has a historical `MACOSX` data-path branch, but the main portability risk is SDL 1.2. Modern macOS typically provides SDL2, or SDL 1.2 compatibility through packages such as `sdl12-compat`. A careful port can proceed in small stages:

- First make the existing SDL 1.2 build work with contemporary compilers and package paths.
- Keep SDL 1.2 through `sdl12-compat` where possible. Since Homebrew no longer ships SDL_mixer 1.2, the current port links Cuyo's existing sound code to SDL2_mixer through a small local compatibility declaration header.
- Keep data lookup testable for both source-tree runs and macOS app bundles.
- Avoid rewriting game logic while stabilizing the platform layer.
