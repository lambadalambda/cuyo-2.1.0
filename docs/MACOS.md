# macOS Build Notes

These notes describe the current source-tree build path on modern macOS with Homebrew.

## Dependencies

Install the currently available compatibility libraries and tools:

```sh
brew install sdl12-compat sdl2_mixer pkg-config llvm
```

Homebrew no longer provides SDL_mixer 1.2. The port keeps SDL 1.2 video/input through `sdl12-compat` and falls back to `SDL2_mixer` for audio.

If Homebrew cannot write its default cache in a restricted environment, set a writable cache first:

```sh
export HOMEBREW_CACHE=/path/to/writable/cache
```

## Configure And Build

Use Homebrew LLVM explicitly if Apple's command-line compiler wrapper is missing or broken:

```sh
CXX=/opt/homebrew/opt/llvm/bin/clang++ ./configure --datadir="$(pwd)/data" --localedir="$(pwd)/locale"
make
```

For local source-tree data lookup, create the layout expected by `pkgdatadir=$(datadir)/cuyo`:

```sh
ln -s . data/cuyo
```

The symlink is ignored by git.

## Smoke Checks

The non-graphical help path should exit immediately:

```sh
src/cuyo -h
```

To launch from the source tree after building and creating `data/cuyo`, run:

```sh
src/cuyo
```

Running from inside `data/` with `../src/cuyo` is also useful while checking asset lookup.

## App Bundle

Build a movable macOS app bundle after `configure`:

```sh
make app
```

This creates `Cuyo.app` in the repository root. The bundle contains:

- `Contents/MacOS/cuyo`: the game executable.
- `Contents/Resources`: level files, images, sounds, translations, and app icon.
- `Contents/Frameworks`: non-system Homebrew dylibs copied from the linked executable and rewritten with `@executable_path` install names.

The bundler ad-hoc signs copied dylibs and the final app when `codesign` is available.
If the output path already exists, it must be an existing Cuyo app bundle; the bundler refuses to overwrite other `.app` directories.

You can choose a different output path:

```sh
make app APP_BUNDLE="$HOME/Desktop/Cuyo.app"
```

After building, move or copy `Cuyo.app` to `/Applications`. The app bundle data lookup uses `Contents/Resources`, while source-tree builds still fall back to `PKGDATADIR`.

Useful bundle checks:

```sh
Cuyo.app/Contents/MacOS/cuyo -h
otool -L Cuyo.app/Contents/MacOS/cuyo
codesign --verify --deep --strict Cuyo.app
```

For portability, `otool -L` output for the executable and copied dylibs should not contain Homebrew paths such as `/opt/homebrew` or `/usr/local`.

The `-h` smoke check does not load game resources. To verify bundled data lookup, launch a copied or moved `Cuyo.app` normally and confirm that the title/menu appears.
