'use strict';

// ── Stato globale ────────────────────────────────────────────
const state = {
  vehicle:      null,
  plate:        '',
  originalData: null,
  currentData:  null,
  activeCat:    null,
  totalCost:    0,
  ownerSource:  null,
};

// ── Prezzi (specchio di Config.TuningPrices) ─────────────────
const PRICES = {
  color:       500,
  color2:      300,
  wheels:      1500,
  pearlescent: 800,
  neon:        600,
  turbo:       3500,
  xenon:       800,
  tint:        300,
  plate_style: 200,
  plate_text:  100,
  mod_base:    400,
};

// ── 160 colori GTA V (index, name, hex) ──────────────────────
const GTA_COLORS = [
  {index:0,  name:'Nero',           hex:'#0a0a0a'},
  {index:1,  name:'Nero Carb.',     hex:'#111111'},
  {index:2,  name:'Nero Notte',     hex:'#161616'},
  {index:3,  name:'Grigio Antracite',hex:'#282828'},
  {index:4,  name:'Grigio Scuro',   hex:'#3c3c3c'},
  {index:5,  name:'Grigio Grafite', hex:'#505050'},
  {index:6,  name:'Grigio Chiaro',  hex:'#808080'},
  {index:7,  name:'Argento',        hex:'#c0c0c0'},
  {index:8,  name:'Argento Lucido', hex:'#d0d0d0'},
  {index:9,  name:'Bianco',         hex:'#f0f0f0'},
  {index:10, name:'Bianco Perla',   hex:'#f8f8f0'},
  {index:11, name:'Crema',          hex:'#f5f0dc'},
  {index:12, name:'Rosso Scuro',    hex:'#5a0000'},
  {index:13, name:'Rosso',          hex:'#aa0000'},
  {index:14, name:'Rosso Vivo',     hex:'#cc0000'},
  {index:15, name:'Rosso Ferrari',  hex:'#e00000'},
  {index:16, name:'Rosso Luminoso', hex:'#ff0000'},
  {index:17, name:'Rosso Garage',   hex:'#c0392b'},
  {index:18, name:'Rosso Toro',     hex:'#a93226'},
  {index:19, name:'Arancio Scuro',  hex:'#7d3c00'},
  {index:20, name:'Arancio',        hex:'#d35400'},
  {index:21, name:'Arancio Vivo',   hex:'#e67e22'},
  {index:22, name:'Arancio Chiaro', hex:'#f39c12'},
  {index:23, name:'Oro Scuro',      hex:'#9a7d0a'},
  {index:24, name:'Oro',            hex:'#d4ac0d'},
  {index:25, name:'Oro Chiaro',     hex:'#f4d03f'},
  {index:26, name:'Giallo Scuro',   hex:'#9b870c'},
  {index:27, name:'Giallo',         hex:'#d4b400'},
  {index:28, name:'Giallo Vivo',    hex:'#f1c40f'},
  {index:29, name:'Giallo Lime',    hex:'#c8d000'},
  {index:30, name:'Verde Lime',     hex:'#a9c900'},
  {index:31, name:'Verde Oliva',    hex:'#4a6000'},
  {index:32, name:'Verde Militare', hex:'#3a5a00'},
  {index:33, name:'Verde Scuro',    hex:'#006000'},
  {index:34, name:'Verde',          hex:'#008000'},
  {index:35, name:'Verde Vivo',     hex:'#00a000'},
  {index:36, name:'Verde Mela',     hex:'#4cbb17'},
  {index:37, name:'Verde Chiaro',   hex:'#7dce00'},
  {index:38, name:'Verde Neon',     hex:'#39ff14'},
  {index:39, name:'Verde Foresta',  hex:'#006400'},
  {index:40, name:'Verde Acqua',    hex:'#008080'},
  {index:41, name:'Verde Smeraldo', hex:'#009b77'},
  {index:42, name:'Turchese',       hex:'#00b5ad'},
  {index:43, name:'Ciano Scuro',    hex:'#006080'},
  {index:44, name:'Ciano',          hex:'#00aacc'},
  {index:45, name:'Azzurro',        hex:'#00bfff'},
  {index:46, name:'Azzurro Cielo',  hex:'#87ceeb'},
  {index:47, name:'Blu Scuro',      hex:'#00004a'},
  {index:48, name:'Blu Navy',       hex:'#000080'},
  {index:49, name:'Blu Medio',      hex:'#0000b0'},
  {index:50, name:'Blu',            hex:'#0000cc'},
  {index:51, name:'Blu Elettrico',  hex:'#0000ff'},
  {index:52, name:'Blu Acciaio',    hex:'#1c4c8c'},
  {index:53, name:'Blu Reale',      hex:'#2060b0'},
  {index:54, name:'Blu Cielo',      hex:'#5090d0'},
  {index:55, name:'Blu Ghiaccio',   hex:'#90c0e8'},
  {index:56, name:'Blu Notte',      hex:'#00003a'},
  {index:57, name:'Blu Cobalto',    hex:'#003399'},
  {index:58, name:'Blu Zaffiro',    hex:'#082567'},
  {index:59, name:'Blu Neon',       hex:'#4040ff'},
  {index:60, name:'Viola Scuro',    hex:'#2a0040'},
  {index:61, name:'Viola',          hex:'#5a0080'},
  {index:62, name:'Viola Vivo',     hex:'#8b00cc'},
  {index:63, name:'Viola Chiaro',   hex:'#aa00ff'},
  {index:64, name:'Malva',          hex:'#c060e0'},
  {index:65, name:'Lavanda',        hex:'#b57bee'},
  {index:66, name:'Viola Rosa',     hex:'#d080f0'},
  {index:67, name:'Orchidea',       hex:'#da70d6'},
  {index:68, name:'Fucsia',         hex:'#ff00ff'},
  {index:69, name:'Magenta',        hex:'#cc00aa'},
  {index:70, name:'Rosa Scuro',     hex:'#aa0060'},
  {index:71, name:'Rosa',           hex:'#dd4488'},
  {index:72, name:'Rosa Chiaro',    hex:'#ffb6c1'},
  {index:73, name:'Rosa Baby',      hex:'#ffc0cb'},
  {index:74, name:'Corallo',        hex:'#ff6b6b'},
  {index:75, name:'Salmone',        hex:'#fa8072'},
  {index:76, name:'Rosso Corallo',  hex:'#e05050'},
  {index:77, name:'Brunello',       hex:'#5c2000'},
  {index:78, name:'Marrone',        hex:'#7b3f00'},
  {index:79, name:'Marrone Medio',  hex:'#a0522d'},
  {index:80, name:'Mogano',         hex:'#c04000'},
  {index:81, name:'Bronzo',         hex:'#cd7f32'},
  {index:82, name:'Ocra',           hex:'#cc7700'},
  {index:83, name:'Sabbia',         hex:'#c2a26a'},
  {index:84, name:'Beige',          hex:'#d4b896'},
  {index:85, name:'Bianco Sabbia',  hex:'#e8d5b7'},
  {index:86, name:'Bianco Osso',    hex:'#f0ead6'},
  {index:87, name:'Avorio',         hex:'#fffff0'},
  {index:88, name:'Crema Chiara',   hex:'#fffdd0'},
  {index:89, name:'Giallo Chiaro',  hex:'#fffacd'},
  {index:90, name:'Oro Pallido',    hex:'#eee8aa'},
  {index:91, name:'Verde Pallido',  hex:'#e0eecc'},
  {index:92, name:'Azzurro Pallido',hex:'#d0e8ff'},
  {index:93, name:'Lilla Pallido',  hex:'#e8d0f0'},
  {index:94, name:'Rosa Pallido',   hex:'#ffe0ec'},
  {index:95, name:'Pesca',          hex:'#ffdab9'},
  {index:96, name:'Grigio Acciaio', hex:'#708090'},
  {index:97, name:'Grigio Ferro',   hex:'#607070'},
  {index:98, name:'Grigio Ardesia', hex:'#8899a6'},
  {index:99, name:'Grigio Fumo',    hex:'#a0b0b8'},
  {index:100,name:'Grigio Platino', hex:'#c8d0d8'},
  {index:101,name:'Bianco Ghiaccio',hex:'#e8f0f0'},
  {index:102,name:'Nero Opaco',     hex:'#111315'},
  {index:103,name:'Grigio Opaco',   hex:'#3a3a3c'},
  {index:104,name:'Argento Opaco',  hex:'#8a8a8c'},
  {index:105,name:'Bianco Opaco',   hex:'#e8e8ea'},
  {index:106,name:'Rosso Opaco',    hex:'#a82020'},
  {index:107,name:'Arancio Opaco',  hex:'#c05a00'},
  {index:108,name:'Giallo Opaco',   hex:'#b8a000'},
  {index:109,name:'Verde Opaco',    hex:'#3a7a00'},
  {index:110,name:'Blu Opaco',      hex:'#1a3a7a'},
  {index:111,name:'Viola Opaco',    hex:'#5a1a7a'},
  {index:112,name:'Rosa Opaco',     hex:'#b05070'},
  {index:113,name:'Marrone Opaco',  hex:'#7a4020'},
  {index:114,name:'Oro Opaco',      hex:'#9a8020'},
  {index:115,name:'Verde Militare Op.',hex:'#3a4a20'},
  {index:116,name:'Chrome',         hex:'#d8e0e8'},
  {index:117,name:'Cromato Dorato', hex:'#d8d000'},
  {index:118,name:'Cromato Rosso',  hex:'#e04040'},
  {index:119,name:'Cromato Verde',  hex:'#40d040'},
  {index:120,name:'Cromato Blu',    hex:'#4040e0'},
  {index:121,name:'Cromato Rosa',   hex:'#e040a0'},
  {index:122,name:'Cromato Viola',  hex:'#a040e0'},
  {index:123,name:'Cromato Arancio',hex:'#e08000'},
  {index:124,name:'Cromato Ciano',  hex:'#00d0e0'},
  {index:125,name:'Cromato Lime',   hex:'#a0e000'},
  {index:126,name:'Metall. Antracite',hex:'#202428'},
  {index:127,name:'Metall. Nero',   hex:'#1a1c20'},
  {index:128,name:'Metall. Grigio', hex:'#484c50'},
  {index:129,name:'Metall. Argento',hex:'#90989e'},
  {index:130,name:'Metall. Bianco', hex:'#d8dce0'},
  {index:131,name:'Metall. Rosso',  hex:'#9a1818'},
  {index:132,name:'Metall. Arancio',hex:'#b04800'},
  {index:133,name:'Metall. Giallo', hex:'#a08800'},
  {index:134,name:'Metall. Verde',  hex:'#286000'},
  {index:135,name:'Metall. Blu',    hex:'#102868'},
  {index:136,name:'Metall. Viola',  hex:'#3a1060'},
  {index:137,name:'Metall. Oro',    hex:'#907800'},
  {index:138,name:'Metall. Bronzo', hex:'#804820'},
  {index:139,name:'Metall. Verde Sc.',hex:'#1a3a18'},
  {index:140,name:'Metall. Turchese',hex:'#006858'},
  {index:141,name:'Spec. Bianco',   hex:'#f4f4f0'},
  {index:142,name:'Spec. Rosso',    hex:'#d00000'},
  {index:143,name:'Spec. Blu',      hex:'#0028a0'},
  {index:144,name:'Spec. Verde',    hex:'#007800'},
  {index:145,name:'Spec. Giallo',   hex:'#e0c000'},
  {index:146,name:'Spec. Arancio',  hex:'#d05800'},
  {index:147,name:'Spec. Viola',    hex:'#700090'},
  {index:148,name:'Spec. Ciano',    hex:'#00a0b8'},
  {index:149,name:'Spec. Oro',      hex:'#b89000'},
  {index:150,name:'Spec. Corallo',  hex:'#d04060'},
  {index:151,name:'Rally Rosso',    hex:'#c00000'},
  {index:152,name:'Rally Bianco',   hex:'#e8e8e8'},
  {index:153,name:'Rally Nero',     hex:'#181818'},
  {index:154,name:'Rally Blu',      hex:'#0030c0'},
  {index:155,name:'Rally Giallo',   hex:'#d8b800'},
  {index:156,name:'Rally Verde',    hex:'#006a00'},
  {index:157,name:'Rally Arancio',  hex:'#c85800'},
  {index:158,name:'Rally Viola',    hex:'#680088'},
  {index:159,name:'Personalizzato', hex:'#39ff14'},
];

// ── Nomi tipi cerchio ─────────────────────────────────────────
const WHEEL_TYPES = [
  'Sport','Muscle','Lowrider','SUV','Offroad',
  'Tuner','Bike','High End','Benny\'s','Open Wheel',
];

// ── Nomi tinte finestrino ─────────────────────────────────────
const TINT_NAMES = ['Nessuna','Scuro','Verde','Riflettente','Nero Fumé','Limo','Vip'];
const TINT_ALPHAS = [1.0, 0.6, 0.5, 0.45, 0.3, 0.15, 0.08];

// ── Stili targa ───────────────────────────────────────────────
const PLATE_STYLES = [
  'Standard Blu/Bianco','Secondario Blu/Bianco',
  'Giallo/Nero','Giallo/Nero Ant.','Nord Yankton',
  'Personalizzato'
];

// ── Presets colore neon ───────────────────────────────────────
const NEON_PRESETS = [
  {r:57,  g:255, b:20 },
  {r:0,   g:200, b:255},
  {r:255, g:0,   b:255},
  {r:255, g:50,  b:0  },
  {r:255, g:220, b:0  },
  {r:255, g:255, b:255},
];

// ── Gruppi sidebar ────────────────────────────────────────────
const SIDEBAR_GROUPS = [
  {
    label: 'Carrozzeria',
    cats: [
      {id:'color_primary',   label:'Colore Primario'},
      {id:'color_secondary', label:'Colore Secondario'},
      {id:'color_pearls',    label:'Perlato'},
    ],
  },
  {
    label: 'Performance',
    cats: [
      {id:'toggle_turbo',   label:'Turbo'},
    ],
  },
  {
    label: 'Cerchi & Gomme',
    cats: [
      {id:'wheels',         label:'Cerchi'},
    ],
  },
  {
    label: 'Vetri & Luci',
    cats: [
      {id:'tint',           label:'Tinta Finestrini'},
      {id:'toggle_xenon',   label:'Fari Xenon'},
      {id:'neon',           label:'Neon Underglow'},
      {id:'neon_color',     label:'Colore Neon'},
    ],
  },
  {
    label: 'Targa',
    cats: [
      {id:'plate_style',    label:'Stile Targa'},
      {id:'plate_text',     label:'Testo Targa'},
    ],
  },
];

// ── Utility ───────────────────────────────────────────────────
function $(id) { return document.getElementById(id); }

function deepCopy(obj) { return JSON.parse(JSON.stringify(obj)); }

function hexToRgb(hex) {
  const r = parseInt(hex.slice(1,3),16);
  const g = parseInt(hex.slice(3,5),16);
  const b = parseInt(hex.slice(5,7),16);
  return {r,g,b};
}

function rgbToHex(r,g,b) {
  return '#' + [r,g,b].map(v => v.toString(16).padStart(2,'0')).join('');
}

async function postPreview(action, params) {
  try {
    await fetch(`https://at-mechanic/${action}`, {
      method: 'POST',
      headers: {'Content-Type':'application/json'},
      body: JSON.stringify(params),
    });
  } catch(_) {}
  updateCost(action, params);
}

// ── Calcolo costo cumulativo ──────────────────────────────────
const appliedChanges = {};

function updateCost(action, params) {
  const key = action + JSON.stringify(params);

  let cost = 0;
  if (action === 'previewColor')       cost = PRICES.color;
  else if (action === 'previewColorRGB') cost = PRICES.color;
  else if (action === 'previewWheels') cost = PRICES.wheels;
  else if (action === 'previewTint')   cost = PRICES.tint;
  else if (action === 'previewNeon')   cost = PRICES.neon;
  else if (action === 'previewNeonColor') cost = PRICES.neon;
  else if (action === 'previewToggle') {
    cost = params.mod === 'turbo' ? PRICES.turbo : PRICES.xenon;
  }
  else if (action === 'previewPlateStyle') cost = PRICES.plate_style;
  else if (action === 'previewMod') {
    cost = params.index >= 0 ? PRICES.mod_base * (params.index + 1) : 0;
  }

  if (!appliedChanges[action]) {
    appliedChanges[action] = true;
    state.totalCost += cost;
  } else {
    // già applicata questa categoria: non accumula di nuovo
  }

  $('cost-val').textContent = '€ ' + state.totalCost.toLocaleString('it-IT');
}

function resetCostTracking() {
  Object.keys(appliedChanges).forEach(k => delete appliedChanges[k]);
  state.totalCost = 0;
  $('cost-val').textContent = '€ 0';
}

// ── Apertura menu ─────────────────────────────────────────────
function openMenu(data) {
  state.vehicle     = data.modelName;
  state.plate       = data.plate;
  state.ownerSource = data.ownerSource;

  $('veh-name').textContent  = data.modelName || '';
  $('veh-plate').textContent = data.plate      || '';

  buildSidebar(data);
  $('app').style.display = 'flex';
}

// ── Costruisce la sidebar con categorie statiche + mod dinamiche ──
function buildSidebar(data) {
  const catsList = $('cats-list');
  catsList.innerHTML = '';

  // Gruppi fissi
  const groups = deepCopy(SIDEBAR_GROUPS);

  // Aggiunge le mod dinamiche dal veicolo
  const modGroup = {label: 'Modifiche', cats: []};
  if (data.mods) {
    for (const mod of data.mods) {
      modGroup.cats.push({id: 'mod_' + mod.slot, label: mod.name || ('Slot ' + mod.slot)});
    }
  }
  if (modGroup.cats.length > 0) groups.splice(1, 0, modGroup);

  // Aggiunge extra se presenti
  if (data.extras && data.extras.length > 0) {
    groups.push({label: 'Extra', cats: [{id:'extras', label:'Extra Veicolo'}]});
  }

  // Rendering
  for (const group of groups) {
    const groupLabel = document.createElement('div');
    groupLabel.className = 'cat-group-label';
    groupLabel.textContent = group.label;
    catsList.appendChild(groupLabel);

    for (const cat of group.cats) {
      const item = document.createElement('div');
      item.className = 'cat-item';
      item.textContent = cat.label;
      item.dataset.catId = cat.id;
      item.addEventListener('click', () => selectCat(cat.id, cat.label, data));
      catsList.appendChild(item);
    }
  }
}

// ── Selezione categoria ───────────────────────────────────────
function selectCat(catId, catLabel, data) {
  state.activeCat = catId;

  // Aggiorna sidebar attiva
  document.querySelectorAll('.cat-item').forEach(el => {
    el.classList.toggle('active', el.dataset.catId === catId);
  });

  $('main-title').textContent = catLabel;
  $('main-sub').textContent   = '';
  $('main-body').innerHTML    = '';

  // Routing al pannello corretto
  if (catId === 'color_primary')   renderColorPanel('primary',   data);
  else if (catId === 'color_secondary') renderColorPanel('secondary', data);
  else if (catId === 'color_pearls')    renderColorPanel('pearls',    data);
  else if (catId === 'wheels')          renderWheelsPanel(data);
  else if (catId === 'tint')            renderTintPanel(data);
  else if (catId === 'toggle_turbo')    renderTogglePanel('turbo',  data);
  else if (catId === 'toggle_xenon')    renderTogglePanel('xenon',  data);
  else if (catId === 'neon')            renderNeonPanel(data);
  else if (catId === 'neon_color')      renderNeonColorPanel(data);
  else if (catId === 'plate_style')     renderPlateStylePanel(data);
  else if (catId === 'plate_text')      renderPlateTextPanel(data);
  else if (catId === 'extras')          renderExtrasPanel(data);
  else if (catId.startsWith('mod_')) {
    const slot = parseInt(catId.replace('mod_', ''));
    const modData = data.mods && data.mods.find(m => m.slot === slot);
    if (modData) renderModPanel(modData);
  }
}

// ── Pannello colori GTA ───────────────────────────────────────
function renderColorPanel(which, data) {
  const body = $('main-body');
  body.innerHTML = '';

  // Preview box colore attuale
  const currentIndex = which === 'primary'
    ? data.colors.primary
    : which === 'secondary'
    ? data.colors.secondary
    : data.colors.pearlescent;

  const currentColor = GTA_COLORS.find(c => c.index === currentIndex) || GTA_COLORS[0];

  const previewBox = document.createElement('div');
  previewBox.className = 'color-preview-box';
  const swatch = document.createElement('div');
  swatch.className = 'color-preview-swatch';
  swatch.id = 'cur-color-swatch';
  swatch.style.background = currentColor.hex;
  const name = document.createElement('div');
  name.className = 'color-preview-name';
  name.id = 'cur-color-name';
  name.textContent = currentColor.name + ' (#' + currentIndex + ')';
  previewBox.appendChild(swatch);
  previewBox.appendChild(name);
  body.appendChild(previewBox);

  const lbl = document.createElement('div');
  lbl.className = 'section-label';
  lbl.textContent = 'Seleziona Colore';
  body.appendChild(lbl);

  const grid = document.createElement('div');
  grid.className = 'color-grid';

  for (const c of GTA_COLORS) {
    const sw = document.createElement('div');
    sw.className = 'color-swatch' + (c.index === currentIndex ? ' selected' : '');
    sw.style.background = c.hex;
    sw.title = c.name;
    sw.addEventListener('click', () => {
      // Rimuovi selezione precedente
      grid.querySelectorAll('.color-swatch.selected').forEach(el => el.classList.remove('selected'));
      sw.classList.add('selected');
      $('cur-color-swatch').style.background = c.hex;
      $('cur-color-name').textContent = c.name + ' (#' + c.index + ')';

      const action = 'previewColor';
      const params = {which: which === 'pearls' ? 'secondary' : which, index: c.index};
      postPreview(action, params);
    });
    grid.appendChild(sw);
  }

  body.appendChild(grid);
}

// ── Pannello mod slot ─────────────────────────────────────────
function renderModPanel(modData) {
  const body = $('main-body');
  body.innerHTML = '';

  const lbl = document.createElement('div');
  lbl.className = 'section-label';
  lbl.textContent = modData.name || 'Modifiche';
  body.appendChild(lbl);

  const grid = document.createElement('div');
  grid.className = 'mod-grid';

  for (const opt of modData.options) {
    const item = document.createElement('div');
    item.className = 'mod-item' + (opt.index === modData.current ? ' selected' : '');

    const labelEl = document.createElement('div');
    labelEl.className = 'mod-item-label';
    labelEl.textContent = opt.label;

    const costEl = document.createElement('div');
    costEl.className = 'mod-item-cost';
    costEl.textContent = opt.index >= 0 ? '€ ' + (PRICES.mod_base * (opt.index + 1)).toLocaleString('it-IT') : 'Gratis';

    item.appendChild(labelEl);
    item.appendChild(costEl);

    item.addEventListener('click', () => {
      grid.querySelectorAll('.mod-item.selected').forEach(el => el.classList.remove('selected'));
      item.classList.add('selected');
      modData.current = opt.index;
      postPreview('previewMod', {slot: modData.slot, index: opt.index});
    });

    grid.appendChild(item);
  }

  body.appendChild(grid);
}

// ── Pannello cerchi ───────────────────────────────────────────
function renderWheelsPanel(data) {
  const body = $('main-body');
  body.innerHTML = '';

  const wheels = data.wheels;
  let currentWheelType  = wheels.wheelType;
  let currentWheelIndex = wheels.index;
  let currentWheelColor = wheels.color;

  function sendWheelPreview() {
    postPreview('previewWheels', {
      wheelType: currentWheelType,
      index:     currentWheelIndex,
      color:     currentWheelColor,
    });
  }

  // Tipo cerchio
  const lbl1 = document.createElement('div'); lbl1.className = 'section-label'; lbl1.textContent = 'Tipo cerchio'; body.appendChild(lbl1);
  const ctrl1 = document.createElement('div'); ctrl1.className = 'wheel-control';
  const lab1  = document.createElement('div'); lab1.className  = 'wheel-control-label'; lab1.textContent = 'Tipo:';
  const prev1 = document.createElement('div'); prev1.className = 'wheel-arrow'; prev1.textContent = '‹';
  const val1  = document.createElement('div'); val1.className  = 'wheel-val';
  val1.textContent = WHEEL_TYPES[currentWheelType] || ('Tipo ' + currentWheelType);
  const next1 = document.createElement('div'); next1.className = 'wheel-arrow'; next1.textContent = '›';

  prev1.addEventListener('click', () => {
    currentWheelType = (currentWheelType - 1 + WHEEL_TYPES.length) % WHEEL_TYPES.length;
    val1.textContent = WHEEL_TYPES[currentWheelType] || ('Tipo ' + currentWheelType);
    sendWheelPreview();
  });
  next1.addEventListener('click', () => {
    currentWheelType = (currentWheelType + 1) % WHEEL_TYPES.length;
    val1.textContent = WHEEL_TYPES[currentWheelType] || ('Tipo ' + currentWheelType);
    sendWheelPreview();
  });

  ctrl1.appendChild(lab1); ctrl1.appendChild(prev1); ctrl1.appendChild(val1); ctrl1.appendChild(next1);
  body.appendChild(ctrl1);

  // Indice modello cerchio
  const lbl2 = document.createElement('div'); lbl2.className = 'section-label'; lbl2.textContent = 'Modello cerchio'; body.appendChild(lbl2);
  const ctrl2 = document.createElement('div'); ctrl2.className = 'wheel-control';
  const lab2  = document.createElement('div'); lab2.className  = 'wheel-control-label'; lab2.textContent = 'Modello:';
  const prev2 = document.createElement('div'); prev2.className = 'wheel-arrow'; prev2.textContent = '‹';
  const val2  = document.createElement('div'); val2.className  = 'wheel-val'; val2.textContent = 'Mod. ' + currentWheelIndex;
  const next2 = document.createElement('div'); next2.className = 'wheel-arrow'; next2.textContent = '›';

  prev2.addEventListener('click', () => {
    currentWheelIndex = Math.max(0, currentWheelIndex - 1);
    val2.textContent = 'Mod. ' + currentWheelIndex;
    sendWheelPreview();
  });
  next2.addEventListener('click', () => {
    currentWheelIndex = Math.min(24, currentWheelIndex + 1);
    val2.textContent = 'Mod. ' + currentWheelIndex;
    sendWheelPreview();
  });

  ctrl2.appendChild(lab2); ctrl2.appendChild(prev2); ctrl2.appendChild(val2); ctrl2.appendChild(next2);
  body.appendChild(ctrl2);

  // Colore cerchio (mini griglia prima 32 colori)
  const lbl3 = document.createElement('div'); lbl3.className = 'section-label'; lbl3.textContent = 'Colore cerchio'; body.appendChild(lbl3);
  const miniGrid = document.createElement('div');
  miniGrid.className = 'color-grid';
  miniGrid.style.gridTemplateColumns = 'repeat(16, 1fr)';

  GTA_COLORS.slice(0, 64).forEach(c => {
    const sw = document.createElement('div');
    sw.className = 'color-swatch' + (c.index === currentWheelColor ? ' selected' : '');
    sw.style.background = c.hex;
    sw.title = c.name;
    sw.addEventListener('click', () => {
      miniGrid.querySelectorAll('.color-swatch.selected').forEach(el => el.classList.remove('selected'));
      sw.classList.add('selected');
      currentWheelColor = c.index;
      sendWheelPreview();
    });
    miniGrid.appendChild(sw);
  });

  body.appendChild(miniGrid);
}

// ── Pannello tinta finestrini ─────────────────────────────────
function renderTintPanel(data) {
  const body = $('main-body');
  body.innerHTML = '';

  const lbl = document.createElement('div'); lbl.className = 'section-label'; lbl.textContent = 'Tinta Finestrini'; body.appendChild(lbl);

  TINT_NAMES.forEach((name, i) => {
    const row = document.createElement('div');
    row.className = 'toggle-row' + (i === data.windowTint ? ' active' : '');

    const left = document.createElement('div');
    left.style.display = 'flex'; left.style.alignItems = 'center'; left.style.gap = '10px';

    const preview = document.createElement('div');
    preview.className = 'tint-preview';
    preview.style.background = `rgba(30,40,50,${1 - TINT_ALPHAS[i]})`;

    const labelEl = document.createElement('div');
    labelEl.className = 'toggle-row-label';
    labelEl.textContent = name;

    left.appendChild(preview); left.appendChild(labelEl);

    const state2 = document.createElement('div');
    state2.className = 'toggle-row-state';
    state2.textContent = i === data.windowTint ? 'ATTIVO' : '';

    row.appendChild(left); row.appendChild(state2);

    row.addEventListener('click', () => {
      body.querySelectorAll('.toggle-row').forEach(el => {
        el.classList.remove('active');
        el.querySelector('.toggle-row-state').textContent = '';
      });
      row.classList.add('active');
      state2.textContent = 'ATTIVO';
      data.windowTint = i;
      postPreview('previewTint', {index: i});
    });

    body.appendChild(row);
  });
}

// ── Pannello toggle singolo (turbo/xenon) ─────────────────────
function renderTogglePanel(modName, data) {
  const body = $('main-body');
  body.innerHTML = '';

  const isEnabled = data.toggles[modName] || false;
  const lbl = document.createElement('div'); lbl.className = 'section-label'; lbl.textContent = modName === 'turbo' ? 'Turbo' : 'Fari Xenon'; body.appendChild(lbl);

  const row = document.createElement('div');
  row.className = 'toggle-row' + (isEnabled ? ' active' : '');

  const labelEl = document.createElement('div'); labelEl.className = 'toggle-row-label'; labelEl.textContent = modName === 'turbo' ? 'Turbo boost' : 'Fari allo Xenon';
  const stateEl = document.createElement('div'); stateEl.className = 'toggle-row-state'; stateEl.textContent = isEnabled ? 'ON' : 'OFF';

  row.appendChild(labelEl); row.appendChild(stateEl);

  row.addEventListener('click', () => {
    const newVal = !data.toggles[modName];
    data.toggles[modName] = newVal;
    row.classList.toggle('active', newVal);
    stateEl.textContent = newVal ? 'ON' : 'OFF';
    postPreview('previewToggle', {mod: modName, enabled: newVal});
  });

  body.appendChild(row);
}

// ── Pannello neon lati ────────────────────────────────────────
function renderNeonPanel(data) {
  const body = $('main-body');
  body.innerHTML = '';

  const lbl = document.createElement('div'); lbl.className = 'section-label'; lbl.textContent = 'Neon Underglow'; body.appendChild(lbl);

  const sides = [{key:'F', label:'Anteriore'}, {key:'B', label:'Posteriore'}, {key:'L', label:'Sinistra'}, {key:'R', label:'Destra'}];
  const grid = document.createElement('div'); grid.className = 'neon-grid';

  for (const s of sides) {
    const cell = document.createElement('div');
    cell.className = 'neon-cell' + (data.neon[s.key] ? ' active' : '');

    const labelEl = document.createElement('div'); labelEl.className = 'neon-cell-label'; labelEl.textContent = s.label;
    const stateEl = document.createElement('div'); stateEl.className = 'neon-cell-state'; stateEl.textContent = data.neon[s.key] ? 'ON' : 'OFF';

    cell.appendChild(labelEl); cell.appendChild(stateEl);

    cell.addEventListener('click', () => {
      const newVal = !data.neon[s.key];
      data.neon[s.key] = newVal;
      cell.classList.toggle('active', newVal);
      stateEl.textContent = newVal ? 'ON' : 'OFF';
      postPreview('previewNeon', {side: s.key, enabled: newVal});
    });

    grid.appendChild(cell);
  }

  body.appendChild(grid);

  // Toggle tutti
  const allRow = document.createElement('div'); allRow.className = 'toggle-row';
  const allLabel = document.createElement('div'); allLabel.className = 'toggle-row-label'; allLabel.textContent = 'Tutti i lati';
  const allState = document.createElement('div'); allState.className = 'toggle-row-state'; allState.textContent = 'TOGGLE';
  allRow.appendChild(allLabel); allRow.appendChild(allState);

  allRow.addEventListener('click', () => {
    const anyOff = sides.some(s => !data.neon[s.key]);
    for (const s of sides) {
      data.neon[s.key] = anyOff;
      postPreview('previewNeon', {side: s.key, enabled: anyOff});
    }
    // Ri-renderizza
    renderNeonPanel(data);
  });

  body.appendChild(allRow);
}

// ── Pannello colore neon RGB ──────────────────────────────────
function renderNeonColorPanel(data) {
  const body = $('main-body');
  body.innerHTML = '';

  let r = data.neon.r || 57;
  let g = data.neon.g || 255;
  let b = data.neon.b || 20;

  const lbl = document.createElement('div'); lbl.className = 'section-label'; lbl.textContent = 'Colore Neon'; body.appendChild(lbl);

  const preview = document.createElement('div'); preview.className = 'neon-color-preview';
  const hexDiv  = document.createElement('div'); hexDiv.className = 'neon-hex';

  function updatePreview() {
    const hex = rgbToHex(r,g,b);
    preview.style.background = hex;
    preview.style.boxShadow  = `0 0 12px ${hex}`;
    hexDiv.textContent = hex.toUpperCase();
  }
  updatePreview();

  body.appendChild(preview); body.appendChild(hexDiv);

  // Slider RGB
  [['R', ()=>r, v=>{ r=v; }], ['G', ()=>g, v=>{ g=v; }], ['B', ()=>b, v=>{ b=v; }]].forEach(([ch, getter, setter]) => {
    const row = document.createElement('div'); row.className = 'rgb-row';
    const label = document.createElement('div'); label.className = 'rgb-label'; label.textContent = ch;
    const slider = document.createElement('input'); slider.type = 'range'; slider.className = 'rgb-slider'; slider.min = 0; slider.max = 255; slider.value = getter();
    const valEl  = document.createElement('div'); valEl.className = 'rgb-value'; valEl.textContent = getter();

    slider.addEventListener('input', () => {
      setter(parseInt(slider.value));
      valEl.textContent = slider.value;
      updatePreview();
      postPreview('previewNeonColor', {r, g, b});
      data.neon.r = r; data.neon.g = g; data.neon.b = b;
    });

    row.appendChild(label); row.appendChild(slider); row.appendChild(valEl);
    body.appendChild(row);
  });

  // Preset
  const presetsLbl = document.createElement('div'); presetsLbl.className = 'section-label'; presetsLbl.textContent = 'Preset'; body.appendChild(presetsLbl);
  const presetsWrap = document.createElement('div'); presetsWrap.className = 'neon-presets';

  for (const preset of NEON_PRESETS) {
    const dot = document.createElement('div'); dot.className = 'neon-preset-dot';
    const hex = rgbToHex(preset.r, preset.g, preset.b);
    dot.style.background   = hex;
    dot.style.boxShadow    = `0 0 6px ${hex}`;
    dot.addEventListener('click', () => {
      r = preset.r; g = preset.g; b = preset.b;
      updatePreview();
      data.neon.r = r; data.neon.g = g; data.neon.b = b;
      postPreview('previewNeonColor', {r, g, b});
      // Aggiorna slider
      body.querySelectorAll('.rgb-slider').forEach((sl, idx) => {
        sl.value = [r,g,b][idx];
        sl.nextSibling.textContent = [r,g,b][idx];
      });
    });
    presetsWrap.appendChild(dot);
  }

  body.appendChild(presetsWrap);
}

// ── Pannello stile targa ──────────────────────────────────────
function renderPlateStylePanel(data) {
  const body = $('main-body');
  body.innerHTML = '';

  const lbl = document.createElement('div'); lbl.className = 'section-label'; lbl.textContent = 'Stile Targa'; body.appendChild(lbl);

  const grid = document.createElement('div'); grid.className = 'mod-grid';

  PLATE_STYLES.forEach((name, i) => {
    const item = document.createElement('div');
    item.className = 'mod-item' + (i === data.plateStyle ? ' selected' : '');
    const labelEl = document.createElement('div'); labelEl.className = 'mod-item-label'; labelEl.textContent = name;
    const costEl  = document.createElement('div'); costEl.className  = 'mod-item-cost';  costEl.textContent  = '€ ' + PRICES.plate_style;
    item.appendChild(labelEl); item.appendChild(costEl);

    item.addEventListener('click', () => {
      grid.querySelectorAll('.mod-item.selected').forEach(el => el.classList.remove('selected'));
      item.classList.add('selected');
      data.plateStyle = i;
      postPreview('previewPlateStyle', {index: i});
    });

    grid.appendChild(item);
  });

  body.appendChild(grid);
}

// ── Pannello testo targa ──────────────────────────────────────
function renderPlateTextPanel(data) {
  const body = $('main-body');
  body.innerHTML = '';

  const lbl = document.createElement('div'); lbl.className = 'section-label'; lbl.textContent = 'Testo Targa'; body.appendChild(lbl);

  const wrap = document.createElement('div'); wrap.className = 'plate-wrap';

  const preview = document.createElement('div'); preview.className = 'plate-preview';
  const previewSpan = document.createElement('span'); previewSpan.textContent = data.plate || 'AB12345';
  preview.appendChild(previewSpan);

  const input = document.createElement('input'); input.type = 'text'; input.className = 'plate-input';
  input.maxLength = 8; input.value = data.plate || '';
  input.placeholder = 'Testo targa...';

  const costEl = document.createElement('div'); costEl.className = 'mod-item-cost'; costEl.style.marginTop = '6px'; costEl.textContent = '€ ' + PRICES.plate_text;

  input.addEventListener('input', () => {
    const cleaned = input.value.replace(/[^A-Z0-9]/gi, '').toUpperCase().slice(0, 8);
    input.value = cleaned;
    previewSpan.textContent = cleaned || 'AB12345';
    data.plate = cleaned;
    state.currentData.plate = cleaned;
    // Aggiunge costo targa solo alla prima modifica
    if (!appliedChanges['plate_text']) {
      appliedChanges['plate_text'] = true;
      state.totalCost += PRICES.plate_text;
      $('cost-val').textContent = '€ ' + state.totalCost.toLocaleString('it-IT');
    }
  });

  wrap.appendChild(preview); wrap.appendChild(input); wrap.appendChild(costEl);
  body.appendChild(wrap);
}

// ── Pannello extra ────────────────────────────────────────────
function renderExtrasPanel(data) {
  const body = $('main-body');
  body.innerHTML = '';

  const lbl = document.createElement('div'); lbl.className = 'section-label'; lbl.textContent = 'Extra Veicolo'; body.appendChild(lbl);

  if (!data.extras || data.extras.length === 0) {
    const msg = document.createElement('div'); msg.style.color = '#444'; msg.style.fontSize = '10px'; msg.textContent = 'Nessun extra disponibile.'; body.appendChild(msg);
    return;
  }

  for (const extra of data.extras) {
    const row = document.createElement('div'); row.className = 'toggle-row' + (extra.on ? ' active' : '');
    const labelEl = document.createElement('div'); labelEl.className = 'toggle-row-label'; labelEl.textContent = 'Extra ' + extra.id;
    const stateEl = document.createElement('div'); stateEl.className = 'toggle-row-state'; stateEl.textContent = extra.on ? 'ON' : 'OFF';
    row.appendChild(labelEl); row.appendChild(stateEl);

    row.addEventListener('click', () => {
      extra.on = !extra.on;
      row.classList.toggle('active', extra.on);
      stateEl.textContent = extra.on ? 'ON' : 'OFF';
      postPreview('previewExtra', {id: extra.id, enabled: extra.on});
    });

    body.appendChild(row);
  }
}

// ── Chiusura menu ─────────────────────────────────────────────
function closeMenu() {
  $('app').style.display = 'none';
  $('main-body').innerHTML = '';
  $('cats-list').innerHTML = '';
  state.activeCat   = null;
  state.currentData = null;
  state.originalData = null;
  resetCostTracking();
}

// ── Pulsante Conferma ─────────────────────────────────────────
$('btn-confirm').addEventListener('click', async () => {
  try {
    const res = await fetch('https://at-mechanic/confirm', {
      method: 'POST',
      headers: {'Content-Type':'application/json'},
      body: JSON.stringify({
        totalCost:   state.totalCost,
        ownerSource: state.ownerSource,
        plateText:   state.currentData ? state.currentData.plate : state.plate,
      }),
    });
    const result = await res.json();
    if (result.ok) closeMenu();
  } catch(_) {}
});

// ── Pulsante Annulla ──────────────────────────────────────────
$('btn-cancel').addEventListener('click', async () => {
  try {
    await fetch('https://at-mechanic/cancel', {
      method: 'POST',
      headers: {'Content-Type':'application/json'},
      body: JSON.stringify({}),
    });
  } catch(_) {}
  closeMenu();
});

// ── Pulsante Reset ────────────────────────────────────────────
$('btn-reset').addEventListener('click', async () => {
  if (!state.originalData) return;

  const snap = state.originalData;
  state.currentData = deepCopy(snap);
  resetCostTracking();

  // Rimanda tutte le preview per ripristino visivo
  try {
    await fetch('https://at-mechanic/previewColor',  {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({which:'primary',   index: snap.colors.primary})});
    await fetch('https://at-mechanic/previewColor',  {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({which:'secondary', index: snap.colors.secondary})});
    await fetch('https://at-mechanic/previewWheels', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({wheelType: snap.wheels.wheelType, index: snap.wheels.index, color: snap.wheels.color})});
    await fetch('https://at-mechanic/previewTint',   {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({index: snap.windowTint})});
    await fetch('https://at-mechanic/previewToggle', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({mod:'turbo', enabled: snap.toggles.turbo})});
    await fetch('https://at-mechanic/previewToggle', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({mod:'xenon', enabled: snap.toggles.xenon})});
    await fetch('https://at-mechanic/previewNeonColor', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({r: snap.neon.r, g: snap.neon.g, b: snap.neon.b})});
    for (const side of ['L','R','F','B']) {
      await fetch('https://at-mechanic/previewNeon', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({side, enabled: snap.neon[side]})});
    }
    await fetch('https://at-mechanic/previewPlateStyle', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({index: snap.plateStyle})});
    if (snap.mods) {
      for (const mod of snap.mods) {
        await fetch('https://at-mechanic/previewMod', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({slot: mod.slot, index: mod.current})});
      }
    }
    if (snap.extras) {
      for (const extra of snap.extras) {
        await fetch('https://at-mechanic/previewExtra', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({id: extra.id, enabled: extra.on})});
      }
    }
  } catch(_) {}

  // Ri-renderizza il pannello attivo con i dati originali
  if (state.activeCat) {
    const activeItem = document.querySelector('.cat-item.active');
    if (activeItem) {
      selectCat(state.activeCat, activeItem.textContent, state.currentData);
    }
  }
});

// ── Chiusura con ESC ──────────────────────────────────────────
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    fetch('https://at-mechanic/cancel', {
      method: 'POST',
      headers: {'Content-Type':'application/json'},
      body: JSON.stringify({}),
    }).catch(()=>{});
    closeMenu();
  }
});

// ── Riceve dati da Lua ────────────────────────────────────────
window.addEventListener('message', (e) => {
  if (e.data.action === 'open') {
    state.originalData = deepCopy(e.data.data);
    state.currentData  = deepCopy(e.data.data);
    state.totalCost    = 0;
    state.ownerSource  = e.data.ownerSource;
    resetCostTracking();
    openMenu(e.data.data);
  }
});

// ── Ricerca categorie sidebar ─────────────────────────────────
$('cat-search').addEventListener('input', (e) => {
  const query = e.target.value.toLowerCase();
  document.querySelectorAll('.cat-item').forEach(item => {
    const match = item.textContent.toLowerCase().includes(query);
    item.style.display = match ? '' : 'none';
  });
  document.querySelectorAll('.cat-group-label').forEach(grp => {
    const next = grp.nextElementSibling;
    const hasVisible = grp.parentElement
      .querySelectorAll('.cat-item')
      [Symbol.iterator]
      ? [...grp.parentElement.querySelectorAll('.cat-item')]
          .some(i => i.style.display !== 'none' && i.compareDocumentPosition(grp) & Node.DOCUMENT_POSITION_PRECEDING)
      : true;
    grp.style.display = query ? 'none' : '';
  });
});
