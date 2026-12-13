#!/usr/bin/env bash
# Build a small, audio-only ffmpeg 9.1 on the host for the Little Elephant server image.
# Uses the user's own ffmpeg-9.1.tar.xz; does NOT touch the configured source tree in ~/Downloads.
set -euo pipefail
TARBALL=$HOME/Downloads/VideoProcessing/ffmpeg/ffmpeg-9.1.tar.xz
W=${W:-/tmp/ffmpeg-audio-build}
DEST=$(cd "$(dirname "$0")" && pwd)/ffmpeg
rm -rf "$W"; mkdir -p "$W/src" "$W/out"
tar -xJf "$TARBALL" -C "$W/src" --strip-components=1
cd "$W/src"
./configure \
  --prefix=/usr/local \
  --disable-shared --enable-static \
  --disable-autodetect \
  --disable-doc --disable-ffplay --disable-debug \
  --enable-libopus --enable-libmp3lame --enable-libvorbis --enable-libsoxr \
  2>&1 | tee "$W/configure.log" | tail -5
make -j"$(nproc)" 2>&1 | tail -3
make install DESTDIR="$W/out" >/dev/null
echo; echo "== result"
"$W/out/usr/local/bin/ffmpeg" -hide_banner -version | head -1
ls -lh "$W/out/usr/local/bin/"
echo "== ldd (should list only a few system libs, no 'not found')"
ldd "$W/out/usr/local/bin/ffmpeg" "$W/out/usr/local/bin/ffprobe"
mkdir -p "$DEST/bin"; cp "$W/out/usr/local/bin/ffmpeg" "$W/out/usr/local/bin/ffprobe" "$DEST/bin/"
(cd "$DEST" && sha256sum bin/ffmpeg bin/ffprobe > SHA256SUMS)
echo "DONE -> $DEST/bin"
