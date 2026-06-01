# AGENTS.md

## Goal

Port Cuyo 2.1.0 to build and run reliably on modern macOS while preserving the original game behavior, level data, artwork, sound, and release history as much as practical.

## Basic Rules

- Work test-first where feasible. Add or update a focused test, build check, parser fixture, or reproducible manual verification before changing behavior.
- Keep commits small and topical. Separate import/setup, build-system fixes, platform compatibility, gameplay fixes, documentation, and formatting-only changes.
- Carry `CHANGELOG.md` for user-visible changes and compatibility notes.
- Carry `DEVLOG.md` for dated engineering notes, commands run, blockers, and porting decisions.
- Prefer the smallest correct change. Do not rewrite subsystems unless the current SDL 1.2 compatibility path is proven insufficient.
- Preserve original assets and level behavior. Treat parser, level data, scoring, and timing changes as gameplay-sensitive.
- Do not commit generated build outputs unless they are intentionally shipped release artifacts already tracked in this source distribution.
- If the worktree contains unrelated user changes, do not revert or overwrite them.

## Basic Tooling

- Version control: `git`.
- Build entry points: `./configure`, `make`, `make -C src run`, and `./autogen.sh` when regenerating Autotools files.
- Build system: Autoconf, Automake, generated `configure`, generated `Makefile.in`, and package-specific macros in `sdl.m4` and `acinclude.m4`.
- Compiler: C++ compiler accepted by Autoconf, currently using legacy flags from `configure.ac`.
- Graphics/audio dependencies: SDL 1.2, SDL_mixer, and optionally `sdl12-compat` on modern macOS if native SDL 1.2 is unavailable. Current Homebrew builds may use `SDL2_mixer` as a fallback because SDL_mixer 1.2 is no longer packaged.
- Compression dependency: zlib for `.xpm.gz` assets.
- Parser generators: flex and bison for `src/scanner.ll` and `src/parser.yy`.
- Translation tooling: gettext files under `po/`.
- Data generation: Perl for `data/genSummary.pl`; OCaml is only needed for `--enable-datasrc-maintainer-mode` and `datasrc/` regeneration.

## Restricted System Note

This porting work may run in a restricted execution environment. If required tools, libraries, Homebrew packages, SDK access, display access, audio access, or broader execution permissions are missing, stop and ask the user to install software or grant the needed rights instead of attempting unsafe workarounds.

## Expected Verification

- Run `./configure` with explicit local data paths when possible.
- Run `make` and capture compiler/linker failures in `DEVLOG.md`.
- If a binary is produced, run `src/cuyo -h` first, then a local source-tree run with data lookup configured.
- For parser or level-data changes, exercise representative `.ld` files and document the command or manual check.
- For macOS app-bundle work, verify both source-tree data lookup and bundle `Resources` lookup.
