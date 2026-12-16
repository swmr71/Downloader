#!/usr/bin/env bash
# downloader の .deb を作る。使い方: packaging/build-deb.sh <バージョン> (例: 1.0.0 / v1.0.0)
# 依存の Python パッケージ (yt-dlp 等) を同梱するので、ビルドに使った Python と
# 同じバージョンの Ubuntu で動かす前提 (Depends に python3 のバージョン範囲を入れる)。
set -euo pipefail

VERSION="${1:?usage: $0 <version>}"
VERSION="${VERSION#v}"
if ! [[ "$VERSION" =~ ^[0-9][0-9A-Za-z.+~-]*$ ]]; then
  echo "invalid version: $VERSION" >&2
  exit 1
fi

PY="${PYTHON:-/usr/bin/python3}"
PYVER="$("$PY" -c 'import sys;print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
PYNEXT="$("$PY" -c 'import sys;print(f"{sys.version_info.major}.{sys.version_info.minor+1}")')"
ARCH="$(dpkg --print-architecture)"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PKG=downloader
OUT="$ROOT/dist"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
chmod 0755 "$STAGE"

install -d "$STAGE/DEBIAN" "$STAGE/usr/lib/$PKG" "$STAGE/usr/bin" "$STAGE/usr/share/doc/$PKG"

install -m 0644 "$ROOT/downloader.py" "$STAGE/usr/lib/$PKG/downloader.py"
# imageio-ffmpeg は同梱しない (apt の ffmpeg を使う)
grep -v -i '^imageio-ffmpeg' "$ROOT/requirements.txt" > "$STAGE/requirements.deb.txt"
"$PY" -m pip install --no-cache-dir --disable-pip-version-check --target "$STAGE/usr/lib/$PKG/site-packages" \
  -r "$STAGE/requirements.deb.txt" >&2
rm -f "$STAGE/requirements.deb.txt"
find "$STAGE/usr/lib/$PKG/site-packages" -name '__pycache__' -type d -prune -exec rm -rf {} +
rm -rf "$STAGE/usr/lib/$PKG/site-packages/bin"
chmod -R u=rwX,go=rX "$STAGE/usr/lib/$PKG"

install -m 0644 "$ROOT/LICENSE" "$STAGE/usr/share/doc/$PKG/copyright"
install -m 0644 "$ROOT/README.md" "$STAGE/usr/share/doc/$PKG/README.md"

cat > "$STAGE/usr/bin/$PKG" <<'WRAP'
#!/bin/sh
# カレントディレクトリの videos.csv を読み、downloads/ に保存する
PYTHONPATH=/usr/lib/downloader/site-packages exec /usr/bin/python3 -B /usr/lib/downloader/downloader.py "$@"
WRAP
chmod 0755 "$STAGE/usr/bin/$PKG"

SIZE="$(du -sk --exclude=DEBIAN "$STAGE" | cut -f1)"
cat > "$STAGE/DEBIAN/control" <<CTRL
Package: $PKG
Version: $VERSION
Section: video
Priority: optional
Architecture: $ARCH
Installed-Size: $SIZE
Depends: python3 (>= $PYVER), python3 (<< $PYNEXT), ffmpeg
Maintainer: clusters-prj <noreply@clusters-prj.com>
Homepage: https://github.com/swmr71/Downloader
Description: Batch video downloader (yt-dlp)
 Reads URLs from videos.csv in the current directory and downloads them
 into downloads/ with yt-dlp, marking finished rows as done.
CTRL

mkdir -p "$OUT"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT/${PKG}_${VERSION}_${ARCH}.deb" >/dev/null
echo "$OUT/${PKG}_${VERSION}_${ARCH}.deb"
