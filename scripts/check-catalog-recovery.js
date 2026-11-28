// Run with Electron. The two local sources start with a working non-Alfa default.
const { app, webContents, session } = require('electron');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const root = path.join(__dirname, '..');
process.env.KADR_DEBUG = '1';
process.env.KADR_USER_DATA = fs.mkdtempSync(path.join(os.tmpdir(), 'kadr-catalog-check-'));
const ffmpeg = path.join(process.env.KADR_FFMPEG_DIR || path.join(root, 'vendor', 'ffmpeg'), 'ffmpeg.exe');
const clip = execFileSync(ffmpeg, ['-v', 'error', '-f', 'lavfi', '-i', 'color=s=64x64:r=10:d=20',
  '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-t', '20', '-c:a', 'aac',
  '-c:v', 'libx264', '-movflags', 'frag_keyframe+empty_moov', '-f', 'mp4', 'pipe:1']).toString('base64');
const html = `<button class="video-play-button" onclick="selectSource(0)">Play</button>
  <div class="iframe-body"><button class="iframe-button"></button>
  ${['Hydra1','Alfa'].map((name,i) => `<button data-id="${name}" class="iframe-server-button"
    onclick="selectSource(${i})"><p>${name}</p></button>`).join('')}</div><video muted loop></video>
  <script>function selectSource(i) {
    document.querySelectorAll('.iframe-server-button').forEach((el,k) => el.classList.toggle('active', k === i));
    document.querySelector('video').src = 'data:video/mp4;base64,${clip}';
  }</script>`;
app.whenReady().then(() => session.fromPartition('kadr-hydra').protocol.handle('https',
  () => new Response(html, { headers: { 'Content-Type': 'text/html' } })));

async function wait(check, label, timeout = 45000) {
  const deadline = Date.now() + timeout;
  while (Date.now() < deadline) {
    if (await check()) return;
    await new Promise(resolve => setTimeout(resolve, 150));
  }
  throw new Error('Timeout: ' + label);
}

app.once('browser-window-created', (_, win) => win.webContents.once('did-finish-load', async () => {
  const ui = code => win.webContents.executeJavaScript(code, true);
  const source = () => webContents.getAllWebContents().find(w => w !== win.webContents && w.getURL().endsWith('/movie/test'));
  const playing = (name, minTime) => source()?.executeJavaScript(`
    document.querySelector('.iframe-server-button.active')?.dataset.id === ${JSON.stringify(name)}
    && document.querySelector('video[data-kadr-film]')?.currentTime > ${minTime}`).catch(() => false);
  try {
    await wait(() => ui('!!window.app'), 'application');
    await ui("document.querySelector('#license-dialog').close(); app.playlist.push({catalog:true,title:'Test',path:'https://hydrahd.com/movie/test'});app.playIndex(0)");
    await wait(() => playing('Alfa', 1), 'Alfa has priority over the working default');
    await source().executeJavaScript("document.querySelector('video').currentTime = 8");
    await wait(() => ui("document.querySelector('#t-cur').textContent.endsWith('08')"), 'position before failure');
    await source().executeJavaScript("document.querySelector('video').remove()");
    await wait(() => playing('Hydra1', 7.5), 'recovery with position', 6500);
    await source().executeJavaScript("document.querySelector('video').remove()");
    await wait(() => ui("document.querySelector('#app').classList.contains('error')"), 'all sources exhausted');
    await ui("document.querySelector('[data-act=retry-catalog]').click()");
    await wait(() => playing('Alfa', 0.4), 'retry starts with Alfa');
    console.log('OK: Alfa priority, recovery with position, exhaustion and retry');
    app.exit(0);
  } catch (error) {
    console.error('Final UI', await ui("document.querySelector('#app').className"), webContents.getAllWebContents().map(w => [w.id,w.getURL()]));
    if (source()) console.error('Final source', await source().executeJavaScript("[document.querySelector('.active')?.dataset.id,document.querySelector('video')?.readyState,document.querySelector('video')?.currentTime,document.querySelector('video')?.paused,!!document.querySelector('[data-kadr-film]')]"));
    console.error(error);
    app.exit(1);
  }
}));
process.argv.splice(1);
require('../main');
