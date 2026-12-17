// Inlined next to roundup_ui.mjs in the standalone offline viewer.
// Keep both shots at native aspect and show the actual source frame numbers.
function comparison(run, screen, caption, back) {
  const { before, after, split } = run.compare;
  const shot = (image, name) => `<figure><img alt="${html(name)}" src="${html(image)}">
    <figcaption>${html(name)}</figcaption></figure>`;
  const prior = before.title || (before.tick ? 'Previous · ' + before.tick : 'First concept');
  const latest = after.title || ('Current · ' + after.tick);
  screen.innerHTML = `<div class="compare${split ? ' beside' : ''}">
    ${shot(before.image, prior)}${shot(after.image, latest)}
    ${split ? '' : '<input type="range" min="0" max="100" value="50" aria-label="Reveal earlier frame"><div class="divider"></div>'}
  </div>`;
  caption.innerHTML = `<button id="restore" class="link">← Back to run</button>
    <div class="actions">${external(before.image, prior)}${external(after.image, latest)}</div>`;
  $('#restore').onclick = back;
  const slider = screen.querySelector('input');
  if (slider) {
    slider.oninput = () => slider.parentElement.style.setProperty('--reveal', slider.value + '%');
    slider.focus({ preventScroll: true });
  }
}

function frameLabel(time) {
  const ms = Math.max(0, Math.round(time * 1000));
  return clock(ms / 1000) + '.' + String(ms % 1000).padStart(3, '0');
}

function offerLoop(anchor, show) {
  const button = document.createElement('button');
  button.id = 'loop-still';
  button.className = 'link';
  button.textContent = 'Loop at ½×';
  button.onclick = () => {
    show();
    const video = $('#player');
    const start = () => {
      if (!video.isConnected) return;
      video.playbackRate = .5;
      $('#repeat').click();
    };
    if (video.readyState >= 2) start();
    else video.addEventListener('loadeddata', start, { once: true });
    video.preload = 'auto';
  };
  anchor.after(button);
}

// Repeat two seconds around a contact without playing into the next fight.
// The native scrubber stays available. A seek outside the window releases it.
function replayWindow(button, video) {
  let segment = null;
  let raf = 0;
  function release() {
    cancelAnimationFrame(raf);
    segment = null;
    button.setAttribute('aria-pressed', 'false');
    button.title = 'Repeat two seconds around the current frame';
  }
  function watch() {
    if (!segment || !video.isConnected) return release();
    if (video.paused || video.seeking) return;
    if (video.currentTime >= segment.end) video.currentTime = segment.start;
    else raf = requestAnimationFrame(watch);
  }
  function resume() {
    cancelAnimationFrame(raf);
    if (segment) raf = requestAnimationFrame(watch);
  }
  function playAgain() {
    if (!segment || !video.isConnected) return;
    video.currentTime = segment.start;
    video.play().catch(() => { if (video.isConnected) release(); });
    resume();
  }
  video.addEventListener('playing', resume);
  video.addEventListener('ended', playAgain);
  video.addEventListener('seeking', () => {
    if (segment && (video.currentTime < segment.start - .002 || video.currentTime > segment.end + .002)) release();
  });
  video.addEventListener('seeked', resume);
  function playSegment(center) {
    if (!Number.isFinite(video.duration)) return;
    const kit = video.getAttribute('src') === 'servo/weapons.mp4';
    const floor = kit ? Math.min(12, Math.floor(center / 6) * 6) : 0;
    const ceil = kit ? floor + 6 : video.duration;
    const start = Math.max(floor, Math.min(center - 1, ceil - 2));
    segment = { start, end: Math.min(start + 2, ceil) };
    button.setAttribute('aria-pressed', 'true');
    button.title = 'Stop repeating ' + frameLabel(start) + ' – ' + frameLabel(segment.end);
    playAgain();
  }
  button.onclick = () => segment ? release() : playSegment(video.currentTime);
  release();
  return time => {
    const ready = () => {
      if (!video.isConnected) return;
      video.playbackRate = .5;
      playSegment(time);
    };
    if (video.readyState) ready();
    else video.addEventListener('loadedmetadata', ready, { once: true });
  };
}

function cuePanel(bar, groups, playMoment) {
  const panel = document.createElement('details');
  panel.className = 'cuePanel';
  panel.innerHTML = '<summary>Inspect attacks at ½×</summary><div class="cueChoices">' +
    groups.map(group => '<button aria-pressed="false">' + html(group.name) + ' · ' + group.marks.length + '</button>').join('') +
    '</div><div class="cueNav" hidden><button aria-label="Previous event">‹</button><output></output><button aria-label="Next event">›</button></div>';
  bar.append(panel);
  const choices = [...panel.querySelectorAll('.cueChoices button')];
  const nav = panel.querySelector('.cueNav');
  let group, index;
  function show(next) {
    index = (next + group.marks.length) % group.marks.length;
    const { tick, gap } = group.marks[index];
    const time = (tick - 1) / 60;
    nav.hidden = false;
    nav.querySelector('output').textContent = group.name + ' ' + (index + 1) + ' / ' + group.marks.length +
      ' · ' + frameLabel(time) + ' · ' + gap.toFixed(1) + ' m apart';
    playMoment(time);
  }
  choices.forEach((b, i) => {
    b.onclick = () => {
      for (const button of choices) button.setAttribute('aria-pressed', b === button);
      const next = groups[i];
      if (next === group) return show(index + 1);
      group = next;
      show(0);
    };
  });
  nav.firstElementChild.onclick = () => show(index - 1);
  nav.lastElementChild.onclick = () => show(index + 1);
}

function playback(bar, video, cues) {
  bar.innerHTML = `<div class="transport">
    <div><button data-delta="-1" aria-label="Previous frame">−1f</button>
    <output>0:00.000</output>
    <button data-delta="1" aria-label="Next frame">+1f</button></div>
    <div><button id="repeat" aria-pressed="false">Loop 2s</button></div>
    <div aria-label="Playback speed">${[.25, .5, 1].map(n =>
      '<button data-rate="' + n + '" aria-pressed="' + (n === 1) + '">' + n + '×</button>').join('')}</div>
  </div>`;
  const playMoment = replayWindow(bar.querySelector('#repeat'), video);
  if (cues?.length) cuePanel(bar, cues, playMoment);
  const speeds = bar.querySelectorAll('[data-rate]');
  const time = bar.querySelector('output');
  const current = () => { time.textContent = frameLabel(video.currentTime); };
  video.ontimeupdate = current;
  video.onseeked = current;
  video.onratechange = () => {
    for (const b of speeds) b.setAttribute('aria-pressed', Number(b.dataset.rate) === video.playbackRate);
  };
  for (const b of speeds) b.onclick = () => { video.playbackRate = Number(b.dataset.rate); };
  for (const b of bar.querySelectorAll('[data-delta]')) {
    b.onclick = () => {
      if (!Number.isFinite(video.duration)) return;
      video.pause();
      $('#start')?.remove();
      const last = Math.round(video.duration * 60) - 1;
      const frame = Math.floor(video.currentTime * 60 + .0001) + Number(b.dataset.delta);
      video.currentTime = (Math.max(0, Math.min(last, frame)) + .005) / 60;
      current();
    };
  }
}

function journal(pages, show, caption) {
  function turn(index) {
    show(pages[index]);
    const menu = document.createElement('div');
    menu.className = 'tabs journal';
    menu.innerHTML = pages.map((p, i) =>
      `<button data-page="${i}" aria-pressed="${index === i}">${html(p.title)}</button>`).join('');
    for (const btn of menu.children) btn.onclick = () => turn(Number(btn.dataset.page));
    caption.append(menu);
  }
  turn(pages.length - 1);
}

function installRound(edition, entries) {
  document.querySelector('.date').textContent = edition.date;
  if (entries.some(row => row.updated && row.runs.some(run => run.frames[0]?.large))) {
    const link = document.createElement('a');
    link.href = '#prints';
    link.textContent = '4K';
    link.title = 'HUD-free stills';
    document.querySelector('nav a').after(link);
  }
}

// Load a single set at a time. Each uncompressed source is 3840 × 2160.
function printRoom(entries, root) {
  const sets = entries.filter(row => row.updated).map(row => {
    const run = row.runs.find(r => r.stats && r.frames[0]?.large);
    return run && { row, run };
  }).filter(Boolean);
  const match = location.hash.split('/')[1];
  const { row, run } = sets.find(p => p.row.id === match) || sets[0];
  const tabs = sets.map(({ row: item }) => `<a href="#prints/${item.id}"
    ${row === item ? 'aria-current="true"' : ''}>${html(item.name)}</a>`);
  root.innerHTML = `<div class="lead">
    <div><h1>4K stills</h1><p>HUD-free gameplay · 3840 × 2160 · Open a frame for the full PNG</p></div>
    <a class="return" href="#${row.id}/${row.runs.indexOf(run)}">Watch ${html(row.name)} →</a></div>
    <div class="tabs">${tabs.join('')}</div>
    <div class="printGrid">${run.frames.map(f =>
      `<a href="${html(f.large)}" target="_blank" rel="noopener">
        <img loading="lazy" decoding="async" alt="" src="${html(f.large)}">
        <span>${html(f.label)} ↗</span><small>${frameLabel((f.tick - 1) / 60)}</small></a>`).join('')}</div>`;
}

function liveCompare(run, frame, screen, caption, back) {
  const button = document.createElement('button');
  button.className = 'link';
  button.id = 'graphics';
  button.textContent = 'Play vs film';
  button.onclick = () => {
    const scale = Number(run.scale.toFixed(2));
    const before = { image: frame.live, title: 'Play · ' + scale + '×' };
    const after = { image: frame.image, title: 'Film · 2×' };
    comparison({ compare: { before, after } }, screen, caption, back);
    $('#restore').textContent = '← Back to still';
    screen.querySelector('input').setAttribute('aria-label', 'Reveal play settings');
  };
  caption.querySelector('.actions').prepend(button);
}

function timingInspector(root, entries) {
  const tests = entries.filter(row => row.updated).flatMap(row => row.runs.flatMap((run, ix) => {
    if (!run.stats) return [];
    const name = row.name + (row.boss ? ' · ' + run.label : '');
    return [{ name, target: row.id + '/' + ix, run }];
  }));
  const section = document.createElement('section');
  section.className = 'timing';
  section.innerHTML = `<div class="split">
      <h2>Live frame times</h2>
      <select aria-label="Timing run">${tests.map((t, i) => '<option value="' + i + '">' + html(t.name) + '</option>').join('')}</select>
    </div>
    <div class="key"><span>Median</span><span>Peak</span><span>Peak ≥25 ms</span></div>
    <div class="bars" aria-hidden="true"></div>
    <input type="range" min="0" step="1" aria-label="Inspect a second of the live run">
    <div class="split"><output></output><a>View recording →</a></div>
    <p>Each bar covers up to one second of live play. Move along the chart to inspect timing. The recording came from a separate pass.</p>`;
  root.querySelector('.scroll').after(section);
  const selector = section.querySelector('select');
  const graph = section.querySelector('.bars');
  const slider = section.querySelector('input');
  const requested = location.hash.slice('#data/'.length);
  const index = tests.findIndex(t => t.target === requested);
  selector.value = String(Math.max(0, index));
  function display() {
    const { run, target } = tests[Number(selector.value)];
    const series = run.trace;
    const max = Math.max(25, run.stats.ms_peak);
    graph.innerHTML = series.map(s =>
      `<div class="${s.late ? 'late' : ''}" style="height:${100 * s.peak / max}%"><i style="height:${100 * s.typical / s.peak}%"></i></div>`
    ).join('');
    section.querySelector('a').href = '#' + target;
    let selected;
    function inspect(i) {
      selected?.classList.remove('inspected');
      selected = graph.children[i];
      selected.classList.add('inspected');
      const s = series[i];
      const label = `${clock(s.second)} · ${s.frames} intervals · median ${s.typical.toFixed(1)} ms · peak ${s.peak.toFixed(1)} ms · ${s.late} ≥25 ms`;
      slider.value = String(i);
      slider.setAttribute('aria-valuetext', label);
      section.querySelector('output').textContent = label;
    }
    function hover(event) {
      const area = graph.getBoundingClientRect();
      inspect(Math.min(series.length - 1, Math.max(0, Math.floor(series.length * (event.clientX - area.left) / area.width))));
    }
    graph.onpointermove = e => { if (e.pointerType === 'mouse') hover(e); };
    graph.onpointerdown = hover;
    slider.max = String(series.length - 1);
    slider.oninput = () => inspect(Number(slider.value));
    inspect(series.findIndex(s => s.peak === run.stats.ms_peak));
  }
  selector.onchange = display;
  display();
}
