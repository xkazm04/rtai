'use strict';

const $ = selector => document.querySelector(selector);
const { entries, parts, edition } = JSON.parse($('#data').textContent);
const root = $('#root');
const modes = new Map(entries.map(row => [row.id, row]));
const html = text => String(text ?? '').replaceAll('&', '&amp;').replaceAll('<', '&lt;')
  .replaceAll('>', '&gt;').replaceAll('"', '&quot;');
const external = (url, name) => `<a href="${html(url)}" target="_blank" rel="noopener">${html(name)} ↗</a>`;
const clock = seconds => `${Math.floor(seconds / 60)}:${String(Math.floor(seconds % 60)).padStart(2, '0')}`;
const play = '<svg width="12" height="14" viewBox="0 0 12 14" fill="currentColor" aria-hidden="true"><path d="M1 0l11 7L1 14z"/></svg>';
const storageKey = edition?.storage || 'rtai.review.2026-12.v1';
const priorities = ['', 'Next', 'Later', 'Hold'];
const notes = {};
let stored = false;
let timeout;

function toast(text) {
  $('#toast').textContent = text;
  clearTimeout(timeout);
  timeout = setTimeout(() => { $('#toast').textContent = ''; }, 2300);
}

function restore(initial = false) {
  let saved = {};
  try {
    saved = JSON.parse(localStorage.getItem(storageKey) || '{}');
    if (initial) localStorage.setItem(storageKey, JSON.stringify(saved));
    stored = true;
  } catch { /* The in-memory version can still be exported. */ }
  for (const id of [...modes.keys(), 'overall']) {
    const item = saved?.[id];
    notes[id] ??= {};
    notes[id].text = typeof item?.text === 'string' ? item.text : '';
    notes[id].priority = priorities.includes(item?.priority) ? item.priority : '';
  }
}

function persist(id) {
  try {
    // Preserve feedback entered on other games in a second tab.
    const all = JSON.parse(localStorage.getItem(storageKey) || '{}') || {};
    localStorage.setItem(storageKey, JSON.stringify({ ...all, [id]: notes[id] }));
    stored = true;
  } catch { stored = false; }
  updateCount();
}

const marked = id => notes[id].text.trim() || notes[id].priority;

function updateCount() {
  $('#count').textContent = Object.keys(notes).filter(marked).length;
  for (const node of document.querySelectorAll('.save')) {
    node.textContent = stored ? 'Saved in this browser' : 'Session only · export before closing';
    node.classList.toggle('warn', !stored);
  }
}

function noteEditor(id, title, stamp = false) {
  const item = notes[id];
  const options = priorities.map(p => `<option value="${p}" ${p === item.priority ? 'selected' : ''}>${p || 'Unsorted'}</option>`);
  return `<section class="editor" data-editor="${id}">
    <div class="split"><label for="n-${id}">${html(title)}</label>${id === 'overall' ? '' :
      `<select aria-label="Priority for ${html(title)}">${options.join('')}</select>`}</div>
    <textarea id="n-${id}" rows="4" placeholder="What should change or stay?">${html(item.text)}</textarea>
    <div class="split"><span class="save"></span>${stamp ? '<button id="stamp" class="link">+ Timestamp</button>' : ''}</div>
  </section>`;
}

function bindEditors() {
  for (const editor of root.querySelectorAll('.editor')) {
    const item = notes[editor.dataset.editor];
    editor.querySelector('textarea').oninput = e => { item.text = e.target.value; persist(editor.dataset.editor); };
    const select = editor.querySelector('select');
    if (select) select.onchange = e => { item.priority = e.target.value; persist(editor.dataset.editor); };
  }
  updateCount();
}

function markdown() {
  const result = ['# RTAI · ' + (edition?.title || 'Minigame review')];
  if (marked('overall')) result.push('## Overall\n\n' + notes.overall.text.trim());
  for (const row of entries) {
    if (!marked(row.id)) continue;
    const { priority, text } = notes[row.id];
    const label = priority ? ' · ' + priority : '';
    result.push(`## ${row.badge} ${row.name}${label}\n\n${row.genre}${row.runs.length ? '' : ' · concept only'}\n\n${text.trim()}`.trim());
  }
  return result.join('\n\n') + '\n';
}

async function copy(text) {
  try {
    await navigator.clipboard.writeText(text);
    toast('Copied to clipboard');
  } catch {
    $('#manual textarea').value = text;
    $('#manual').showModal();
    $('#manual textarea').select();
  }
}

function notebook() {
  const items = entries.filter(row => marked(row.id));
  root.innerHTML = `<div class="lead">
    <div><h1>Review notes</h1><p>${items.length} of ${entries.length} entries marked. Export before switching browsers or moving the report.</p></div>
    <div class="actions"><button id="copy">Copy notes</button><button class="gold" id="download">Download .md ↓</button></div></div>
    <div class="notebook">${noteEditor('overall', 'Overall direction')}
      ${items.map(row => `<article>${noteEditor(row.id, row.badge + ' · ' + row.name)}
        <a href="#${row.id}">Revisit ${html(row.name)} →</a></article>`).join('')}</div>
    ${items.length ? '' : '<p>Assign a priority or write a note on any game to include it here. <a href="#all">Browse games →</a></p>'}`;
  $('#copy').onclick = () => copy(markdown());
  $('#download').onclick = () => {
    const link = document.createElement('a');
    link.href = URL.createObjectURL(new Blob([markdown()], { type: 'text/markdown;charset=utf-8' }));
    link.download = 'RTAI-next-steps.md';
    link.click();
    setTimeout(() => URL.revokeObjectURL(link.href), 5000);
  };
}

function overview() {
  root.innerHTML = `<div class="lead"><div><h1>${html(edition?.title || 'Minigame review')}</h1>
    <p>${edition ? html(edition.line) : '9 side missions <i> / </i> 2 workshop bosses <i> / </i> 1 concept'}</p></div>
    <div class="actions trailers">${edition?.pairs ? external(edition.pairs, 'Before & after · 50s') : ''}
      <button id="watch" class="gold">${play} Watch 60s reel</button></div></div>
    <div class="grid">${entries.map(row => {
      const first = row.runs[0], note = notes[row.id];
      return `${row.group ? '<h2 class="group">' + html(row.group) + '</h2>' : ''}<a class="card" href="#${row.id}">
        <div class="picture"><img src="${row.cover}" alt=""><span class="num">${row.badge}</span>
          <span class="length ${first ? '' : 'held'}">${first ? clock(Math.round(first.ticks / 60)) : 'CONCEPT ONLY'}</span></div>
        <div class="caption"><div><strong>${html(row.name)}</strong><small>${html(row.genre)}</small></div>
          ${marked(row.id) ? `<span class="flag tag">${note.priority || 'Note'}</span>` : '<span aria-hidden="true">↗</span>'}</div>
        </a>`;
    }).join('')}</div>
    <footer>${edition ? 'Open Play board.cmd in this folder for the ten missions or Play B1.cmd for bosses. Times show the first clip.' : 'Times show active gameplay.'} Use ← and → to switch games. Save next steps in Notes.
    ${external('reel.mp4', 'Reel MP4')}${edition ? external('../review/index.html', 'Earlier review') : ''}</footer>`;
  $('#watch').onclick = () => {
    $('#cinema').showModal();
    $('#film').currentTime = 0;
    chapter();
    $('#film').play().catch(() => toast('Press play to start the reel'));
  };
}

function dataView() {
  const rows = entries.flatMap(row => row.runs.filter(run => run.stats && (!edition || row.updated)).map(run => {
    const { ms_99, ms_peak, mean_fps, over_25 } = run.stats;
    const title = row.name + (row.boss ? ' · ' + run.label : '');
    return `<tr><th><a href="#${row.id}/${row.runs.indexOf(run)}">${row.badge}　${html(title)}</a></th>
      <td>${run.date}</td><td>${(run.ticks / 60).toFixed(1)} s</td><td>${mean_fps.toFixed(2)}</td>
      <td>${ms_99.toFixed(1)}</td><td>${ms_peak.toFixed(1)}</td>
      <td class="${over_25 ? 'warn' : ''}">${over_25}</td><td>${html(run.score)}</td></tr>`;
  }));
  root.innerHTML = `<div class="lead"><div><h1>Run data</h1><p>${rows.length} recorded pilot runs · 1280 × 800 · 60 fps target</p></div></div>
    <div class="scroll"><table><thead><tr><th>Game / kit</th><th>Pass</th><th>Active</th><th>Avg fps</th>
    <th>P99 ms</th><th>Peak ms</th><th>≥25 ms</th><th>Result · spoilers</th></tr></thead><tbody>${rows.join('')}</tbody></table></div>
    <p class="explain">These figures come from live tests during each development pass. The videos were captured separately at 60 fps and include the result screen. Averages can hide stutters. P99 is the time that 99% of frames met or beat. The last timing column counts frames lasting at least 25 ms.</p>
    <p class="explain">These are development scenes with scripted pilots. ${edition ? html(edition.scope) : 'These recordings predate the playable Dockstrike mission.'} Alternate edits and HUD-free recordings have no separate timings here.</p>`;
  if (edition) timingInspector(root, entries);
}

function controls(row, run) {
  if (!row.command) return '';
  return `<details><summary>Controls &amp; local play</summary>
    <p>${html(run.controls || row.controls)}</p>
    <p>Run from the repository root or open <b>${row.launcher}</b> in the report folder.</p>
    <code>${html(row.command)}</code><button class="link" id="command">Copy command</button>
    </details>`;
}

function archive(row) {
  if (!row.styles) return '';
  return `<section class="styles"><h2>Workshop archive <i>/</i> Unarmed runs</h2>
    <div class="archive">${row.styles.map((style, index) => `<button data-style="${index}">
    <img alt="" src="${style.image}">${play} ${style.name}</button>`).join('')}</div></section>`;
}

function media(row, run, index) {
  const tabs = row.runs.map((r, i) => `<a href="#${row.id}/${i}" ${i === index ? 'aria-current="true"' : ''}>${html(r.label)}</a>`);
  const art = row.id === '08' && edition ? 'Old concept' : row.version ? 'Concept ' + row.version : 'Early concept';
  if (run?.pages) tabs.push('<button id="journal">' + html(run.guideTab || 'Casebook') + '</button>');
  if (run?.compare) tabs.push('<button id="compare">Compare stills</button>');
  if (row.concept && run) tabs.push(`<button id="art">${art}</button>`);
  const thumbs = run?.frames.map((f, i) => `<button data-frame="${i}" title="${html(f.label)}">
    <img src="${f.image}" alt=""><span>${html(f.label)}</span></button>`).join('');
  return `<div class="viewer">
    ${tabs.length > 1 ? `<div class="tabs">${tabs.join('')}</div>` : ''}
    <div id="screen"></div><div class="split meta" id="caption"></div>
    ${edition && row.updated ? '<div id="steps"></div>' : ''}
    ${run?.note ? `<p class="clipNote">${html(run.note)}</p>` : ''}
    ${thumbs ? `<div class="frames" style="--shots:${run.frames.length}">${thumbs}</div>` : ''}
    ${run?.frames[0]?.large ? `<div class="extras">${edition
        ? (!run.stats || !row.updated ? 'Select a frame for its 4K still.' : run.scale ? 'Select a frame to compare live graphics with film settings or open a HUD-free 4K still.' : 'Select a frame to open its HUD-free 4K still.')
        : 'Select a frame above for its 4K still. More 4K stills ' + row.extra.map(x => external(x.url, x.name)).join(' ')}</div>` : ''}
    ${run?.changes ? '<section class="work"><h2>Changes in this run</h2><ul>' +
      run.changes.map(s => '<li>' + html(s) + '</li>').join('') + '</ul></section>' : ''}
    ${archive(row)}</div>`;
}

function bindMedia(row, run) {
  const screen = $('#screen'), caption = $('#caption');
  let label = '', offset = 0, resumeAt = 0;
  function remember() {
    const player = $('#player');
    if (player && player.getAttribute('src') === run.video) resumeAt = player.currentTime;
    player?.pause();
    $('#steps')?.replaceChildren();
  }
  function show({ video, poster, title, image, large, seconds = 0, autoplay = false }) {
    remember();
    label = title;
    offset = seconds;
    const small = image || poster;
    const links = [image ? external(image, 'Full image') : external(video, 'Open MP4')];
    if (large) links.push(external(large, edition && run?.stats && row.updated ? 'HUD-free 4K' : '4K PNG'));
    if (video && image) links.unshift(`<button class="link" id="seek">${play} Play from ${clock(seconds)}</button>`);
    if (run && !video) links.unshift('<button class="link" id="restore">← Back to run</button>');
    screen.innerHTML = image ? `<a href="${small}" target="_blank" rel="noopener"><img src="${small}" alt="${html(title)}"></a>` :
      `<video id="player" aria-label="${html(title)}" controls preload="metadata" playsinline poster="${poster}" src="${video}"></video>
      <button id="start" class="start" aria-label="Play ${html(title)}">${play}</button>`;
    caption.innerHTML = `<span>${html(title)}</span><div class="actions">${links.join('')}</div>`;
    if ($('#restore')) $('#restore').onclick = () => normal(resumeAt);
    if ($('#seek')) {
      $('#seek').onclick = () => normal(seconds, true);
      if ($('#steps')) offerLoop($('#seek'), () => normal(seconds));
    }
    if (!$('#player')) return;
    const player = $('#player');
    const start = () => {
      player.play().catch(() => { if (player.isConnected) toast('Use the player controls to start'); });
    };
    $('#start').onclick = start;
    player.onplay = () => { if (player.isConnected) screen.querySelector('.start')?.remove(); };
    if (seconds) player.currentTime = seconds;
    if ($('#steps')) playback($('#steps'), player, run.video === video ? run.cues : null);
    if (autoplay) start();
  }
  function normal(seconds = 0, autoplay = false) {
    const type = row.boss ? run.label + ' · Express Blue' : run.label;
    const title = [type, run.silent ? 'Silent replay' : run.date].filter(Boolean).join(' · ');
    show({ ...run, title, seconds, autoplay });
  }
  const concept = () => show({ image: row.concept,
    title: row.version ? 'Art direction · ' + row.version : 'Original concept art' });
  if (!run) return concept();
  normal();
  if ($('#art')) $('#art').onclick = concept;
  if ($('#journal')) $('#journal').onclick = () => journal(run.pages, show, caption);
  if ($('#compare')) $('#compare').onclick = () => {
    remember();
    label = 'Comparison';
    offset = 0;
    comparison(run, screen, caption, () => normal(resumeAt));
  };
  for (const button of root.querySelectorAll('[data-frame]')) {
    button.onclick = () => {
      const frame = run.frames[button.dataset.frame];
      const open = () => {
        show({ ...frame, video: run.video, title: run.label + ' · ' + frame.label, seconds: (frame.tick - 1) / 60 });
        if (frame.live) liveCompare(run, frame, screen, caption, open);
      };
      open();
    };
  }
  for (const button of root.querySelectorAll('[data-style]')) {
    button.onclick = () => {
      const style = row.styles[button.dataset.style];
      show({ video: style.video, poster: style.image, title: 'Archive · ' + style.name, autoplay: true });
      screen.scrollIntoView({ block: 'nearest' });
      const back = document.createElement('button');
      back.className = 'link';
      back.textContent = '← Back to run';
      back.onclick = () => normal();
      caption.querySelector('.actions').prepend(back);
    };
  }
  $('#stamp').onclick = () => {
    const player = $('#player');
    player?.pause();
    const area = root.querySelector('textarea');
    const stamp = t => edition && row.updated ? frameLabel(t) : clock(t);
    const time = player || offset ? ' ' + stamp(player?.currentTime ?? offset) : '';
    area.setRangeText(`[${label}${time}] `, area.selectionStart, area.selectionEnd, 'end');
    area.dispatchEvent(new Event('input'));
    area.focus();
  };
  $('#command').onclick = () => copy(row.command);
}

function detail(row, index) {
  const at = entries.indexOf(row), run = row.runs[index];
  const prev = entries.at(at - 1), next = entries[(at + 1) % entries.length];
  root.innerHTML = `<div class="split step"><a href="#all">← All games</a>
    <div class="actions"><a href="#${prev.id}" rel="prev" title="${html(prev.name)}">‹ Prev</a>
      <span>${at + 1} / ${entries.length}</span><a href="#${next.id}" rel="next" title="${html(next.name)}">Next ›</a></div></div>
    <div class="detail">
      ${media(row, run, index)}
      <aside><div class="tag">${row.badge} &nbsp; / &nbsp; ${html(row.genre)}</div>
        <h1>${html(row.name)}</h1>
        ${run ? '' : '<strong class="warn">Concept only · on hold</strong>'}
        <p>${html(row.premise)}</p>
        <p class="question">${html(row.question)}</p>
        ${noteEditor(row.id, 'Next step', !!run)}
        <details><summary>${run ? 'Reusable mechanics' : 'Possible prototype'}</summary><p>${html(row.reuse)}</p></details>
        ${controls(row, run)}
        ${row.updated && run.stats ? '<div class="refs"><a href="#data/' + row.id + '/' + index + '">' +
          run.stats.mean_fps.toFixed(2) + ' fps avg · Inspect frame times →</a></div>' : ''}
        ${run?.limits?.length ? '<details open><summary>Test notes</summary>' +
          run.limits.map(s => '<p>' + html(s) + '</p>').join('') + '</details>' : ''}
        <div class="refs">${external(row.guide, 'Design notes')} &nbsp; ${external(row.source, 'Original review')}</div>
      </aside>
    </div>`;
  bindMedia(row, run);
}

function chapter() {
  const time = $('#film').currentTime;
  const shot = parts.findLast(part => part.offset <= time) || parts[0];
  const row = modes.get(shot.id);
  $('#inspect').href = '#' + row.id + (shot.tab ? '/' + shot.tab : '');
  const sub = shot.tab ? ' · ' + row.runs[shot.tab].label : '';
  $('#inspect').textContent = `Review ${row.badge} · ${row.name}${sub} →`;
}

function route() {
  const [id, variant] = location.hash.slice(1).split('/');
  const row = modes.get(id);
  const section = ['data', 'notes'].includes(id) || (edition && id === 'prints') ? id : 'all';
  $('#cinema').close();
  $('#player')?.pause();
  for (const link of document.querySelectorAll('nav a')) {
    if (link.hash === '#' + section) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  }
  if (row) detail(row, row.runs[variant]?.video ? Number(variant) : 0);
  else if (section === 'notes') notebook();
  else if (section === 'prints') printRoom(entries, root);
  else if (section === 'data') dataView();
  else overview();
  document.title = (row?.name || $('h1').textContent) + ' · RTAI';
  bindEditors();
  window.scrollTo(0, 0);
}

$('#close').onclick = () => $('#cinema').close();
$('#cinema').onclose = () => $('#film').pause();
$('#film').ontimeupdate = chapter;
$('#inspect').onclick = () => $('#cinema').close();
window.addEventListener('keydown', e => {
  if (e.altKey || e.ctrlKey || e.metaKey || e.shiftKey || $('dialog[open]') ||
    e.target.closest('textarea,select,button,input,video')) return;
  if (e.key === 'ArrowLeft') $('a[rel=prev]')?.click();
  if (e.key === 'ArrowRight') $('a[rel=next]')?.click();
});
window.addEventListener('hashchange', route);
window.addEventListener('storage', event => {
  if (event.key !== storageKey || !stored) return;
  restore();
  if (!root.querySelector('textarea:focus,select:focus') && !$('#player') && !$('#cinema').open) route();
  else updateCount();
});
if (edition) installRound(edition, entries);
restore(true);
route();
