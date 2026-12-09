#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y --no-install-recommends /packages/*.deb xvfb xauth
test "$(dpkg-query -W -f='${Architecture}' kadr-player)" = amd64
desktop=$(dpkg -L kadr-player | grep -E '/applications/[^/]+\.desktop$')
grep -q 'video/mp4' "$desktop"
command -v kadr-player
useradd -m tester
ffmpeg -v error -f lavfi -i testsrc2=size=128x72:rate=10 -t 2 -c:v libvpx /tmp/kadr-test.webm
cat >/tmp/kadr-test.js <<'TEST'
if (!document.querySelector('#license-dialog').open) throw Error('Missing first-run activation dialog');
const file = '/tmp/kadr-test.webm';
const version = await window.kadr.ffmpegVersion();
const info = await window.kadr.probe(file);
if (!version || !info.streams.some(s => s.codec_name === 'vp8')) throw Error('FFmpeg or ffprobe failed');
const config = await window.kadr.init();
const video = document.createElement('video');
video.muted = true;
video.src = config.base + '/file?k=' + encodeURIComponent(config.token) + '&p=' + encodeURIComponent(file);
await video.play();
await new Promise(resolve => video.requestVideoFrameCallback(resolve));
await window.kadr.test.log('DEBIAN_FRAME_OK', version);
await window.kadr.test.quit();
TEST
# Docker's default namespace policy prevents Chromium's nested sandbox in this disposable test.
runuser -u tester -- env HOME=/home/tester KADR_DEBUG=1 KADR_NO_EXTERNAL=1 KADR_TEST_SCRIPT=/tmp/kadr-test.js \
  timeout 90 xvfb-run -a kadr-player --no-sandbox --disable-gpu >/tmp/kadr-gui.log 2>&1 || { cat /tmp/kadr-gui.log; exit 1; }
grep 'TEST DEBIAN_FRAME_OK' /tmp/kadr-gui.log || { cat /tmp/kadr-gui.log; exit 1; }
