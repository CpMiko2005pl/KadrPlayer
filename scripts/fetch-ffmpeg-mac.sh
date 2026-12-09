#!/usr/bin/env bash
# Puts static macOS ffmpeg + ffprobe into vendor/ffmpeg (bundled into Kadr.app as Contents/Resources/ffmpeg).
# Usage: scripts/fetch-ffmpeg-mac.sh arm64|x64   — pinned FFmpeg 9.1 builds from https://ffmpeg.martin-riedl.de
set -euo pipefail
arch=${1:?arm64 or x64}
case "$arch" in
  arm64) dir=arm64/1795207104_9.1
         sums=("1f66e9a690a7f1c9e60b012379f8869c11818d1797f45b21dbb2f2564ba61ae1" "6ef2df5f575042923a28537ab37adf936f28bf3e7b85de23a1447ed447ec1dbd") ;;
  x64)   dir=amd64/1795212433_9.1
         sums=("35b3d82cccc2c1d644d49d15f5e57eb913a08ef68f798042c90eecec62c51f1e" "41ca7b7cba7992e33f1da3f1bf54db8ec103a4d387b1bfac3162062e8b1074ad") ;;
  *) echo "unknown arch $arch" >&2; exit 1 ;;
esac
root=$(cd "$(dirname "$0")/.." && pwd)
dest="$root/vendor/ffmpeg"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
rm -rf "$dest"; mkdir -p "$dest"
i=0
for name in ffmpeg ffprobe; do
  curl -fsSL --retry 3 -o "$tmp/$name.zip" "https://ffmpeg.martin-riedl.de/download/macos/$dir/$name.zip"
  echo "${sums[$i]}  $tmp/$name.zip" | shasum -a 256 -c -
  unzip -q -o "$tmp/$name.zip" -d "$tmp/$name"
  install -m 755 "$tmp/$name/$name" "$dest/$name"
  i=$((i + 1))
done
file "$dest/ffmpeg" "$dest/ffprobe"
version=$("$dest/ffmpeg" -hide_banner -version | head -n 1)
cat > "$dest/FFMPEG-LICENSE.txt" <<EOF
Kadr bundles FFmpeg ($version).
FFmpeg is free software licensed under the GNU General Public License version 3 (this build includes GPL components such as libx264 and libx265).
Build: https://ffmpeg.martin-riedl.de  Source code: https://ffmpeg.org/download.html and https://github.com/FFmpeg/FFmpeg
License text: https://www.gnu.org/licenses/gpl-3.0.txt
EOF
echo "vendor/ffmpeg ready: $version"
