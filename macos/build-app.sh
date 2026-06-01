#! /bin/sh

set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

BUNDLE_ID=org.nongnu.cuyo

if test $# -gt 0; then
  APP=$1
  case "$APP" in
    /*) ;;
    *) APP=$(pwd)/$APP ;;
  esac
else
  APP=$ROOT/Cuyo.app
fi

case "$APP" in
  *.app) ;;
  *) echo "error: app bundle path must end in .app" >&2; exit 1 ;;
esac

if test $# -gt 1; then
  EXE_SRC=$2
  case "$EXE_SRC" in
    /*) ;;
    *) EXE_SRC=$(pwd)/$EXE_SRC ;;
  esac
else
  EXE_SRC=$ROOT/src/cuyo
fi

if test ! -x "$EXE_SRC"; then
  echo "error: $EXE_SRC is missing; run make first" >&2
  exit 1
fi

APP_NAME=$(basename "$APP" .app)
CONTENTS=$APP/Contents
MACOS=$CONTENTS/MacOS
RESOURCES=$CONTENTS/Resources
FRAMEWORKS=$CONTENTS/Frameworks
EXE=$MACOS/cuyo

case "$APP" in
  /|/Applications|/Applications/) echo "error: refusing unsafe app path: $APP" >&2; exit 1 ;;
esac

bundle_identifier() {
  test -f "$1/Contents/Info.plist" || return 1
  /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null
}

if test -e "$APP"; then
  if test ! -d "$APP"; then
    echo "error: refusing to overwrite non-directory path: $APP" >&2
    exit 1
  fi
  existing_id=$(bundle_identifier "$APP" || true)
  if test "$existing_id" != "$BUNDLE_ID"; then
    echo "error: refusing to overwrite non-Cuyo app bundle: $APP" >&2
    exit 1
  fi
fi

rm -rf "$APP"
mkdir -p "$MACOS" "$RESOURCES" "$FRAMEWORKS"

install -m 755 "$EXE_SRC" "$EXE"

cat > "$CONTENTS/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleDisplayName</key>
  <string>Cuyo</string>
  <key>CFBundleExecutable</key>
  <string>cuyo</string>
  <key>CFBundleIconFile</key>
  <string>cuyo</string>
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>Cuyo</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>2.1.0</string>
  <key>CFBundleSignature</key>
  <string>CUYO</string>
  <key>CFBundleVersion</key>
  <string>2.1.0</string>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.games</string>
  <key>NSHighResolutionCapable</key>
  <true/>
</dict>
</plist>
EOF

printf 'APPLCUYO' > "$CONTENTS/PkgInfo"

for file in "$ROOT"/data/*.ld; do
  cp -p "$file" "$RESOURCES/"
done
cp -R "$ROOT/data/pics" "$RESOURCES/pics"
cp -R "$ROOT/data/sounds" "$RESOURCES/sounds"

if test -d "$ROOT/po"; then
  for file in "$ROOT"/po/*.gmo; do
    test -e "$file" || continue
    lang=$(basename "$file" .gmo)
    msgdir=$RESOURCES/locale/$lang/LC_MESSAGES
    mkdir -p "$msgdir"
    cp -p "$file" "$msgdir/cuyo.mo"
  done
fi

make_icon() {
  src=$ROOT/icons/64x64/apps/cuyo.png
  test -f "$src" || return 0

  if command -v iconutil >/dev/null 2>&1 && command -v sips >/dev/null 2>&1; then
    iconset=$CONTENTS/cuyo.iconset
    mkdir -p "$iconset"
    sips -z 16 16 "$src" --out "$iconset/icon_16x16.png" >/dev/null
    sips -z 32 32 "$src" --out "$iconset/icon_16x16@2x.png" >/dev/null
    sips -z 32 32 "$src" --out "$iconset/icon_32x32.png" >/dev/null
    sips -z 64 64 "$src" --out "$iconset/icon_32x32@2x.png" >/dev/null
    sips -z 128 128 "$src" --out "$iconset/icon_128x128.png" >/dev/null
    sips -z 256 256 "$src" --out "$iconset/icon_128x128@2x.png" >/dev/null
    sips -z 256 256 "$src" --out "$iconset/icon_256x256.png" >/dev/null
    sips -z 512 512 "$src" --out "$iconset/icon_256x256@2x.png" >/dev/null
    sips -z 512 512 "$src" --out "$iconset/icon_512x512.png" >/dev/null
    sips -z 1024 1024 "$src" --out "$iconset/icon_512x512@2x.png" >/dev/null
    if iconutil -c icns "$iconset" -o "$RESOURCES/cuyo.icns" >/dev/null 2>&1; then
      rm -rf "$iconset"
      return 0
    fi
    rm -rf "$iconset"
  fi

  cp -p "$src" "$RESOURCES/cuyo.png"
}

is_system_dylib() {
  case "$1" in
    /System/*|/usr/lib/*|@executable_path/*) return 0 ;;
    *) return 1 ;;
  esac
}

resolve_dylib() {
  dep=$1
  target=$2
  case "$dep" in
    @loader_path/*) dep=$(dirname "$target")/${dep#@loader_path/} ;;
    @*) echo "error: unsupported unresolved dylib reference $dep in $target" >&2; return 2 ;;
  esac
  if test ! -f "$dep"; then
    echo "error: could not resolve dylib dependency $1 in $target" >&2
    return 2
  fi
  printf '%s\n' "$dep"
}

bundle_dependencies_for() (
  target=$1
  otool -L "$target" | sed '1d' | while IFS= read -r line; do
    dep=$(printf '%s\n' "$line" | sed 's/^[[:space:]]*//; s/[[:space:]].*//')
    test -n "$dep" || continue
    is_system_dylib "$dep" && continue
    dep_name=$dep
    if dep=$(resolve_dylib "$dep_name" "$target"); then
      :
    else
      resolve_status=$?
      exit "$resolve_status"
    fi

    base=$(basename "$dep")
    dest=$FRAMEWORKS/$base

    if test "$target" = "$dest"; then
      continue
    fi

    if test ! -e "$dest"; then
      cp -p "$dep" "$dest"
      chmod u+w "$dest"
      install_name_tool -id "@executable_path/../Frameworks/$base" "$dest"
      bundle_dependencies_for "$dest"
    fi

    install_name_tool -change "$dep_name" "@executable_path/../Frameworks/$base" "$target"
  done
)

make_icon

if command -v otool >/dev/null 2>&1 && command -v install_name_tool >/dev/null 2>&1; then
  bundle_dependencies_for "$EXE"
else
  echo "warning: otool/install_name_tool not available; app will rely on system library paths" >&2
fi

if command -v codesign >/dev/null 2>&1; then
  for file in "$FRAMEWORKS"/*.dylib; do
    test -e "$file" || continue
    codesign --force --sign - "$file" >/dev/null
  done
  codesign --force --deep --sign - "$APP" >/dev/null
fi

echo "Built $APP_NAME at $APP"
