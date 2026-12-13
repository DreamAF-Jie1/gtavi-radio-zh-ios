'use strict';

// 字幕叠加层：拖动移动、滚轮缩放、按配置定位
const caption = document.getElementById('caption');
let cfg = {
  enabled: true,
  x: 0.5,
  y: 0.82,
  scale: 1.0,
  fontSize: 44,
  color: '#ffd24d',
  locked: false,
};

let dragging = false;
let dragStart = null;

function render() {
  caption.textContent = caption.dataset.text || '';
  caption.style.left = `${cfg.x * 100}%`;
  caption.style.top = `${cfg.y * 100}%`;
  caption.style.fontSize = `${cfg.fontSize * cfg.scale}px`;
  caption.style.color = cfg.color;
  caption.style.display = cfg.enabled ? 'block' : 'none';
  document.body.classList.toggle('unlocked', !cfg.locked);
  caption.classList.toggle('editing', !cfg.locked);
}

function onSubtitle(ev) {
  const name = ev.lib === 2 ? '本地人' : (ev.lib === 1 ? '音乐' : '电台');
  caption.dataset.text = `${name}：${ev.text}`;
  render();
}

caption.addEventListener('pointerdown', (e) => {
  if (cfg.locked) return;
  dragging = true;
  dragStart = { x: e.clientX, y: e.clientY, ox: cfg.x, oy: cfg.y };
  caption.classList.add('dragging');
  caption.setPointerCapture(e.pointerId);
});

caption.addEventListener('pointermove', (e) => {
  if (!dragging || !dragStart) return;
  const dx = (e.clientX - dragStart.x) / window.innerWidth;
  const dy = (e.clientY - dragStart.y) / window.innerHeight;
  cfg.x = Math.min(0.98, Math.max(0.02, dragStart.ox + dx));
  cfg.y = Math.min(0.98, Math.max(0.02, dragStart.oy + dy));
  render();
});

caption.addEventListener('pointerup', (e) => {
  if (!dragging) return;
  dragging = false;
  caption.classList.remove('dragging');
  try { caption.releasePointerCapture(e.pointerId); } catch {}
  window.api?.setOverlayPosition?.({ x: cfg.x, y: cfg.y });
});

caption.addEventListener('wheel', (e) => {
  if (cfg.locked) return;
  e.preventDefault();
  const step = e.deltaY > 0 ? -0.06 : 0.06;
  cfg.scale = Math.min(2.5, Math.max(0.5, cfg.scale + step));
  render();
  window.api?.setOverlayPosition?.({ scale: cfg.scale });
}, { passive: false });

window.api?.onOverlayConfig?.((c) => {
  cfg = { ...cfg, ...c };
  render();
});

render();
