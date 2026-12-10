/* ZIRØ custom crosshair (ported from fh_ui's React version to plain JS).
   Lua side: main/crosshair.lua. Styles: assets/css/crosshair.css.
   Code format: "0;c;62E0FF;h;1;ho;60;..." = version ; key ; value ; key ; value ...
   Unknown keys are ignored, missing keys fall back to defaults and every value is clamped,
   so a bad or tampered code can never break the crosshair. */
(function () {
  'use strict';

  const CODE_VERSION = '0';

  const FIELDS = {
    color:            { key: 'c',  type: 'color', def: '62E0FF' },
    outline:          { key: 'h',  type: 'bool', def: 1 },
    outlineOpacity:   { key: 'ho', type: 'int', min: 0, max: 100, def: 60, label: 'Opacity' },
    outlineThickness: { key: 'ht', type: 'int', min: 1, max: 6,   def: 1,  label: 'Thickness' },
    dot:              { key: 'd',  type: 'bool', def: 0 },
    dotOpacity:       { key: 'do', type: 'int', min: 0, max: 100, def: 100, label: 'Opacity' },
    dotSize:          { key: 'dt', type: 'int', min: 1, max: 12,  def: 2,   label: 'Size' },
    inner:            { key: 'i',  type: 'bool', def: 1 },
    innerOpacity:     { key: 'io', type: 'int', min: 0, max: 100, def: 100, label: 'Opacity' },
    innerLength:      { key: 'il', type: 'int', min: 0, max: 30,  def: 6,   label: 'Length' },
    innerThickness:   { key: 'it', type: 'int', min: 1, max: 10,  def: 2,   label: 'Thickness' },
    innerGap:         { key: 'ig', type: 'int', min: 0, max: 30,  def: 3,   label: 'Gap' },
    outer:            { key: 'u',  type: 'bool', def: 1 },
    outerOpacity:     { key: 'uo', type: 'int', min: 0, max: 100, def: 50,  label: 'Opacity' },
    outerLength:      { key: 'ul', type: 'int', min: 0, max: 30,  def: 2,   label: 'Length' },
    outerThickness:   { key: 'ut', type: 'int', min: 1, max: 10,  def: 2,   label: 'Thickness' },
    outerGap:         { key: 'ug', type: 'int', min: 0, max: 50,  def: 10,  label: 'Gap' },
  };
  const FIELD_IDS = Object.keys(FIELDS);

  const SECTIONS = [
    { title: 'Outlines',    toggle: 'outline', fields: ['outlineOpacity', 'outlineThickness'] },
    { title: 'Center dot',  toggle: 'dot',     fields: ['dotOpacity', 'dotSize'] },
    { title: 'Inner lines', toggle: 'inner',   fields: ['innerOpacity', 'innerLength', 'innerThickness', 'innerGap'] },
    { title: 'Outer lines', toggle: 'outer',   fields: ['outerOpacity', 'outerLength', 'outerThickness', 'outerGap'] },
  ];

  const SWATCHES = ['62E0FF', 'FFFFFF', '7AF5A0', 'F5C46A', 'F56969', 'FF66E0'];

  const PRESETS = {
    'Classic': {},
    'Dot only': { color: 'FFFFFF', dot: 1, dotSize: 3, inner: 0, outer: 0 },
    'Plus': { color: 'F5C46A', innerLength: 8, innerGap: 0, outer: 0 },
    'Tight': { color: '62E0FF', innerLength: 4, innerGap: 2, innerThickness: 1, outer: 0, dot: 1, dotSize: 1 },
  };

  const MODES = [
    { id: 'always', label: 'Armed' },
    { id: 'aim', label: 'Aiming' },
    { id: 'on', label: 'Always' },
  ];

  const PREVIEW_BACKGROUNDS = ['#101518', '#d8dbe0', '#4a7a3c', '#c9b37c'];

  /* ---------------- model ---------------- */

  const clamp = (n, lo, hi) => Math.min(hi, Math.max(lo, n));

  function defaults() {
    const cfg = {};
    for (const id of FIELD_IDS) cfg[id] = FIELDS[id].def;
    return cfg;
  }

  function normalize(input) {
    const cfg = defaults();
    for (const id of FIELD_IDS) {
      const f = FIELDS[id];
      const v = input ? input[id] : undefined;
      if (v === undefined) continue;
      if (f.type === 'color') {
        if (typeof v === 'string' && /^[0-9a-f]{6}$/i.test(v)) cfg[id] = v.toUpperCase();
      } else if (f.type === 'bool') {
        cfg[id] = Number(v) ? 1 : 0;
      } else {
        const n = Math.round(Number(v));
        if (Number.isFinite(n)) cfg[id] = clamp(n, f.min, f.max);
      }
    }
    return cfg;
  }

  function encode(cfg) {
    const parts = [CODE_VERSION];
    for (const id of FIELD_IDS) parts.push(FIELDS[id].key, cfg[id]);
    return parts.join(';');
  }

  function decode(code) {
    if (typeof code !== 'string') return null;
    const parts = code.trim().replace(/^#/, '').split(';');
    if (parts[0] !== CODE_VERSION || parts.length < 3) return null;
    const byKey = {};
    for (const id of FIELD_IDS) byKey[FIELDS[id].key] = id;
    const raw = {};
    let recognised = 0;
    for (let i = 1; i + 1 < parts.length; i += 2) {
      const id = byKey[parts[i]];
      if (!id) continue;
      raw[id] = parts[i + 1];
      recognised++;
    }
    return recognised ? normalize(raw) : null;
  }

  /* ---------------- renderer (overlay and preview) ---------------- */

  function drawCrosshair(ctx, cfg, cx, cy, scale) {
    const px = (v) => Math.max(1, Math.round(v * scale));
    const r = parseInt(cfg.color.slice(0, 2), 16);
    const g = parseInt(cfg.color.slice(2, 4), 16);
    const b = parseInt(cfg.color.slice(4, 6), 16);
    const shapes = [];

    const addLines = (length, thickness, gap, opacity) => {
      const L = Math.round(length * scale);
      if (L <= 0 || opacity <= 0) return;
      const T = px(thickness);
      const G = Math.round(gap * scale);
      const half = Math.floor(T / 2);
      shapes.push(
        { x: cx + G, y: cy - half, w: L, h: T, a: opacity },
        { x: cx - G - L, y: cy - half, w: L, h: T, a: opacity },
        { x: cx - half, y: cy - G - L, w: T, h: L, a: opacity },
        { x: cx - half, y: cy + G, w: T, h: L, a: opacity },
      );
    };

    if (cfg.outer) addLines(cfg.outerLength, cfg.outerThickness, cfg.outerGap, cfg.outerOpacity / 100);
    if (cfg.inner) addLines(cfg.innerLength, cfg.innerThickness, cfg.innerGap, cfg.innerOpacity / 100);
    if (cfg.dot && cfg.dotOpacity > 0) {
      const D = px(cfg.dotSize);
      const half = Math.floor(D / 2);
      shapes.push({ x: cx - half, y: cy - half, w: D, h: D, a: cfg.dotOpacity / 100 });
    }

    // outlines first, so a neighbouring line's outline never covers a fill
    if (cfg.outline && cfg.outlineOpacity > 0) {
      const o = px(cfg.outlineThickness);
      ctx.fillStyle = `rgba(0, 0, 0, ${cfg.outlineOpacity / 100})`;
      for (const s of shapes) ctx.fillRect(s.x - o, s.y - o, s.w + o * 2, s.h + o * 2);
    }
    for (const s of shapes) {
      ctx.fillStyle = `rgba(${r}, ${g}, ${b}, ${s.a})`;
      ctx.fillRect(s.x, s.y, s.w, s.h);
    }
  }

  /* ---------------- NUI ---------------- */

  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'zro-hud';
  const post = (event, data) =>
    fetch(`https://${resource}/${event}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data || {}),
    }).catch(() => {});
  const notify = (message, type) => post('crosshair:notify', { message, type: type || 'inform' });

  /* ---------------- state ---------------- */

  const state = { cfg: defaults(), enabled: true, mode: 'always', visible: false, open: false, profiles: [], maxProfiles: 10 };
  let saveTimer = 0;

  function saveNow() {
    clearTimeout(saveTimer);
    post('crosshair:save', { code: encode(state.cfg), enabled: state.enabled, mode: state.mode });
  }

  // update; sliders save once they settle, everything else right away
  function apply(patch, immediate, persist) {
    Object.assign(state, patch);
    renderAll();
    if (persist === false) return;
    if (immediate) saveNow();
    else {
      clearTimeout(saveTimer);
      saveTimer = setTimeout(saveNow, 400);
    }
  }

  const setValue = (id, value) => apply({ cfg: normalize(Object.assign({}, state.cfg, { [id]: value })) });
  const applyConfig = (cfg) => apply({ cfg }, true);

  function importCode(code, quiet) {
    const parsed = decode(code);
    if (!parsed) { notify('That crosshair code is not valid.', 'error'); return false; }
    applyConfig(parsed);
    if (!quiet) notify('Crosshair imported.', 'success');
    return true;
  }

  const copyCode = () => post('crosshair:copy', { text: encode(state.cfg) });

  function pushProfiles(next) {
    state.profiles = next;
    post('crosshair:profiles', { profiles: next });
    renderProfiles();
  }

  function saveProfile(rawName) {
    const name = String(rawName || '').trim().slice(0, 24);
    if (!name) return notify('Give the crosshair a name first.', 'error');
    const code = encode(state.cfg);
    const i = state.profiles.findIndex((p) => p.name.toLowerCase() === name.toLowerCase());
    if (i >= 0) pushProfiles(state.profiles.map((p, n) => (n === i ? { name, code } : p)));
    else if (state.profiles.length >= state.maxProfiles) return notify(`You can save up to ${state.maxProfiles} crosshairs. Delete one first.`, 'error');
    else pushProfiles(state.profiles.concat([{ name, code }]));
    notify(`Saved "${name}".`, 'success');
  }

  function closeEditor() {
    saveNow();
    post('crosshair:close');
  }

  /* ---------------- overlay ---------------- */

  const overlay = document.createElement('canvas');
  overlay.className = 'zx-overlay';
  overlay.setAttribute('aria-hidden', 'true');

  function drawOverlay() {
    overlay.width = window.innerWidth; // also clears it
    overlay.height = window.innerHeight;
    const ctx = overlay.getContext('2d');
    if (!ctx || !state.visible) return;
    drawCrosshair(ctx, state.cfg, Math.floor(overlay.width / 2), Math.floor(overlay.height / 2), Math.max(1, window.innerHeight / 1080));
  }
  window.addEventListener('resize', drawOverlay);

  /* ---------------- editor ---------------- */

  const el = (tag, cls, text) => {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
  };

  // a rounded diamond that lights up when on (the radial's key style)
  function toggle(label, getOn, onChange) {
    const btn = el('button', 'zx-toggle');
    btn.type = 'button';
    btn.setAttribute('aria-label', label);
    btn.appendChild(el('span', 'zx-toggle-gem'));
    btn.addEventListener('click', () => onChange(!getOn()));
    btn.sync = () => btn.classList.toggle('is-on', !!getOn());
    return btn;
  }

  const panel = el('aside', 'zx');
  panel.setAttribute('aria-label', 'Crosshair editor');
  const syncers = [];

  // header
  const head = el('header', 'zx-head');
  const title = el('div', 'zx-title');
  title.appendChild(el('span', 'zx-mark'));
  title.appendChild(el('span', null, 'Crosshair'));
  const closeBtn = el('button', 'zx-btn zx-close', 'Close');
  closeBtn.type = 'button';
  closeBtn.addEventListener('click', closeEditor);
  head.append(title, closeBtn);

  const scroll = el('div', 'zx-scroll');

  // preview with the radial's turning rings
  const previewWrap = el('div', 'zx-preview');
  const preview = el('canvas');
  preview.width = 480;
  preview.height = 300;
  let previewBg = 0;
  preview.title = 'Click to change the background';
  preview.addEventListener('click', () => { previewBg = (previewBg + 1) % PREVIEW_BACKGROUNDS.length; drawPreview(); });
  previewWrap.innerHTML =
    '<svg class="zx-rings" viewBox="-50 -50 100 100" aria-hidden="true">' +
    '<circle class="zx-ticks" r="40"/><circle class="zx-arcs" r="44"/><circle class="zx-arcs zx-arcs-2" r="44"/></svg>';
  previewWrap.prepend(preview);
  previewWrap.appendChild(el('span', 'zx-preview-hint', 'Click to change background'));

  function drawPreview() {
    const ctx = preview.getContext('2d');
    ctx.fillStyle = PREVIEW_BACKGROUNDS[previewBg];
    ctx.fillRect(0, 0, preview.width, preview.height);
    drawCrosshair(ctx, state.cfg, preview.width / 2, preview.height / 2, 6);
  }

  function card(titleText, toggleId) {
    const box = el('section', 'zx-card');
    if (titleText) {
      const h = el('div', 'zx-card-head');
      h.appendChild(el('h2', 'zx-h2', titleText));
      if (toggleId) {
        const t = toggle(`Enable ${titleText.toLowerCase()}`, () => state.cfg[toggleId], (v) => setValue(toggleId, v ? 1 : 0));
        syncers.push(() => { t.sync(); box.classList.toggle('is-off', !state.cfg[toggleId]); });
        h.appendChild(t);
      }
      box.appendChild(h);
    }
    return box;
  }

  // enable + mode
  const general = card();
  const enableRow = el('div', 'zx-row');
  enableRow.appendChild(el('span', null, 'Custom crosshair'));
  const enableToggle = toggle('Enable custom crosshair', () => state.enabled, (v) => apply({ enabled: v }, true));
  syncers.push(enableToggle.sync);
  enableRow.appendChild(enableToggle);
  const modeRow = el('div', 'zx-row');
  modeRow.appendChild(el('span', null, 'Show'));
  const seg = el('div', 'zx-seg');
  for (const m of MODES) {
    const b = el('button', 'zx-btn', m.label);
    b.type = 'button';
    b.addEventListener('click', () => apply({ mode: m.id }, true));
    syncers.push(() => b.classList.toggle('is-active', state.mode === m.id));
    seg.appendChild(b);
  }
  modeRow.appendChild(seg);
  general.append(enableRow, modeRow);

  // colour
  const colourCard = card('Color');
  const colourRow = el('div', 'zx-row zx-colour-row');
  const picker = el('input', 'zx-picker');
  picker.type = 'color';
  picker.addEventListener('input', () => setValue('color', picker.value.slice(1)));
  const hexWrap = el('div', 'zx-hex');
  hexWrap.appendChild(el('span', null, '#'));
  const hex = el('input', 'zx-input');
  hex.maxLength = 6;
  hex.spellcheck = false;
  hex.addEventListener('input', () => {
    const v = hex.value.replace('#', '');
    if (/^[0-9a-f]{6}$/i.test(v)) setValue('color', v);
  });
  hex.addEventListener('blur', () => { hex.value = state.cfg.color; });
  hexWrap.appendChild(hex);
  const swatches = el('div', 'zx-swatches');
  for (const s of SWATCHES) {
    const b = el('button', 'zx-swatch');
    b.type = 'button';
    b.title = `#${s}`;
    b.style.setProperty('--sw', `#${s}`);
    b.addEventListener('click', () => setValue('color', s));
    syncers.push(() => b.classList.toggle('is-active', state.cfg.color === s));
    swatches.appendChild(b);
  }
  colourRow.append(picker, hexWrap);
  colourCard.append(colourRow, swatches);
  syncers.push(() => {
    picker.value = `#${state.cfg.color.toLowerCase()}`;
    if (document.activeElement !== hex) hex.value = state.cfg.color;
    panel.style.setProperty('--xc', `#${state.cfg.color}`);
  });

  // line sections
  const sectionCards = SECTIONS.map((section) => {
    const box = card(section.title, section.toggle);
    const fields = el('div', 'zx-fields');
    for (const id of section.fields) {
      const f = FIELDS[id];
      const row = el('label', 'zx-row zx-field');
      row.appendChild(el('span', null, f.label));
      const range = el('input', 'zx-range');
      range.type = 'range';
      range.min = f.min;
      range.max = f.max;
      range.step = 1;
      range.addEventListener('input', () => setValue(id, Number(range.value)));
      const val = el('span', 'zx-val');
      syncers.push(() => {
        range.value = state.cfg[id];
        range.style.setProperty('--fill', `${((state.cfg[id] - f.min) / (f.max - f.min)) * 100}%`);
        val.textContent = state.cfg[id];
      });
      row.append(range, val);
      fields.appendChild(row);
    }
    box.appendChild(fields);
    return box;
  });

  // share
  const shareCard = card('Share');
  const codeInput = el('input', 'zx-input zx-code');
  codeInput.placeholder = 'Paste a crosshair code here';
  codeInput.spellcheck = false;
  syncers.push(() => { if (document.activeElement !== codeInput) codeInput.value = encode(state.cfg); });
  const shareBtns = el('div', 'zx-btns');
  const copyBtn = el('button', 'zx-btn', 'Copy code');
  copyBtn.type = 'button';
  copyBtn.addEventListener('click', copyCode);
  const importBtn = el('button', 'zx-btn is-active', 'Import code');
  importBtn.type = 'button';
  importBtn.addEventListener('click', () => importCode(codeInput.value));
  shareBtns.append(copyBtn, importBtn);
  shareCard.append(codeInput, shareBtns);

  // saved
  const savedCard = card('Saved crosshairs');
  const saveRow = el('div', 'zx-save-row');
  const nameInput = el('input', 'zx-input');
  nameInput.maxLength = 24;
  nameInput.placeholder = 'Name';
  const saveBtn = el('button', 'zx-btn', 'Save');
  saveBtn.type = 'button';
  saveBtn.addEventListener('click', () => { saveProfile(nameInput.value); nameInput.value = ''; });
  saveRow.append(nameInput, saveBtn);
  const list = el('ul', 'zx-profiles');
  savedCard.append(saveRow, list);

  function renderProfiles() {
    list.innerHTML = '';
    if (!state.profiles.length) { list.appendChild(el('li', 'zx-empty', 'Nothing saved yet.')); return; }
    state.profiles.forEach((p, i) => {
      const li = el('li');
      const name = el('span', 'zx-name', p.name);
      name.title = p.name;
      const use = el('button', 'zx-btn zx-small', 'Use');
      use.type = 'button';
      use.addEventListener('click', () => { const parsed = decode(p.code); if (parsed) applyConfig(parsed); });
      const del = el('button', 'zx-btn zx-small zx-danger', 'Delete');
      del.type = 'button';
      del.addEventListener('click', () => pushProfiles(state.profiles.filter((_, n) => n !== i)));
      li.append(name, use, del);
      list.appendChild(li);
    });
  }

  // presets
  const presetCard = card('Presets');
  const presetBtns = el('div', 'zx-btns zx-wrap');
  for (const [label, overrides] of Object.entries(PRESETS)) {
    const b = el('button', 'zx-btn', label);
    b.type = 'button';
    b.addEventListener('click', () => applyConfig(normalize(Object.assign(defaults(), overrides))));
    presetBtns.appendChild(b);
  }
  presetCard.appendChild(presetBtns);

  scroll.append(previewWrap, general, colourCard, ...sectionCards, shareCard, savedCard, presetCard);

  const foot = el('footer', 'zx-foot');
  const resetBtn = el('button', 'zx-btn', 'Reset to default');
  resetBtn.type = 'button';
  resetBtn.addEventListener('click', () => applyConfig(defaults()));
  foot.appendChild(resetBtn);

  panel.append(head, scroll, foot);

  function renderAll() {
    for (const sync of syncers) sync();
    panel.classList.toggle('is-open', state.open);
    drawPreview();
    drawOverlay();
  }

  document.addEventListener('keydown', (e) => {
    if (state.open && e.key === 'Escape') closeEditor();
  });

  /* ---------------- from Lua ---------------- */

  window.addEventListener('message', (event) => {
    const msg = event.data;
    if (!msg || typeof msg.action !== 'string' || msg.action.indexOf('crosshair:') !== 0) return;
    const d = msg.data;
    switch (msg.action) {
      case 'crosshair:init':
        state.cfg = decode(d && d.code) || defaults();
        state.enabled = !d || d.enabled !== false;
        state.mode = d && ['always', 'aim', 'on'].includes(d.mode) ? d.mode : 'always';
        state.maxProfiles = Number(d && d.maxProfiles) || 10;
        state.profiles = Array.isArray(d && d.profiles) ? d.profiles.filter((p) => p && typeof p.name === 'string' && decode(p.code)) : [];
        renderProfiles();
        renderAll();
        break;
      case 'crosshair:editor':
        state.open = !!d;
        if (!d) saveNow();
        renderAll();
        break;
      case 'crosshair:visible':
        state.visible = !!d;
        drawOverlay();
        break;
      case 'crosshair:setEnabled':
        apply({ enabled: !!d }, false, false); // Lua already saved it
        break;
      case 'crosshair:import':
        importCode(String(d || ''));
        break;
      case 'crosshair:reset':
        applyConfig(defaults());
        break;
      case 'crosshair:export':
        copyCode();
        break;
    }
  });

  function mount() {
    document.body.append(overlay, panel);
    renderProfiles();
    renderAll();
    post('crosshair:ready');
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', mount);
  else mount();

  // browser testing: window.zroCrosshair.open()
  window.zroCrosshair = {
    open: () => { state.open = true; state.visible = true; renderAll(); },
    close: () => { state.open = false; renderAll(); },
  };
})();
