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
