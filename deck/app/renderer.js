'use strict';

const VOICES = [
  { id: 'chaowen', label: '超文（男声）' },
  { id: 'huayan', label: '花颜（女声）' },
  { id: 'xiao_ya', label: '小雅（女声）' },
];

const $ = (id) => document.getElementById(id);
let cfg = null;

function fillVoices(select, value) {
  select.innerHTML = '';
  for (const v of VOICES) {
    const opt = document.createElement('option');
    opt.value = v.id;
    opt.textContent = v.label;
    if (v.id === value) opt.selected = true;
    select.appendChild(opt);
  }
}

function applyToUi(c) {
  $('overlayEnabled').checked = !!c.overlay.enabled;
  $('overlayLocked').checked = !!c.overlay.locked;
  $('fontSize').value = c.overlay.fontSize;
  $('fontSizeVal').textContent = c.overlay.fontSize;
  $('scale').value = c.overlay.scale;
  $('scaleVal').textContent = Number(c.overlay.scale).toFixed(2);
  $('color').value = c.overlay.color;

  $('ttsEnabled').checked = !!c.tts.enabled;
  fillVoices($('ttsPolice'), c.tts.police);
  fillVoices($('ttsNpc'), c.tts.npc);
  fillVoices($('ttsRadio'), c.tts.radio);
  $('ttsSpeed').value = c.tts.speed;
  $('ttsSpeedVal').textContent = Number(c.tts.speed).toFixed(2);
}

function readUi() {
  cfg.overlay.enabled = $('overlayEnabled').checked;
  cfg.overlay.locked = $('overlayLocked').checked;
  cfg.overlay.fontSize = Number($('fontSize').value);
  cfg.overlay.scale = Number($('scale').value);
  cfg.overlay.color = $('color').value;

  cfg.tts.enabled = $('ttsEnabled').checked;
  cfg.tts.police = $('ttsPolice').value;
  cfg.tts.npc = $('ttsNpc').value;
  cfg.tts.radio = $('ttsRadio').value;
  cfg.tts.speed = Number($('ttsSpeed').value);
  return cfg;
}

async function refreshSources() {
  const sources = await window.api.listSources();
  const sel = $('device');
  const current = cfg?.audioDevice || '';
  sel.innerHTML = '';
  for (const s of sources) {
    const opt = document.createElement('option');
    opt.value = s.name;
    opt.textContent = `${s.name}${s.state === 'RUNNING' ? ' （正在播放）' : ''}`;
    if (s.name === current) opt.selected = true;
    sel.appendChild(opt);
  }
  if (sources.length && !current) {
    const running = sources.find((s) => s.state === 'RUNNING');
    sel.value = (running || sources[0]).name;
  }
  if (!sources.length) {
    const opt = document.createElement('option');
    opt.textContent = '未找到 monitor 音频源';
    opt.value = '';
    sel.appendChild(opt);
  }
}

async function boot() {
  cfg = await window.api.getConfig();
  applyToUi(cfg);
  await refreshSources();

  const env = await window.api.detectRunnable();
  const missing = [];
  if (!env.recognize) missing.push(`识别程序（${env.root}/recognize）`);
  if (!env.packs) missing.push(`字幕包（${env.root}/packs）`);
  if (!env.tts) missing.push(`TTS（${env.root}/tts）`);
  $('env').innerHTML = missing.length
    ? `<span class="warn">缺少：${missing.join('、')}</span>`
    : '环境就绪';
}

window.api.onSubtitle((ev) => {
  const name = ev.lib === 2 ? '本地人' : (ev.lib === 1 ? '音乐' : '电台');
  $('current').textContent = `${name}：${ev.text}`;
});

window.api.onLog((text) => {
  const log = $('log');
  log.textContent = (log.textContent + text).slice(-4000);
  log.scrollTop = log.scrollHeight;
});

window.api.onState((st) => {
  $('state').textContent = st.running ? '识别中' : '未运行';
  $('state').classList.toggle('on', !!st.running);
  $('start').disabled = !!st.running;
  $('stop').disabled = !st.running;
});

$('refresh').addEventListener('click', refreshSources);

for (const id of ['fontSize', 'scale', 'ttsSpeed']) {
  $(id).addEventListener('input', () => {
    $(`${id}Val`).textContent = id === 'fontSize'
      ? $('fontSize').value
      : Number($(id).value).toFixed(2);
    const c = readUi();
    window.api.updateOverlay(c.overlay);
  });
}

for (const id of ['overlayEnabled', 'overlayLocked', 'color']) {
  $(id).addEventListener('change', () => {
    const c = readUi();
    window.api.toggleOverlay(c.overlay.enabled);
    window.api.updateOverlay(c.overlay);
  });
}

for (const btn of document.querySelectorAll('.preview')) {
  btn.addEventListener('click', () => {
    const ch = btn.dataset.ch;
    const voice = $('tts' + ch[0].toUpperCase() + ch.slice(1)).value;
    $('current').textContent = `试听：${voice}（${ch}）`;
    // 试听通过 TTS 脚本的同款流程，交给主进程后续扩展；这里先提示
  });
}

$('start').addEventListener('click', async () => {
  const c = readUi();
  c.audioDevice = $('device').value;
  const res = await window.api.start(c);
  if (!res.ok) {
    $('current').textContent = `启动失败：${res.error}`;
    $('current').classList.add('warn');
  }
  window.api.toggleOverlay(c.overlay.enabled);
  window.api.updateOverlay(c.overlay);
});

$('stop').addEventListener('click', () => window.api.stop());

$('save').addEventListener('click', async () => {
  const c = readUi();
  c.audioDevice = $('device').value;
  await window.api.setConfig(c);
  await window.api.updateOverlay(c.overlay);
  $('current').textContent = '设置已保存';
});

async function refreshPolice() {
  const st = await window.api.policeStatus();
  $('policeStatus').textContent = st.installed ? `已安装：${st.path}` : '未安装';
}

$('policeImport').addEventListener('click', async () => {
  $('policeStatus').textContent = '导入中…（大文件需要几分钟）';
  const res = await window.api.policeImport();
  if (res.cancelled) { await refreshPolice(); return; }
  $('policeStatus').textContent = res.ok ? `导入成功：${res.path}` : `导入失败：${res.error}`;
  await refreshPolice();
});

window.api.onInstallProgress((p) => {
  $('env').innerHTML = `<span class="hint">首次启动：正在准备 ${p.label}（${p.status}）…</span>`;
});

boot().then(refreshPolice);
