// The pure half of tools/night/page.mjs: what a lane's REPORT.md says (sections, list items, the calls with
// their recommendation), trimmed but verbatim; which of its takes go on the page; the ffmpeg lines; the budget;
// and the page itself (one self-contained index.html beside v/, relative paths, no external request).
// Structure and style follow the director's hand-made page (gtai-n39/page-ref): a top band, one card per lane
// (media left, verdict / what the player gets / still weak / calls right), shared calls, a copy-verdict button.

/** [{level, title, body}] of a markdown text; `#` lines inside a code fence are not headings. The text before
 *  the first heading is the section with level 0. */
export function sections(md) {
  const out = [{ level: 0, title: '', lines: [] }];
  let fence = false;
  for (const line of String(md ?? '').replace(/\r\n/g, '\n').split('\n')) {
    if (/^\s*```/.test(line)) fence = !fence;
    const m = !fence && /^(#{1,4})\s+(.*?)\s*#*$/.exec(line);
    if (m) out.push({ level: m[1].length, title: m[2], lines: [] });
    else out.at(-1).lines.push(line);
  }
  return out.map((s) => ({ level: s.level, title: s.title, body: s.lines.join('\n').trim() }));
}

/** The first section whose title matches, with the sub-sections under it folded into its body. */
export function sectionOf(secs, re) {
  const i = secs.findIndex((s) => s.level > 0 && re.test(s.title));
  if (i < 0) return null;
  const parts = [secs[i].body];
  for (let j = i + 1; j < secs.length && secs[j].level > secs[i].level; j++) parts.push(secs[j].body);
  return { title: secs[i].title, body: parts.join('\n\n').trim() };
}

/** The markdown of the first section whose title matches `re`, its sub-sections included and its heading made the
 *  h1 (a later round's `## Round 4` read as a report of its own); null when the report has none. */
export function sectionText(md, re) {
  const out = [];
  let fence = false;
  let level = 0;
  for (const line of String(md ?? '').replace(/\r\n/g, '\n').split('\n')) {
    if (/^\s*```/.test(line)) fence = !fence;
    const m = !fence && /^(#{1,4})\s+(.*?)\s*#*$/.exec(line);
    if (!level) { if (m && re.test(m[2])) { level = m[1].length; out.push(`# ${m[2]}`); } continue; }
    if (m && m[1].length <= level) break;
    out.push(line);
  }
  return level ? out.join('\n') : null;
}

/** Inline markdown to plain text: bold, emphasis and links go, `code` stays (the page shows it as code). */
export const plain = (s) => String(s ?? '').replace(/\*\*([^*]+)\*\*/g, '$1').replace(/(^|[\s(])\*([^*\s][^*]*)\*(?=[\s).,;:]|$)/g, '$1$2')
  .replace(/\[([^\]]+)\]\([^)]+\)/g, '$1').replace(/\s+/g, ' ').trim();

/** The list items of a section body (bullets or numbers, continuation lines joined); with no list, its
 *  paragraphs. Tables, code fences and quoted commands are left out. */
export function items(body) {
  const list = [];
  const paras = [];
  let cur = null;
  let para = [];
  let fence = false;
  const endPara = () => { if (para.length) paras.push(para.join(' ')); para = []; };
  for (const raw of String(body ?? '').split('\n')) {
    if (/^\s*```/.test(raw)) { fence = !fence; cur = null; endPara(); continue; }
    if (fence || /^\s*\|/.test(raw)) { cur = null; endPara(); continue; }
    const m = /^\s{0,3}(?:[-*]|\d+[.)])\s+(.*)$/.exec(raw);
    if (m) { endPara(); cur = [m[1]]; list.push(cur); continue; }
    if (!raw.trim()) { cur = null; endPara(); continue; }
    if (cur && /^\s+/.test(raw)) cur.push(raw.trim());
    else { cur = null; para.push(raw.trim()); }
  }
  endPara();
  return (list.length ? list.map((l) => l.join(' ')) : paras).map(plain).filter(Boolean);
}

/** The sentences of a text. A sentence ends at . ! ? followed by a space and a capital, a digit, a quote or a
 *  backtick: `0.9 s`, `sim_clock.gd` and `e.g. this` stay whole. */
export const sentences = (text) => plain(text).split(/(?<=[.!?][)"']?)\s+(?=[A-Z`"'(\[0-9])/).map((s) => s.trim()).filter(Boolean);

/** Whole sentences of `text` up to `max` characters; one sentence longer than that is cut at a word. */
export function trim(text, max = 260) {
  const t = plain(text);
  if (t.length <= max) return t;
  let out = '';
  for (const p of sentences(t)) { if ((out ? `${out} ${p}` : p).length > max) break; out = out ? `${out} ${p}` : p; }
  return out.length >= 40 ? out : `${t.slice(0, max).replace(/\s+\S*$/, '')} ...`;
}

/** The first sentence of a text; a short lead-in label (`Base.`, `King.`) takes the sentence after it along. */
export function firstSentence(text, max = 200) {
  let out = '';
  for (const p of sentences(text)) { out = out ? `${out} ${p}` : p; if (out.length >= 40) break; }
  return trim(out, max);
}

const REC = /\s*\b(?:I (?:would )?recommend|My recommendation|Recommendation|Recommended|Recommend|Rec)\b\s*:?\s*/i;

/** One item of "Calls for the owner" as [question, recommendation] (the recommendation may be ''). */
export function splitCall(item) {
  const t = plain(item);
  const m = REC.exec(t);
  if (!m) return [t, ''];
  const rec = t.slice(m.index + m[0].length).trim();
  return [t.slice(0, m.index).trim(), rec ? rec[0].toUpperCase() + rec.slice(1) : ''];
}

const TITLE = {
  plays: /how\b.*\b(plays?|looks?|drives?|fights?)\b.*\bnow\b|\bnow against the base\b|against the base$/i,
  weak: [/still[- ](mediocre|wrong|weak|feels? wrong|looks? stupid)|feels wrong/i, /cannot be read|weakest|honest/i, /got wrong/i],
  calls: /^calls for the owner/i,
  design: /design note/i,
  landed: /^what landed/i,
};

/** The list after an inline "Still weak:" lead line (`**Still weak:**`, `Still weak, honestly ranked:`), for a
 *  section that keeps it in its body; [] when there is none. */
export function inlineWeak(md) {
  const lines = String(md ?? '').replace(/\r\n/g, '\n').split('\n');
  const i = lines.findIndex((l) => /^\s*\**\s*still[- ]weak\b[^\n]*[:.]\**\s*$/i.test(l));
  if (i < 0) return [];
  const rest = [];
  for (const l of lines.slice(i + 1)) { if (/^#|^\*\*[^*]+\*\*/.test(l.trim()) && rest.some((x) => x.trim())) break; rest.push(l); }
  return items(rest.join('\n'));
}

/** A bold lead-in paragraph (`**How it plays now against the base** (...): text`), for reports that keep it inline. */
function boldBlock(md, re) {
  const paras = String(md ?? '').replace(/\r\n/g, '\n').split(/\n\s*\n/);
  const p = paras.find((x) => { const m = /^\*\*([^*]+)\*\*/.exec(x.trim()); return m && re.test(m[1]); });
  return p ? p.trim().replace(/^\*\*[^*]+\*\*\s*(?:\([^)]*\))?\s*:?\s*/, '') : null;
}

/** The last cell of every row of the first markdown table in a body (a "commit | what the player gets" table). */
export function tableRows(body) {
  const rows = String(body ?? '').split('\n').filter((l) => /^\s*\|/.test(l)).map((l) => l.trim().replace(/^\||\|$/g, '').split('|').map((c) => c.trim()));
  return rows.slice(1).filter((r) => !r.every((c) => /^:?-+:?$/.test(c))).map((r) => plain(r.at(-1))).filter(Boolean);
}

// Who wrote it and on what, the approvals, the standing disclaimers: true of every lane, so never what the player gets.
const META = /^(Night n\d+|Head\b|Lane\b|Branch\b|Worktree\b|Flag\b|See it\b|Everything (is behind|below is under)|Round \d|Gate status|What is still mediocre is said|Fresh session|A Claude|(Claude )?Opus \d|The owner approved|(Still )?nobody has played|Four approved actions|Seam:|Tooling, no game flag|and\b|\(|\d+\))/i;

/** What a REPORT.md gives the page: {title, verdict, got, weak, calls, sources}. Verbatim but trimmed; `sources`
 *  says where each field came from, so the person editing lanes.json knows what to check. */
export function readReport(md, { maxItems = 4 } = {}) {
  const secs = sections(md);
  const h1 = secs.find((s) => s.level === 1)?.title ?? '';
  const intro = items((secs.find((s) => s.level === 1) ?? secs[0]).body).flatMap(sentences).filter((p) => p.length > 20 && !META.test(p));
  const plays = sectionOf(secs, TITLE.plays);
  const inline = boldBlock(md, TITLE.plays);
  const design = sectionOf(secs, TITLE.design);
  const landed = sectionOf(secs, TITLE.landed);
  const weak = TITLE.weak.map((re) => sectionOf(secs, re)).find(Boolean) ?? null;
  const weakInline = weak ? [] : inlineWeak(md);
  const calls = sectionOf(secs, TITLE.calls);
  const sources = {};
  let got = [];
  // A heading that is the design note AND "how it plays now" opens with the note's bullets (what was wrong on
  // the base): the report's own opening says what the player gets better than those do.
  const mixed = plays && TITLE.design.test(plays.title) && intro.length >= 2;
  if (inline) { got = sentences(inline).filter((p) => !META.test(p)); sources.got = 'the bold "how it plays now" paragraph'; }
  else if (plays && items(plays.body).length && !mixed) { got = items(plays.body); sources.got = `"${plays.title}"`; }
  else if (intro.length >= 2) { got = intro; sources.got = 'the report\'s opening paragraph'; }
  else if (design && items(design.body).length) { got = items(design.body); sources.got = `"${design.title}"`; }
  else if (landed) { got = tableRows(landed.body).length ? tableRows(landed.body) : items(landed.body); sources.got = `"${landed.title}"`; }
  else {
    // A section made only of sub-sections, one per approved action or weakness: their titles say what was done.
    const heads = secs.filter((x) => x.level > 1 && /^(approved|weakness|\d+[.)]?\s)/i.test(x.title)).map((x) => plain(x.title));
    if (heads.length) { got = heads; sources.got = 'the titles of the sub-sections'; }
  }
  // A "Now: ..." item (n40's report shape: the design note, then how it plays now against main) is what the player
  // gets; the items before it say what was wrong on main. It goes first and gives the verdict.
  const NOW = /^(now|how it (plays|looks) now|today)\b\s*[:,-]\s*/i;
  const nowAt = got.findIndex((g) => NOW.test(g));
  const cap = (t) => t.charAt(0).toUpperCase() + t.slice(1);
  if (nowAt >= 0) { got = [cap(got[nowAt].replace(NOW, '')), ...got.filter((_, i) => i !== nowAt)]; sources.got += ', its "Now:" item first'; }
  // the FIRST colon: "n40 tooling: REPORT (Opus 5.5, 00:38-05:40)" is a report title, not a subtitle "40)"
  const subtitle = /^[^:\u00b7]*[:\u00b7]\s*(.+)$/.exec(h1)?.[1] ?? '';
  let verdict = '';
  if (subtitle && !/^(the )?report\b/i.test(subtitle.trim())) { verdict = plain(subtitle); sources.verdict = 'the report\'s title'; }
  else if (nowAt >= 0) { verdict = firstSentence(got[0]); sources.verdict = 'the first sentence of the "Now:" item'; }
  else if (got.length) { verdict = firstSentence(got[0]); sources.verdict = `the first sentence of ${sources.got}`; }
  else if (design) { verdict = firstSentence(items(design.body)[0] ?? ''); sources.verdict = `"${design.title}"`; }
  if (weak) sources.weak = `"${weak.title}"`;
  else if (weakInline.length) sources.weak = 'the "Still weak" list in the text';
  if (calls) sources.calls = `"${calls.title}"`;
  return {
    title: plain(h1), verdict,
    got: got.slice(0, maxItems).map((g) => trim(g, 300)),
    weak: (weak ? items(weak.body) : weakInline).slice(0, maxItems).map((g) => trim(g, 260)),
    calls: (calls ? items(calls.body) : []).filter((c) => !/^none\b/i.test(c)).map(splitCall).map(([q, r]) => [trim(q, 320), trim(r, 260)]),
    sources,
  };
}

const KIND = { mp4: 'video', webm: 'video', mov: 'video', mkv: 'video', avi: 'video', ogv: 'video', gif: 'video', png: 'img', jpg: 'img', jpeg: 'img', webp: 'img', txt: 'text', md: 'text' };
export const kindOf = (file) => KIND[String(file).split('.').pop().toLowerCase()] ?? null;

/** The takes of a lane that go on the page: its frames.json order (best first), files that exist, at most `max`. */
export function pickMedia(lane, frames, max = 3) {
  return frames.filter((f) => !f.missing && kindOf(f.file)).slice(0, max).map((f, i) => ({
    id: `${lane}-${i + 1}`, type: kindOf(f.file), src: f.file,
    caption: trim([f.title, f.what].filter(Boolean).join(': '), 220),
  }));
}

/** ffmpeg arguments: a clip inside 1280x720 (never enlarged), 30 fps, H.264, no audio, `seconds` at most. */
export const videoArgs = (src, dst, { crf = 27, seconds = 30 } = {}) => ['-y', '-v', 'error', '-i', src, '-t', String(seconds), '-an',
  '-vf', "scale='min(1280,iw)':'min(720,ih)':force_original_aspect_ratio=decrease:flags=lanczos,scale=trunc(iw/2)*2:trunc(ih/2)*2,fps=30",
  '-c:v', 'libx264', '-preset', 'slow', '-crf', String(crf), '-pix_fmt', 'yuv420p', '-movflags', '+faststart', '-threads', '4', dst];
export const posterArgs = (video, dst, at = 1) => ['-y', '-v', 'error', '-ss', String(at), '-i', video, '-frames:v', '1', '-q:v', '4', dst];
export const stillArgs = (src, dst) => ['-y', '-v', 'error', '-i', src, '-vf', "scale='min(1600,iw)':-2:flags=lanczos", '-frames:v', '1', '-q:v', '3', dst];

/** The CRF of the first pass, from what the cap leaves a second of film: measured on n39's 21 clips (285 s of
 *  inked top-down fights), 720p30 x264 `slow` needs about 2.2 Mbit/s at CRF 27 and half that every 6 CRF. A
 *  page that would not fit at 27 starts where it should fit, so the clips are encoded once, not twice. */
export function startCrf(seconds, capBytes, { at27 = 2.2e6, maxCrf = 36 } = {}) {
  if (!(seconds > 0)) return 27;
  const have = (capBytes * 8) / seconds;
  return have >= at27 ? 27 : Math.min(maxCrf, 27 + Math.ceil(6 * Math.log2(at27 / have)));
}

/** The CRF every clip is encoded at again when the page is over its cap, or null when it fits (or no clip is
 *  left to squeeze). One quality for the whole page: x264 halves its bitrate about every 6 CRF, so the step is
 *  6 * log2(clip bytes / the bytes the clips may have), rounded up, plus one for the miss. `files`:
 *  [{id, type, bytes, crf}]. */
export function nextCrf(files, capBytes, { maxCrf = 38 } = {}) {
  const total = files.reduce((a, f) => a + f.bytes, 0);
  const clips = files.filter((f) => f.type === 'video');
  if (total <= capBytes || !clips.length) return null;
  const clipBytes = clips.reduce((a, f) => a + f.bytes, 0);
  const room = Math.max(capBytes - (total - clipBytes), clipBytes / 8);
  const now = Math.max(...clips.map((f) => f.crf));
  const crf = Math.min(maxCrf, now + Math.max(1, Math.ceil(6 * Math.log2(clipBytes / room)) + 1));
  return crf > now ? crf : null;
}

const esc = (t) => String(t ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const rich = (t) => esc(t).replace(/`([^`]+)`/g, '<code>$1</code>');

const CSS = `:root{color-scheme:light dark;--bg:light-dark(#efe8da,#1d1c1a);--panel:light-dark(#fffaf0,#2a2926);--ink:light-dark(#1b1a18,#ece5d6);--mute:light-dark(#5e5a52,#a9a294);--rule:light-dark(#1b1a18,#4a4741);--ver:#e2461f;--good:light-dark(#1f6f5c,#5fc4a8)}
*{box-sizing:border-box;min-width:0}
body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.55 Inter,system-ui,"Segoe UI",sans-serif;overflow-x:clip}
.band{padding:clamp(24px,4vw,56px) max(5vw,16px);max-width:1340px;margin:0 auto}
h1,h2{font-family:Anton,Impact,"Arial Narrow Bold",sans-serif;font-weight:400;line-height:1.05;text-wrap:balance;margin:0 0 .4em;letter-spacing:.01em}
h1{font-size:clamp(34px,5vw,52px)}h2{font-size:clamp(28px,3.4vw,40px)}h3{font-size:17px;margin:1.1em 0 .3em}
.lede{font-size:17px;max-width:70ch}
.top{border-top:6px solid var(--rule)}
.lane{display:grid;grid-template-columns:minmax(0,1.35fr) minmax(0,1fr);gap:clamp(18px,3vw,40px);border-top:3px solid var(--rule);padding-top:22px;margin-top:40px}
@media(max-width:900px){.lane{grid-template-columns:minmax(0,1fr)}}
figure{margin:0;background:#111;border:2px solid var(--rule)}
video,figure img{display:block;width:100%;height:auto;background:#111}
figure pre{margin:0;border:0;max-height:420px;overflow:auto}
figcaption{background:var(--panel);color:var(--ink);font-size:14px;padding:6px 10px;border-top:2px solid var(--rule)}
.tabs{display:flex;flex-wrap:wrap;gap:6px;margin-bottom:8px}
.tabs button{font:600 14px Inter,system-ui,sans-serif;min-height:40px;padding:6px 12px;border:2px solid var(--rule);background:var(--panel);color:var(--ink);cursor:pointer}
.tabs button[aria-pressed=true]{background:var(--ink);color:var(--bg)}
button:focus-visible,input:focus-visible,textarea:focus-visible{outline:3px solid var(--ver);outline-offset:2px}
ul{padding-left:1.2em;margin:.3em 0}li{margin:.25em 0}
.weak li::marker{color:var(--ver)}
.verdict{border-left:6px solid var(--ver);padding:8px 14px;background:var(--panel);margin:10px 0}
.call{background:var(--panel);border:2px solid var(--rule);padding:12px 14px;margin:10px 0}
.call p{margin:0 0 8px}
.opts{display:flex;flex-wrap:wrap;gap:8px}
.opts label{display:flex;align-items:center;gap:6px;min-height:40px;padding:4px 10px;border:1px solid var(--rule);cursor:pointer;font-size:15px}
.opts input{width:18px;height:18px;accent-color:var(--ver)}
.rec{font-size:13px;color:var(--mute);margin-top:6px}
textarea{width:100%;min-height:70px;font:16px Inter,system-ui,sans-serif;padding:8px;border:2px solid var(--rule);background:var(--panel);color:var(--ink)}
.copy{font:700 16px Inter,system-ui,sans-serif;min-height:48px;padding:10px 20px;background:var(--ver);color:#fff;border:0;cursor:pointer}
code{font-size:14px;overflow-wrap:anywhere;background:var(--panel);padding:1px 4px}
pre{overflow-x:auto;background:var(--panel);border:1px solid var(--rule);padding:10px;font-size:13px}
.links{display:flex;flex-wrap:wrap;gap:6px 16px;font-weight:600}
.links a{color:var(--ink)}
.small{font-size:14px;color:var(--mute)}`;

export const OPTIONS = ['Yes / as recommended', 'No', 'Play first'];

function figure(m, hidden) {
  const body = m.type === 'video' ? `<video controls preload="none" playsinline muted loop poster="v/${esc(m.id)}.jpg" src="v/${esc(m.id)}.mp4"></video>`
    : m.type === 'img' ? `<img src="v/${esc(m.id)}.jpg" alt="${esc(m.caption)}" loading="lazy">` : `<pre>${esc(m.text ?? '')}</pre>`;
  return `<figure data-fig="${esc(m.id)}"${hidden ? ' hidden' : ''}>${body}<figcaption>${rich(m.caption)}</figcaption></figure>`;
}

const LABEL = { video: 'Film', img: 'Still', text: 'Table' };
const call = (key, [q, rec]) => `<div class="call" data-q="${esc(q)}"><p>${rich(q)}</p><div class="opts">${OPTIONS.map((o, i) => `<label><input type="radio" name="${esc(key)}" value="${i}">${esc(o)}</label>`).join('')}</div>${rec ? `<div class="rec">Recommendation: ${rich(rec)}</div>` : ''}</div>`;

function card(l) {
  const media = l.media ?? [];
  const tabs = media.length > 1 ? `<div class="tabs" role="group" aria-label="Media">${media.map((m, i) => `<button data-show="${esc(m.id)}" aria-pressed="${i === 0}">${LABEL[m.type]} ${i + 1}</button>`).join('')}</div>` : '';
  const list = (rows, cls) => (rows?.length ? `<ul${cls ? ` class="${cls}"` : ''}>${rows.map((g) => `<li>${rich(g)}</li>`).join('')}</ul>` : '<p class="small">Nothing in the report.</p>');
  return `<article class="lane" id="${esc(l.id)}" data-name="${esc(l.name)}">
<div><h2>${esc(l.name)}</h2><p class="small">${rich(l.who ?? '')}</p>
${tabs}${media.map((m, i) => figure(m, i > 0)).join('\n') || '<p class="small">No takes listed in this lane\'s frames.json.</p>'}</div>
<div><div class="verdict"><b>${rich(l.verdict ?? '')}</b></div>
<h3>What the player gets</h3>${list(l.got)}
<h3>Still weak</h3>${list(l.weak, 'weak')}
<h3>Calls</h3>${(l.calls ?? []).map((c, i) => call(`${l.id}-${i}`, c)).join('') || '<p class="small">No call for the owner.</p>'}
${l.report ? `<p class="small">Report: <code>${esc(l.report)}</code></p>` : ''}</div></article>`;
}

const SCRIPT = `{
const KEY=document.body.dataset.night+'-verdict',OPT=JSON.parse(document.body.dataset.options),$=s=>document.querySelector(s);
let saved={};try{saved=JSON.parse(localStorage.getItem(KEY)||'{}')}catch(e){}
const store=()=>{try{localStorage.setItem(KEY,JSON.stringify(saved))}catch(e){}};
for(const r of document.querySelectorAll('input[type=radio]'))if(saved[r.name]==r.value)r.checked=true;
document.addEventListener('click',e=>{const t=e.target.closest('.tabs button');if(!t)return;
 const card=t.closest('article');for(const f of card.querySelectorAll('figure')){const on=f.dataset.fig==t.dataset.show;f.hidden=!on;const v=f.querySelector('video');if(v){if(on)v.play().catch(()=>{});else v.pause()}}
 for(const x of t.parentNode.children)x.setAttribute('aria-pressed',x===t)});
document.addEventListener('change',e=>{if(e.target.type=='radio'){saved[e.target.name]=e.target.value;store()}});
const notes=$('#notes');notes.value=saved.notes||'';notes.addEventListener('input',()=>{saved.notes=notes.value;store()});
$('#copy').addEventListener('click',()=>{
 const line=c=>{const r=c.querySelector('input:checked');return '- '+c.dataset.q+' -> '+(r?OPT[r.value]:'(no answer)')};
 let t=document.body.dataset.night+' verdict\\n';
 for(const a of document.querySelectorAll('article.lane')){const cs=[...a.querySelectorAll('.call')];if(cs.length)t+='\\n'+a.dataset.name+'\\n'+cs.map(line).join('\\n')+'\\n'}
 const sh=[...document.querySelectorAll('#shared .call')];if(sh.length)t+='\\nThe night\\n'+sh.map(line).join('\\n')+'\\n';
 if(notes.value.trim())t+='\\nNotes\\n'+notes.value.trim()+'\\n';
 navigator.clipboard.writeText(t).then(()=>{$('#copied').textContent='Copied. Paste it into the session.'},()=>{$('#copied').textContent='Copy was blocked; select the text below instead.';let p=$('#fallback');if(!p){p=document.createElement('pre');p.id='fallback';$('#send').appendChild(p)}p.textContent=t});
});
}`;

/** The whole page from the lanes.json object. Media are `v/<id>.mp4|jpg` beside it; nothing is fetched from anywhere else. */
export function html(page) {
  const lanes = page.lanes ?? [];
  const shared = page.shared_calls ?? [];
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(page.title)}</title>
<style>
${CSS}
</style>
</head>
<body data-night="${esc(page.night)}" data-options="${esc(JSON.stringify(OPTIONS))}">
<section class="band top">
<h1>${esc(page.title)}</h1>
<p class="lede">${rich(page.lede ?? '')}</p>
${page.small ? `<p class="small">${rich(page.small)}</p>` : ''}
<div class="links">${lanes.map((l) => `<a href="#${esc(l.id)}">${esc(l.short ?? l.id)}</a>`).join('')}${shared.length ? '<a href="#shared">Calls for the night</a>' : ''}<a href="#send">Send verdict</a></div>
</section>
<section class="band" id="lanes">
<h2>The ${lanes.length} lanes</h2>
${page.lanes_note ? `<p class="small">${rich(page.lanes_note)}</p>` : ''}
${lanes.map(card).join('\n')}
</section>
<section class="band" id="shared"${shared.length || page.how_to_play?.length ? '' : ' hidden'}>
${shared.length ? `<h2>Calls for the night</h2>${shared.map((c, i) => call(`shared-${i}`, c)).join('')}` : ''}
${page.how_to_play?.length ? `<h3>How to play</h3><pre>${esc(page.how_to_play.join('\n'))}</pre>` : ''}
</section>
<section class="band" id="send">
<h2>Your verdict</h2>
<p>Pick an answer on each call, add notes, then copy the verdict and paste it into the session.</p>
<textarea id="notes" placeholder="Anything else: how it felt when you played it"></textarea>
<p><button class="copy" id="copy">Copy verdict</button> <span id="copied" class="small" role="status"></span></p>
</section>
<script>
${SCRIPT}
</script>
</body>
</html>
`;
}

/** Every URL the page would fetch from somewhere else, and every media path that is not relative: [] is the rule. */
export function externalRequests(text) {
  const out = [];
  for (const m of String(text).matchAll(/\b(?:src|href|poster|srcset|action)\s*=\s*"([^"]*)"/g)) if (/^(?:[a-z][a-z0-9+.-]*:|\/\/|\/|[A-Za-z]:[\\/])/.test(m[1]) || m[1].includes('..')) out.push(m[1]);
  for (const m of String(text).matchAll(/url\(\s*['"]?([^'")]+)/g)) out.push(m[1]);
  for (const m of String(text).matchAll(/@import\s+[^;]+/g)) out.push(m[0]);
  return out;
}
