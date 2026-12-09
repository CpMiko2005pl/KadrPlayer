#!/usr/bin/env bash
# Installs the built dmg the way a user would (copy Kadr.app out of the disk image) and checks that the app
# starts, finds its bundled FFmpeg, reads a file with ffprobe and shows a video frame. Leaves a screenshot in dist/.
set -euo pipefail
dmg=$(ls dist/*.dmg | head -n 1)
work=$(mktemp -d)
mnt="$work/mnt"
hdiutil attach "$dmg" -nobrowse -readonly -mountpoint "$mnt"
trap 'hdiutil detach "$mnt" -quiet || true' EXIT
cp -R "$mnt/Kadr.app" "$work/"
hdiutil detach "$mnt" -quiet
trap - EXIT
app="$work/Kadr.app"
codesign --verify --deep --strict "$app"
ff="$app/Contents/Resources/ffmpeg"
test -x "$ff/ffmpeg" && test -x "$ff/ffprobe"
/usr/libexec/PlistBuddy -c 'Print :CFBundleDocumentTypes:0:CFBundleTypeExtensions' "$app/Contents/Info.plist" | grep -q mkv
"$ff/ffmpeg" -v error -f lavfi -i testsrc2=size=320x180:rate=10 -t 3 -c:v libvpx /tmp/kadr-test.webm
cat >/tmp/kadr-test.js <<'TEST'
if (!document.querySelector('#license-dialog').open) throw Error('Missing first-run activation dialog');
if (!document.documentElement.classList.contains('os-darwin')) throw Error('macOS title bar layout not applied');
const file = '/tmp/kadr-test.webm';
const config = await window.kadr.init();
if (!config.ffmpeg.includes('/Contents/Resources/ffmpeg/ffmpeg')) throw Error('Not using the bundled FFmpeg: ' + config.ffmpeg);
const version = await window.kadr.ffmpegVersion();
const info = await window.kadr.probe(file);
if (!version || !info.streams.some(s => s.codec_name === 'vp8')) throw Error('FFmpeg or ffprobe failed');
const video = document.createElement('video');
video.muted = true;
video.src = config.base + '/file?k=' + encodeURIComponent(config.token) + '&p=' + encodeURIComponent(file);
await video.play();
await new Promise(resolve => video.requestVideoFrameCallback(resolve));
await window.kadr.test.log('MAC_FRAME_OK', version);
await new Promise(resolve => setTimeout(resolve, 1500));
await window.kadr.test.log('MAC_SCREENSHOT');
await new Promise(resolve => setTimeout(resolve, 2500));
await window.kadr.test.quit();
TEST
log=/tmp/kadr-gui.log
KADR_DEBUG=1 KADR_NO_EXTERNAL=1 KADR_TEST_SCRIPT=/tmp/kadr-test.js KADR_USER_DATA="$work/profile" \
  "$app/Contents/MacOS/Kadr" >"$log" 2>&1 &
pid=$!
( sleep 150; kill "$pid" 2>/dev/null ) &
for _ in $(seq 1 90); do
  if grep -q 'TEST MAC_SCREENSHOT' "$log"; then screencapture -x "dist/kadr-mac-$(uname -m).png" || true; break; fi
  kill -0 "$pid" 2>/dev/null || break
  sleep 1
done
wait "$pid" || { cat "$log"; exit 1; }
grep 'TEST MAC_FRAME_OK' "$log" || { cat "$log"; exit 1; }
