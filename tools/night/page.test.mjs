// The morning page (n39 round 2): what is read out of a REPORT.md, which takes go on the page, the ffmpeg lines,
// the budget, the page's markup, and the command end to end on a real throwaway repo with an injected ffmpeg.
// Run: node --test tools/night/page.test.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { main, ownCommits, playLines } from './page.mjs';
import { externalRequests, firstSentence, html, items, kindOf, pickMedia, plain, nextCrf, readReport, sectionOf, sections, sectionText, sentences, splitCall, startCrf, stillArgs, tableRows, trim, videoArgs } from './page_lib.mjs';

const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
const write = (root, rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };
const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };

const REPORT = `# n9 impact: hits that answer

**Flag:** \`--impact=on\`, also on under \`--n9=on\`.

**How it plays now against the base** (from film): the duel has two beats it did not have. The perfect parry
stops the frame for 0.15 s on a flare. In \`fx_impact.json\` every number is one row.

## Design note, in three lines

1. Filmed on the base: a parry gives a 10 px spark.
2. Chosen: answer every contact where it happens.

## What landed

| commit | what the player gets |
|---|---|
| \`abc1234\` | a held frame on a **perfect** parry |
| \`def5678\` | plating that lands and stays |

\`\`\`bash
# 0. not a heading
node tools/x.mjs
\`\`\`

## Ranking of the four (weakest first)

- Dent is the weakest.

## Where it is still mediocre, and why

- **Nobody pressed a button.** Every judgement here is from film.
- At 32 px/m the spray is still small
  (a 27 px flare) and sits on Rivet.

### A sub-heading

- The boss does not recoil.

## Calls for the owner

1. **Is the held frame the right length?** 9 ticks (150 ms). Recommendation: keep 9 for the
   first play; if it drags, drop it by 3.
2. Focus lines: keep or cut? Recommend: keep.
3. Which kinds ship. I recommend the winch first.
4. Should the star shrink?

## What I would do next

- More.
`;

test('sections: headings by level, a # inside a code fence is not one; sectionOf folds the sub-sections in', () => {
  const secs = sections(REPORT);
  assert.deepEqual(secs.filter((s) => s.level).map((s) => s.title), ['n9 impact: hits that answer', 'Design note, in three lines', 'What landed', 'Ranking of the four (weakest first)',
    'Where it is still mediocre, and why', 'A sub-heading', 'Calls for the owner', 'What I would do next']);
  const weak = sectionOf(secs, /still mediocre/i);
  assert.match(weak.body, /Nobody pressed[\s\S]*The boss does not recoil/);
  assert.equal(sectionOf(secs, /no such/), null);
});

test('items: bullets and numbers with their continuation lines; paragraphs when there is no list; tables and fences left out', () => {
  assert.deepEqual(items('- one\n  more of one\n- **two** `code`\n\ntrailing paragraph'), ['one more of one', 'two `code`']);
  assert.deepEqual(items('1. first\n   line two\n2) second'), ['first line two', 'second']);
  assert.deepEqual(items('A paragraph\nover two lines.\n\n| a | b |\n|---|---|\n| 1 | 2 |\n\n```\n- not an item\n```\nLast one.'), ['A paragraph over two lines.', 'Last one.']);
  assert.deepEqual(tableRows('| commit | what |\n|---|---|\n| `a` | a **held** frame |\n| `b` | plating |'), ['a held frame', 'plating']);
  assert.equal(plain('**Bold** and [a link](http://x.y/z) and *soft*  spaces'), 'Bold and a link and soft spaces');
});

test('sentences and trim: decimals, file names and code stay whole; whole sentences up to the limit', () => {
  assert.deepEqual(sentences('Servo winds up for 0.9 s. In `sim_clock.gd` it is one row. Done!'), ['Servo winds up for 0.9 s.', 'In `sim_clock.gd` it is one row.', 'Done!']);
  const long = 'The first sentence is here and it is long enough to stand alone. The second one would push it over the limit of the trim.';
  assert.equal(trim(long, 80), 'The first sentence is here and it is long enough to stand alone.');
  assert.equal(trim('short', 80), 'short');
  assert.match(trim('one enormous sentence without any stop that simply goes on and on past the limit we gave it here', 40), /^one enormous sentence without any stop \.\.\.$/);
  assert.equal(firstSentence('Base. Filmed wave 4: Rivet stands in the lane and shoots. More.'), 'Base. Filmed wave 4: Rivet stands in the lane and shoots.');
});

test('splitCall: the question and the recommendation, however the lane wrote it', () => {
  assert.deepEqual(splitCall('**Keep the stretch?** It is a cartoon. Recommend: keep.'), ['Keep the stretch? It is a cartoon.', 'Keep.']);
  assert.deepEqual(splitCall('Runners run past. Recommendation: keep (told, answerable).'), ['Runners run past.', 'Keep (told, answerable).']);
  assert.deepEqual(splitCall('Which kinds ship. I recommend the winch first.'), ['Which kinds ship.', 'The winch first.']);
  assert.deepEqual(splitCall('Should the star shrink?'), ['Should the star shrink?', '']);
});

test('readReport: the verdict, what the player gets, what is still weak and the calls, with where each came from', () => {
  const r = readReport(REPORT);
  assert.equal(r.title, 'n9 impact: hits that answer');
  assert.equal(r.verdict, 'hits that answer');
  assert.deepEqual(r.got, ['the duel has two beats it did not have.', 'The perfect parry stops the frame for 0.15 s on a flare.', 'In `fx_impact.json` every number is one row.']);
  assert.deepEqual(r.weak, ['Nobody pressed a button. Every judgement here is from film.', 'At 32 px/m the spray is still small (a 27 px flare) and sits on Rivet.', 'The boss does not recoil.'], 'the "still mediocre" section wins over a "weakest first" ranking');
  assert.deepEqual(r.calls, [['Is the held frame the right length? 9 ticks (150 ms).', 'Keep 9 for the first play; if it drags, drop it by 3.'], ['Focus lines: keep or cut?', 'Keep.'],
    ['Which kinds ship.', 'The winch first.'], ['Should the star shrink?', '']]);
  assert.deepEqual(r.sources, { got: 'the bold "how it plays now" paragraph', verdict: 'the report\'s title', weak: '"Where it is still mediocre, and why"', calls: '"Calls for the owner"' });
});

test('readReport: a report with no "how it plays" falls back to its opening, then the design note, then the commit table', () => {
  const opening = readReport('# n9 foes: REPORT\n\nThree new kinds are in the gauntlet. Each has a body-told attack.\n\n## Calls for the owner\n\nNone.\n');
  assert.deepEqual([opening.verdict, opening.got, opening.calls, opening.sources.got], ['Three new kinds are in the gauntlet.', ['Three new kinds are in the gauntlet.', 'Each has a body-told attack.'], [], 'the report\'s opening paragraph']);
  const design = readReport('# REPORT - n9 ghosts\n\nNight n9, 21:58 to 01:15.\n\n## Design note\n\n1. A soul is a one-press drop in the gauntlet today.\n');
  assert.deepEqual([design.got, design.sources.got], [['A soul is a one-press drop in the gauntlet today.'], '"Design note"']);
  const landed = readReport('# n9 tooling: report\n\n## What landed\n\n| commit | what |\n|---|---|\n| `a` | a faster lint |\n');
  assert.deepEqual(landed.got, ['a faster lint']);
  const mixed = readReport('# n9 foes: REPORT\n\nThree new kinds are in the gauntlet behind a flag. Each has two body-told attacks.\n\n## Design note, and how the street plays now\n\n- **Base.** Rivet stands in the lane and shoots.\n- **Chosen.** Three machines.\n');
  assert.deepEqual([mixed.got, mixed.sources.got], [['Three new kinds are in the gauntlet behind a flag.', 'Each has two body-told attacks.'], 'the report\'s opening paragraph'], 'a heading that is also the design note yields to the opening');
  assert.deepEqual(readReport('').got, []);
});

test('pickMedia: the lane\'s order, files that exist, kinds the page can show, at most three', () => {
  const frames = [{ file: 'a.mp4', title: 'A', what: 'first' }, { file: 'gone.mp4', title: 'G', what: '', missing: true }, { file: 'notes.docx', title: 'D', what: '' },
    { file: 'b.PNG', title: 'B', what: '' }, { file: 'c.txt', title: 'C', what: 'a table' }, { file: 'd.mp4', title: 'D', what: '' }];
  assert.deepEqual(pickMedia('gfx', frames), [{ id: 'gfx-1', type: 'video', src: 'a.mp4', caption: 'A: first' }, { id: 'gfx-2', type: 'img', src: 'b.PNG', caption: 'B' }, { id: 'gfx-3', type: 'text', src: 'c.txt', caption: 'C: a table' }]);
  assert.equal(pickMedia('gfx', frames, 1).length, 1);
  assert.deepEqual(['x.avi', 'x.gif', 'x.OGV', 'x.psd', 'x'].map(kindOf), ['video', 'video', 'video', null, null], 'anything ffmpeg can turn into a clip is one');
});

test('ffmpeg lines: a clip inside 1280x720 at 30 fps, H.264, no audio, 30 s at most; a still as jpg', () => {
  const v = videoArgs('in.mp4', 'out.mp4', { crf: 31 });
  assert.deepEqual([v[v.indexOf('-t') + 1], v[v.indexOf('-crf') + 1], v[v.indexOf('-c:v') + 1], v.at(-1)], ['30', '31', 'libx264', 'out.mp4']);
  assert.ok(v.includes('-an') && v[v.indexOf('-pix_fmt') + 1] === 'yuv420p');
  assert.match(v[v.indexOf('-vf') + 1], /min\(1280,iw\)':'min\(720,ih\)':force_original_aspect_ratio=decrease.*fps=30$/);
  assert.equal(stillArgs('in.png', 'out.jpg').at(-1), 'out.jpg');
});

test('nextCrf: null when the page fits; else one CRF for every clip from the size of the miss, never past 38', () => {
  const files = [{ id: 'a', type: 'video', bytes: 900, crf: 27 }, { id: 'b', type: 'video', bytes: 300, crf: 27 }, { id: 'c', type: 'img', bytes: 500, crf: 27 }, { id: 'd', type: 'video', bytes: 700, crf: 27 }];
  assert.equal(nextCrf(files, 5000), null);
  assert.equal(nextCrf(files, 1450), 27 + 7, 'clips are twice their room (1900 of 950): one halving is 6, plus one');
  assert.equal(nextCrf(files, 2300), 27 + 2, 'a small miss is a small step');
  assert.equal(nextCrf(files, 600), 38, 'the stills alone nearly fill it: the step is capped');
  assert.equal(nextCrf(files.map((f) => ({ ...f, crf: 38 })), 600), null, 'nothing left to squeeze: the command then fails over the cap');
  assert.equal(nextCrf([{ id: 'c', type: 'img', bytes: 500, crf: 27 }], 100), null);
});

test('startCrf: 27 when the cap leaves 2.2 Mbit a second of film; 6 CRF harder for every halving below that', () => {
  assert.equal(startCrf(100, 40e6), 27);
  assert.equal(startCrf(285, 36e6), 34, 'n39: 285 s for 36 MB is 1.0 Mbit/s');
  assert.equal(startCrf(145, 20e6), 33);
  assert.equal(startCrf(3000, 10e6), 36, 'capped');
  assert.equal(startCrf(0, 10e6), 27);
});

const PAGE = { schema: 'gtai.night-page/1', night: 'n9', title: 'Night n9 <ten> lanes', lede: 'See `--n9=on`.', small: '', how_to_play: ['& "godot.exe" --path C:\\x res://a.tscn -- --n9=on'], shared_calls: [['Merge into main?', 'After you played.']],
  lanes: [{ id: 'gfx', short: 'gfx', name: 'Gfx', who: '`n9-gfx` · 3 commit(s)', verdict: 'The street is drawn.', got: ['Cracks & puddles, see https://example.com/x'], weak: ['Rain is flat.'], calls: [['Keep the "dusk" sky?', 'Yes.']], report: 'docs/night/d/n9-gfx/REPORT.md',
    media: [{ id: 'gfx-1', type: 'video', src: 'C:/m/a.mp4', caption: 'A | B' }, { id: 'gfx-2', type: 'img', src: 'C:/m/b.png', caption: 'still' }, { id: 'gfx-3', type: 'text', src: 'C:/m/c.txt', caption: 'table', text: 'a < b' }] },
  { id: 'foes', short: 'foes', name: 'Foes', who: '', verdict: '', got: [], weak: [], calls: [], media: [] }] };

test('html: one card a lane with relative media, the calls as radios, shared calls, the copy button; text is escaped', () => {
  const text = html(PAGE);
  assert.match(text, /<title>Night n9 &lt;ten&gt; lanes<\/title>/);
  assert.match(text, /<article class="lane" id="gfx" data-name="Gfx">/);
  assert.match(text, /<video controls preload="none" playsinline muted loop poster="v\/gfx-1\.jpg" src="v\/gfx-1\.mp4"><\/video>/);
  assert.match(text, /<figure data-fig="gfx-2" hidden><img src="v\/gfx-2\.jpg" alt="still" loading="lazy">/);
  assert.match(text, /<figure data-fig="gfx-3" hidden><pre>a &lt; b<\/pre>/);
  assert.match(text, /<button data-show="gfx-1" aria-pressed="true">Film 1<\/button><button data-show="gfx-2" aria-pressed="false">Still 2<\/button><button data-show="gfx-3" aria-pressed="false">Table 3<\/button>/);
  assert.match(text, /<div class="call" data-q="Keep the &quot;dusk&quot; sky\?"><p>Keep the &quot;dusk&quot; sky\?<\/p>.*name="gfx-0" value="0">Yes \/ as recommended.*Recommendation: Yes\./);
  assert.match(text, /<p class="lede">See <code>--n9=on<\/code>\.<\/p>/);
  assert.match(text, /name="shared-0"/);
  assert.match(text, /id="copy"/);
  assert.match(text, /No takes listed in this lane/);
  assert.match(text, /<h3>How to play<\/h3><pre>&amp; &quot;godot\.exe&quot;/);
});

test('the page fetches nothing from anywhere else: a URL in a report is text, and a planted outside src is caught', () => {
  assert.deepEqual(externalRequests(html(PAGE)), []);
  assert.deepEqual(externalRequests('<link href="https://fonts.googleapis.com/css2?x" rel="stylesheet"><img src="v/a.jpg"><video poster="C:/m/a.jpg" src="../x.mp4"></video><a href="#gfx"></a><style>@import "x.css";a{background:url(http://x/y.png)}</style>'),
    ['https://fonts.googleapis.com/css2?x', 'C:/m/a.jpg', '../x.mp4', 'http://x/y.png', '@import "x.css"']);
});

/** A night `n9` with two lanes on real worktrees and a masters folder: {r, masters, a, b}. */
function night(t) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-page-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const root = join(dir, 'gtai');
  mkdirSync(root);
  git(root, 'init', '-q', '-b', 'main');
  git(root, 'config', 'user.email', 't@t'); git(root, 'config', 'user.name', 't'); git(root, 'config', 'commit.gpgsign', 'false');
  write(root, 'project/data/tables/launch_flags.json', JSON.stringify({ flags: { '--impact': { flag: '--impact', lane: 'n9-impact', default: 'off', status: 'live' } } }));
  git(root, 'add', '.'); git(root, 'commit', '-q', '-m', 'base');
  git(root, 'worktree', 'add', '-q', '-b', 'int-n9', join(dir, 'n9-int'));
  const lane = (name, folder) => { const path = join(dir, folder); git(root, 'worktree', 'add', '-q', '-b', `n9-${name}`, path); return path; };
  const a = lane('impact', 'n9-impact');
  const b = lane('squad', 'n8-krump');
  write(a, 'docs/night/2026-01-01/n9-impact/REPORT.md', REPORT);
  git(a, 'add', '.'); git(a, 'commit', '-q', '-m', 'n9(impact): the held frame'); git(a, 'commit', '-q', '--allow-empty', '-m', 'n9(impact): report');
  git(b, 'merge', '-q', '--no-edit', 'n9-impact');
  git(b, 'commit', '-q', '--allow-empty', '-m', 'n9(squad): slots');
  const masters = join(dir, 'masters');
  write(masters, 'impact/frames.json', JSON.stringify([{ file: 'parry.mp4', title: 'Parry', kind: 'before|after', note: 'the held frame' }, { file: 'stills.png', title: 'Stills', kind: 'final', shows: 'two frames' },
    { file: 'table.txt', title: 'Numbers', kind: 'final', what: 'the table' }, { file: 'fourth.mp4', title: 'Fourth', kind: 'final' }]));
  for (const f of ['parry.mp4', 'stills.png', 'fourth.mp4']) write(masters, `impact/${f}`, 'raw');
  write(masters, 'impact/table.txt', 'a  b\n1  2\n');
  return { dir, root, masters, a, b };
}

/** A stand-in ffmpeg: writes the last argument; a clip's size falls as its CRF rises. */
function fakeFfmpeg(calls, perCrf = 1000) {
  return (args) => { calls.push(args); const crf = args.includes('-crf') ? Number(args[args.indexOf('-crf') + 1]) : null; writeFileSync(args.at(-1), Buffer.alloc(crf === null ? 100 : Math.max(1, (40 - crf) * perCrf))); };
}

test('the command: lanes.json, index.html and v/ from the reports and the masters; a lane found by its branch, with its own commits', async (t) => {
  const n = night(t);
  const out = join(n.dir, 'page');
  const calls = [];
  const log = say();
  const tools = { run: fakeFfmpeg(calls), probe: () => 10, wait: async () => {} };
  assert.equal(await main(['--night=n9', `--out=${out}`, `--masters=${n.masters}`], { ...log, here: n.root, tools, howToPlay: () => ['play line'] }), 0, log.lines.join('\n'));
  const page = JSON.parse(readFileSync(join(out, 'lanes.json'), 'utf8'));
  assert.deepEqual(page.lanes.map((l) => [l.id, l.commits]), [['impact', 2], ['squad', 1]], 'squad stands on impact\'s commits and counts only its own');
  assert.equal(ownCommits(n.b, 'main', { branch: 'n9-squad', lane: 'squad' }, 'n9'), 1);
  const impact = page.lanes[0];
  assert.deepEqual([impact.verdict, impact.calls.length, impact.report, impact.who], ['hits that answer', 4, 'docs/night/2026-01-01/n9-impact/REPORT.md', '`n9-impact` · 2 commit(s) · `--impact`']);
  assert.deepEqual(impact.media.map((m) => [m.id, m.type]), [['impact-1', 'video'], ['impact-2', 'img'], ['impact-3', 'text']]);
  assert.equal(impact.media[2].text, 'a  b\n1  2');
  assert.ok(impact.media[0].src.endsWith('/impact/parry.mp4'));
  assert.deepEqual(page.lanes[1].sources, { report: 'NO REPORT.md in this lane\'s worktree' });
  assert.deepEqual(page.how_to_play, ['play line']);
  for (const f of ['index.html', 'v/impact-1.mp4', 'v/impact-1.jpg', 'v/impact-2.jpg', 'v/media.json']) assert.ok(existsSync(join(out, f)), f);
  assert.equal(calls.length, 3, 'a clip, its poster, a still');
  assert.match(log.lines.at(-1), /^page: OK: n9: 2 lane card\(s\), 4 call\(s\), 1 clip\(s\) and 1 still\(s\), 0\.0 MB of 40, 0 outside request\(s\); no text drafted for: squad; .*index\.html; edit .*lanes\.json and run again with --from=$/);
  assert.ok(log.lines.some((l) => /^page: note: squad: no REPORT\.md/.test(l)));

  // the human pass: edit the wording and the order, run again; nothing is encoded twice
  page.lanes[0].verdict = 'Hits finally answer.';
  page.lanes.reverse();
  page.lanes[1].media = [page.lanes[1].media[1], page.lanes[1].media[2]];
  writeFileSync(join(out, 'lanes.json'), JSON.stringify(page));
  const again = say();
  assert.equal(await main([`--from=${join(out, 'lanes.json')}`, `--out=${out}`], { ...again, here: n.root, tools }), 0, again.lines.join('\n'));
  assert.equal(calls.length, 3, 'the second run encoded nothing');
  const text = readFileSync(join(out, 'index.html'), 'utf8');
  assert.ok(text.indexOf('id="squad"') < text.indexOf('id="impact"'));
  assert.match(text, /<b>Hits finally answer\.<\/b>/);
  assert.equal(existsSync(join(out, 'v/impact-1.mp4')), false, 'the clip the edit dropped is removed from v/');
  assert.equal(JSON.parse(readFileSync(join(out, 'lanes.json'), 'utf8')).lanes[0].id, 'squad', '--from leaves the edited file as it is');

  // a first run may not write over the edited file
  const third = say();
  assert.equal(await main(['--night=n9', `--out=${out}`, `--masters=${n.masters}`], { ...third, here: n.root, tools, howToPlay: () => [] }), 2);
  assert.match(third.lines[0], /lanes\.json was edited since this tool wrote it: build from it with --from=.* or add --fresh to draft again/);
  assert.equal(JSON.parse(readFileSync(join(out, 'lanes.json'), 'utf8')).lanes[0].id, 'squad');
  const fresh = say();
  assert.equal(await main(['--night=n9', `--out=${out}`, `--masters=${n.masters}`, '--fresh'], { ...fresh, here: n.root, tools, howToPlay: () => [] }), 0, fresh.lines.join('\n'));
  assert.equal(JSON.parse(readFileSync(join(out, 'lanes.json'), 'utf8')).lanes[0].id, 'impact', 'drafted again');
  const kept = readdirSync(out).filter((x) => /^lanes\.edited-\d+\.json$/.test(x));
  assert.equal(kept.length, 1);
  assert.equal(JSON.parse(readFileSync(join(out, kept[0]), 'utf8')).lanes[0].id, 'squad', 'the person\'s file is kept');
  assert.equal(await main(['--night=n9', `--out=${out}`, `--masters=${n.masters}`], { ...say(), here: n.root, tools, howToPlay: () => [] }), 0, 'an untouched draft is drafted again without a word');
});

test('the command: over the cap every clip is encoded again at one harder CRF; still over is a FAIL that says so; usage errors are exit 2', async (t) => {
  const n = night(t);
  const out = join(n.dir, 'page');
  const calls = [];
  const log = say();
  const tools = { run: fakeFfmpeg(calls, 200000), probe: () => 0, wait: async () => {} };
  // one clip: 13 * 200 kB = 2.6 MB at CRF 27 against 1.75 MB of room: 6 * log2(1.49) = 3.4, up to 4, plus 1 = CRF 32 (1.6 MB)
  assert.equal(await main(['--night=n9', `--out=${out}`, `--masters=${n.masters}`, '--cap-mb=2'], { ...log, here: n.root, tools, howToPlay: () => [] }), 0, log.lines.join('\n'));
  assert.deepEqual(calls.filter((c) => c.includes('-crf')).map((c) => c[c.indexOf('-crf') + 1]), ['27', '32']);
  assert.ok(log.lines.some((l) => /^page: 2\.\d MB is over the cap: every clip again at CRF 32$/.test(l)), log.lines.join('\n'));
  const tight = say();
  assert.equal(await main(['--night=n9', `--out=${join(n.dir, 'tight')}`, `--masters=${n.masters}`, '--cap-mb=0.3'], { ...tight, here: n.root, tools, howToPlay: () => [] }), 1);
  assert.match(tight.lines.at(-1), /^page: FAIL: n9: /);
  assert.ok(tight.lines.some((l) => /^page: 0\.4 MB is over the 0\.3 MB cap$/.test(l)), tight.lines.join('\n'));
  assert.equal(await main(['--out=x'], { ...say(), here: n.root }), 2);
  assert.equal(await main(['--night=n9'], { ...say(), here: n.root }), 2);
  assert.equal(await main(['--night=nope', `--out=${out}`], { ...say(), here: n.root }), 2);
  assert.equal(await main([`--from=${join(n.masters, 'impact/frames.json')}`, `--out=${out}`], { ...say(), here: n.root }), 2);
});

test('the command: a take that cannot be encoded is named and fails the page; --no-media is a wording pass', async (t) => {
  const n = night(t);
  const log = say();
  const tools = { run: (args) => { if (args.at(-1).endsWith('.mp4')) { const e = new Error('x'); e.stderr = 'moov atom not found\n'; throw e; } writeFileSync(args.at(-1), 'j'); }, probe: () => 0, wait: async () => {} };
  assert.equal(await main(['--night=n9', `--out=${join(n.dir, 'p1')}`, `--masters=${n.masters}`], { ...log, here: n.root, tools, howToPlay: () => [] }), 1);
  assert.ok(log.lines.some((l) => /^page: impact-1: ffmpeg failed on .*parry\.mp4 \(moov atom not found\)$/.test(l)), log.lines.join('\n'));
  const quick = say();
  assert.equal(await main(['--night=n9', `--out=${join(n.dir, 'p2')}`, `--masters=${n.masters}`, '--no-media'], { ...quick, here: n.root, tools: { run: () => { throw new Error('encoded'); } }, howToPlay: () => [] }), 0);
  assert.match(quick.lines.at(-1), /no media \(--no-media\)/);
  assert.equal(existsSync(join(n.dir, 'p2', 'v')), false);
  assert.equal(JSON.parse(readFileSync(join(n.dir, 'p2', 'lanes.json'), 'utf8')).lanes[0].media.length, 3, 'lanes.json keeps the media a full run will encode');
  assert.doesNotMatch(readFileSync(join(n.dir, 'p2', 'index.html'), 'utf8'), /<video/);
});

test('playLines: the play page\'s lines for the tree, the night switched on by its umbrella', () => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-page-'));
  try {
    write(dir, 'project/data/tables/launch_flags.json', JSON.stringify({ flags: { a: { flag: '--n9', status: 'live', added: '2026-01-01', default: 'off', values: ['off', 'on'], note: 'night n9 umbrella: everything' } } }));
    write(dir, 'project/data/tables/bosses.json', JSON.stringify({ bosses: { king: { script: 'x' } } }));
    const lines = playLines(dir, { godot: () => ({ ok: true, bin: 'C:/g/godot_console.exe' }) });
    assert.equal(lines[0], '# Quest 1 in the city');
    assert.ok(lines.some((l) => /res:\/\/dev\/arena\/arena\.tscn -- --boss=king .*--n9=on$/.test(l)), lines.join('\n'));
    assert.ok(lines.every((l) => l.startsWith('#') || l.includes('--position 0,1440')));
  } finally { rmSync(dir, { recursive: true, force: true }); }
});

test('a later round\'s page: --section reads only that section of each report, --since leaves out older takes, --base counts from it', async (t) => {
  const n = night(t);
  const r4 = `${REPORT}\n## Round 4\n\nThe parry now lands on every boss. The reel holds one beat longer.\n\n### Still weak\n\n- The King's reel is long.\n\n### Calls for the owner\n\n1. Keep the beat? Recommendation: keep it.\n\n## Round 1 notes\n\n- old stuff\n`;
  write(n.a, 'docs/night/2026-01-01/n9-impact/REPORT.md', r4);
  git(n.a, 'add', '.'); git(n.a, 'commit', '-q', '-m', 'n9(impact): round 4 report');
  const old = (Date.now() - 3 * 3600000) / 1000;
  for (const f of ['parry.mp4', 'table.txt']) utimesSync(join(n.masters, 'impact', f), old, old);
  const out = join(n.dir, 'page-r4');
  const log = say();
  const tools = { run: fakeFfmpeg([]), probe: () => 10, wait: async () => {} };
  const since = new Date(Date.now() - 3600000).toISOString();
  assert.equal(await main(['--night=n9', `--out=${out}`, `--masters=${n.masters}`, '--section=Round 4', `--since=${since}`, '--base=n9-impact~1'], { ...log, here: n.root, tools, howToPlay: () => [] }), 0, log.lines.join('\n'));
  const [impact, squad] = JSON.parse(readFileSync(join(out, 'lanes.json'), 'utf8')).lanes;
  assert.deepEqual(impact.got, ['The parry now lands on every boss.', 'The reel holds one beat longer.']);
  assert.deepEqual(impact.weak, ['The King\'s reel is long.']);
  assert.deepEqual(impact.calls, [['Keep the beat?', 'Keep it.']]);
  assert.equal(impact.sources.section, '"Round 4" only');
  assert.deepEqual(impact.media.map((m) => m.src.split('/').pop()), ['stills.png', 'fourth.mp4'], 'the takes older than --since are left out');
  assert.equal(impact.sources.media, '2 take(s) older than --since left out');
  assert.equal(impact.commits, 1, 'counted from --base');
  assert.ok(log.lines.some((l) => /^page: draft impact +\["Round 4" only\] verdict/.test(l)), log.lines.join('\n'));
  assert.equal(squad.sources.report, 'NO REPORT.md in this lane\'s worktree');
  assert.equal(sectionText('# R\n## Round 4 (verdict)\ntext\n### Sub\nmore\n## Next\nno', /^Round 4\b/), '# Round 4 (verdict)\ntext\n### Sub\nmore');
  assert.equal(sectionText('# R\n## Round 3\n', /^Round 4\b/), null);
  assert.equal(await main(['--night=n9', `--out=${out}`, '--since=later'], { ...say(), here: n.root, tools }), 2);
});

test('readReport on round sections: an inline "Still weak:" list, a "still-weak" heading, sub-section titles as the gets, meta lines left out', () => {
  const inline = readReport('# Round 4 (verdict)\n\nFresh session on `int-n39`. The owner approved every call. The parry lands on every boss now. The reel reads.\n\n**1. A thing.** Text.\n\n**Still weak:**\n- The King is slow.\n- The rim is thin.\n\n**Takes:** none\n');
  assert.deepEqual(inline.weak, ['The King is slow.', 'The rim is thin.']);
  assert.equal(inline.sources.weak, 'the "Still weak" list in the text');
  const opening = readReport('# Round 4\n\nFresh session on `int-n39`. The owner approved every call. The parry lands on every boss now. The reel reads at play speed.\n');
  assert.deepEqual(opening.got, ['The parry lands on every boss now.', 'The reel reads at play speed.'], 'who wrote it and the approvals are not what the player gets');
  const subs = readReport('# Round 4 (the verdict)\n\n### Approved action 1: a pinned car is a fight on foot\n\ntext\n\n### Approved action 2: the traffic thins\n\ntext\n\n### The still-weak list\n\n- A box that holds.\n\n### See it\n\nx\n');
  assert.deepEqual(subs.got, ['Approved action 1: a pinned car is a fight on foot', 'Approved action 2: the traffic thins']);
  assert.deepEqual(subs.weak, ['A box that holds.']);
});

test('readReport: a "Now:" item is what the player gets and gives the verdict; the note on main stays after it', () => {
  const md = '# n40 foes: REPORT\n\n## Design note (three lines) and how it plays now\n\n- On main a broken kind froze in its drawing.\n- Chosen: four DOWN cards.\n- Now: a parried kind slumps in its own drawing. It gets up through its recoil.\n\n## Still weak\n\n- Nobody has played it.\n';
  const r = readReport(md);
  assert.equal(r.verdict, 'A parried kind slumps in its own drawing.');
  assert.deepEqual(r.got.map((g) => g.slice(0, 24)), ['A parried kind slumps in', 'On main a broken kind fr', 'Chosen: four DOWN cards.']);
  assert.match(r.sources.got, /its "Now:" item first$/);
  assert.equal(readReport('# x: REPORT\n\n## How it plays now\n\n- Faster.\n').verdict, 'Faster.', 'no "Now:" item: as before');
  assert.equal(readReport('# n40 tooling: REPORT (Opus 5.5, 00:38-05:40)\n\n## Design note\n\n- Now: it fits.\n').verdict, 'It fits.', 'a time in the title is no subtitle');
});
