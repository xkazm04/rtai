# Brief a1 (foes n33, Astra): dot-clip renderer for the enemy blind test

Wall clock: hard stop 60 minutes after you start; commit each finished part as soon as its checks pass,
the first commit by 25 minutes in. Report and END before the hard stop. Never end with work uncommitted.

## Why

The owner wants every enemy kind to fight its own way. Our test: from a 4 s clip of one enemy's
behaviour with its sprite replaced by a dot, can a judge name the kind? You build the renderer that turns
recorded tracks into those anonymised clips. A separate builder (in parallel, same worktree) writes the
Godot probe that produces the tracks; you never touch its files and you do NOT run Godot at all.

## Input format (fixed; the other builder writes exactly this)

```json
{"schema":"gtai.foes-tracks/1","seed":3,"profile":"average","tick_hz":60,"step":6,
 "props":[[cx,cy,w,h],...],            // static blocking rects of the street, metres (centre, size)
 "rivet":[[tick,x,y],...],              // every 6 ticks
 "foes":[{"uid":17,"kind":"riot_cop","spawn":120,"death":1840,   // death null if alive at the end
          "s":[[tick,x,y,cls,fx],...]}]} // every 6 ticks; cls one of flee|tell|fire|cover|flank|close|back|hold; fx 1 if it fired/struck in this 6-tick step
```
World axes: x along the street, y across; metres. Render top-down with +y down on screen.

## Build (Node ESM, no new npm dependency)

1. `tools/gauntlet/dot_clips.mjs` (CLI + exported pure functions) and `tools/gauntlet/dot_clips.test.mjs`
   (node:test, a synthetic fixture you generate in the test; no Godot, no real tracks needed).
2. `pickWindows(tracks[], {perKind, ticks: 240, nearM: 14, seed})`: per kind, up to `perKind` windows of
   240 ticks (4 s) where the subject foe is alive for the whole window and within `nearM` of Rivet at the
   window start; prefer windows from different foes and different seeds; deterministic for a given
   `seed` (use a small seeded PRNG of your own, e.g. mulberry32; never Math.random).
3. `renderWindow(tracks, foe, t0)` -> RGB frames. Camera: fixed for the window, 32 px per metre, 640 x 400
   px, centred on the mean of subject + Rivet positions over the window. Draw: ground dark grey
   (#2a2a2a), props as mid grey rects (#5a5a5a), Rivet as a white dot radius 0.6 m with a 1 px dark
   outline, the subject as a filled dot radius 0.45 m in neutral yellow-green (#b8c040, never blue, red,
   vermilion or teal), the other living foes as hollow grey rings radius 0.35 m (#909090), the subject's
   trail over the last 1 s as a thinner line in the same colour fading to 30 %, and in a step where
   `fx` is 1 a small amber flash (#f0a030, radius 0.25 m) offset 0.6 m from the subject toward Rivet.
   Positions between samples are linearly interpolated (frames at 10 fps = every 6 ticks is fine).
   NO text, kind name, class or uid on the image.
4. Outputs per window, under `--out=<dir>`: `clip_NN.mp4` (10 fps, 4 s, via ffmpeg at `C:/ffmpeg/bin/ffmpeg`
   if present: pipe raw rgb24 to `ffmpeg -f rawvideo -pix_fmt rgb24 -s 640x400 -r 10 -i - -pix_fmt yuv420p`;
   if ffmpeg is missing, skip the mp4 and say so) and `clip_NN.png`, a contact sheet of 8 panels (every
   0.5 s, 2 rows x 4, each panel the 640 x 400 frame scaled to 320 x 200, 4 px gaps) so a judge who
   cannot play video can read the motion. Number the clips in a shuffled order (seeded) so kinds are
   not grouped. Write `key.json` (`[{clip, kind, seed, uid, t0}]`) — the secret key — and
   `judge_sheet.md`: the list of clip files, plus the list of candidate kinds found in the input with a
   blank answer line per clip. PNG writing: write your own minimal encoder with node:zlib (see
   `tools/film/png.mjs` for the CRC/chunk pattern; that file only decodes).
5. CLI: `node tools/gauntlet/dot_clips.mjs --tracks=<file or dir of *.json> --out=<dir> [--per-kind=2]
   [--seed=1] [--kinds=a,b,...]`. Also `--score=<answers.json> --key=<key.json>`: prints named/total per
   kind and overall (answers format `[{clip, kind}]`), exit 0.

## Acceptance

- `node --test tools/gauntlet/dot_clips.test.mjs` green: covers window choice (alive whole window, near
  rule, determinism, spread over foes), interpolation, a rendered frame having the subject colour at the
  expected pixel and no subject colour elsewhere, PNG round-trip through `tools/film/png.mjs` `decodePng`,
  and the scorer.
- Run it once on your synthetic fixture into `build/n33/dot_clips_selftest/` and check one PNG by
  reading it back (its size, the dot where expected). Do not commit build/.
- `node tools/lint/lint.mjs` clean for your files (fix lint and format findings in your own edit and go on).
- Commit: `git add tools/gauntlet/dot_clips.mjs tools/gauntlet/dot_clips.test.mjs` then
  `git commit -m "n33 foes: dot_clips renderer for the kind blind test"`. The pre-commit hook may take ~12
  minutes on this shared machine; let it finish, never skip it.

## Owned files (allowlist)

`tools/gauntlet/dot_clips.mjs`, `tools/gauntlet/dot_clips.test.mjs`, `build/n33/dot_clips_selftest/**`.
Any other path: stop and report it as a NEED. Forbidden: `project/**`, `tools/gauntlet/kinds*`,
`JOURNAL.md`, `REPORT.md`, `docs/decisions.md`, `evidence/**`. No Godot runs. No amend, no rebase, no
stash, stage per path, never push.

## End

Report: files, the commit hash, test output summary, the CLI command line for real tracks, anything you
could not do. Then END.
