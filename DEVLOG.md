# Development Log

## 2026-06-01

- Inspected the Cuyo 2.1.0 source tree before making changes.
- Identified the main build stack as Autotools, C++, SDL 1.2, SDL_mixer, optional zlib, gettext, flex, bison, Perl, and optional OCaml for maintainer data regeneration.
- Noted existing historical macOS handling in `src/pfaditerator.cpp`: defining `MACOSX` makes runtime data resolve from `../Resources/` relative to the executable.
- Added source-structure documentation in `docs/STRUCTURE.md` and project workflow guidance in `AGENTS.md`.
