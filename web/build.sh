#! /bin/sh

set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

absolute_path() {
  case "$1" in
    /*) printf '%s\n' "$1" ;;
    *) printf '%s\n' "$ROOT/$1" ;;
  esac
}

require_safe_output_dir() {
  case "$1" in
    ""|/)
      echo "Refusing unsafe output path: $1" >&2
      exit 1
      ;;
    */../*|*/..)
      echo "Refusing output path containing '..': $1" >&2
      exit 1
      ;;
    "$ROOT/build-web"|"$ROOT/build-web/"*|"$ROOT/web/dist"|"$ROOT/web/dist/"*)
      return 0
      ;;
  esac

  if [ "${CUYO_WEB_ALLOW_EXTERNAL_DIRS:-}" != 1 ]; then
    echo "Refusing output path outside build-web or web/dist: $1" >&2
    echo "Set CUYO_WEB_ALLOW_EXTERNAL_DIRS=1 to override." >&2
    exit 1
  fi
}

BUILD_DIR=$(absolute_path "${BUILD_DIR:-build-web}")
DIST_DIR=$(absolute_path "${DIST_DIR:-web/dist}")
PRELOAD_DIR="$BUILD_DIR/preload/cuyo"
WEB_CXXFLAGS=${WEB_CXXFLAGS:--Wall -W -ansi -fexceptions}
CONFIGURE_LIBS="-sUSE_ZLIB=1 ${EXTRA_CONFIGURE_LIBS:-}"
WEB_LIBS="--preload-file $PRELOAD_DIR@/data/cuyo -sUSE_ZLIB=1 -sEXIT_RUNTIME=1 ${EXTRA_LIBS:-}"
WEB_SOUND=${WEB_SOUND:-0}

case "$WEB_SOUND" in
  0) ;;
  1)
    WEB_CXXFLAGS="$WEB_CXXFLAGS -DCUYO_WEB_ENABLE_SOUND -sUSE_MODPLUG=1"
    WEB_LIBS="$WEB_LIBS -sUSE_MODPLUG=1"
    ;;
  *)
    echo "WEB_SOUND must be 0 or 1" >&2
    exit 1
    ;;
esac

require_safe_output_dir "$BUILD_DIR"
require_safe_output_dir "$DIST_DIR"

if [ -f "$ROOT/config.status" ]; then
  echo "The source tree is already configured in-tree." >&2
  echo "Run 'make distclean' before using the out-of-tree web build." >&2
  exit 1
fi

mkdir -p "$BUILD_DIR" "$DIST_DIR"

rm -rf "$PRELOAD_DIR"
mkdir -p "$PRELOAD_DIR"
cp "$ROOT"/data/*.ld "$PRELOAD_DIR"/
cp -R "$ROOT/data/pics" "$PRELOAD_DIR"/
cp -R "$ROOT/data/sounds" "$PRELOAD_DIR"/

cd "$BUILD_DIR"

PATH="$ROOT/web:$PATH" emconfigure "$ROOT/configure" \
  --disable-sdltest \
  --datadir=/data \
  --localedir=/locale \
  SDL_CONFIG="$ROOT/web/sdl-config-emscripten" \
  CXXFLAGS="$WEB_CXXFLAGS" \
  LIBS="$CONFIGURE_LIBS"

rm -f "$BUILD_DIR/src/cuyo" "$BUILD_DIR/src/cuyo.wasm" "$BUILD_DIR/src/cuyo.data"

emmake make -C src clean
emmake make -C src LIBS="$WEB_LIBS"

if [ ! -f "$BUILD_DIR/src/cuyo.data" ]; then
  echo "Missing $BUILD_DIR/src/cuyo.data; packaged web build would not have runtime data." >&2
  exit 1
fi

rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"
cp "$BUILD_DIR/src/cuyo" "$DIST_DIR/cuyo.js"
cp "$BUILD_DIR/src/cuyo.wasm" "$DIST_DIR/"
cp "$BUILD_DIR/src/cuyo.data" "$DIST_DIR/"
cp "$ROOT/web/index.html" "$DIST_DIR/"

cat <<EOF
Wrote $DIST_DIR

Serve it with:
  python3 -m http.server --directory "$DIST_DIR" 8000
EOF
