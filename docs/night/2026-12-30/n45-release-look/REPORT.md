# n45 release-look: report

No switch: a lint check, a tool and one plain mend. Worked 03:34 to 04:57 on 31 December 2026.

## Now against before
1. Lint names an `assert` that does work, by file and line. The one there was (`project/features/bosses/kronk/kronk_cult_edge.gd`) is mended.
2. The release build has been played: menu, city, two minutes of gauntlet with a bot, Kronk, a car. At the ticks compared it draws the same picture as the editor's build, pixel for pixel.
3. One command starts either build the same way, with keys, stills and times: `tools/export/look.mjs`.

## What was expected, and whether it held
- *Something is missing or looks different:* no. The pack holds every file it should, and no error appears in its log that the editor's build does not print too.
- *It is slower:* no, it starts sooner and has fewer long frames. But it has a fault of its own: on a 60 Hz screen nothing holds its picture rate (below).

## Earlier work found and used
judge-kit had named the Kronk line. crash-trace: the car drawings. `docs/decisions.md`: EXP-04 (a release template refuses a scene argument), perf/f19-mailbox, L10 and P-3 (the frame limiter).

## Measured
Same computer, 1280 x 720, 60 Hz screen, no sound; other builders were running, so times are rough. One run each unless said.

| | editor's build | release build |
|---|---|---|
| start of the engine to the first picture of the menu | 14.0 s | 5.7 s |
| to the first step in the city | 16.0 to 17.0 s (3 runs) | 7.4 s |
| to the first step of the gauntlet | 16.9 s | 6.1 s |
| gauntlet, 122 s, seed 1, bot average: frames over 25 ms | 44 | 11 |
| the same: worst frame (while loading) | 126 ms | 166 ms |
| middle frame: menu / city / gauntlet | 16.7 / 16.7 / 16.7 ms | 0.5 / 5 / 5.3 ms |
| Kronk seed 3, ticks 1500 and 1560, `--n45=on` | | identical (SSIM 1.0) |
| gauntlet seed 1, ticks 2400 and 2460, normal start | | identical (SSIM 1.0) |

The editor's time counts from its first line of text, the release's from the start of the process. The first release start after the export was not kept (cut off while it waited for its turn), so a truly cold start is not measured.

**Size:** exe 1,546 MB, native library 0.5 MB. In November the showcase exe was 236 MB. Of 1,435 MB in the pack 767 are characters, 161 `dev/` (149 of them `dev/field`), 132 city, 113 souls. Without `dev/` about 1,270 MB: over the 1 GB a pack may have (EXP-02).

**The cars:** all nine kinds have their in-between drawings in every look the probe took. The turntable shows seven of them turning. In the city 110 of 120 s were spent in a car, 15 of 16 headings, no crash.

## Found, not mine
1. **On a 60 Hz screen the release build draws without a limit:** about 2,000 pictures a second in the menu, 200 in the city; the editor's build holds 60. `project/boot/frame_cap.gd` sets no limiter there because "vsync alone paces it", and under mailbox vsync it does not. A player has a loud graphics card in a menu. Mend: set the limiter at the tick rate whenever vsync is mailbox. Why the editor's build is held I did not find out; I have not tried the mend.
2. **A release export by the documented command is refused today:** `node tools/export/check_baked.mjs` fails in `n45-int` as well, all 256 city files are of generator v39 (code v40). `node tools/dev/run.mjs res://dev/bake_city.gd` mends it in 20 s a tree. The game says nothing about it.
3. **4.5 to 5.5 s pass before the first picture of any release scene:** everything the first autoloads name is loaded then, 107 textures and `prologue.scn` among them (`--headless --verbose`).
4. **The preset for the shop (`windows-steam`) starts in the middle of a crossing:** `boot/main.tscn` has no title, no menu, no way to a fight mode. Seen by starting that scene, not by exporting that preset. It also leaves out the baked city, like `windows-dev`, `windows-slice` and `linux-dev`; the game makes it anew, and in the editor's build I saw no difference in time. I changed no preset.
5. Three asserts in `project/dev/car_manners/` (`yield_film.gd:35`, `yield_probe.gd:57` and `:58`) connect signals: those probes count nothing in a release build.

## When the engine dies in a release build
Felled on purpose (exit 3221225501): the window is gone, no message. `user://logs/godot.log` ends with the error line and has no backtrace. The next start says nothing either. Needed, in this order:
- a file written at the start and removed at a clean end; if it is still there, the menu says so and names the log's folder;
- the `Log` autoload's own file (TEL-01, still a TODO) with seed, tick and scene;
- the library's symbols kept for each build (TEL-05), and the opt-in crash reporter (TEL-04) before anybody outside plays.

## State
- Lint: 25 of 25. Tests of the check: 6 passed; of the look tool: 3 passed.
- Unit: 26 passed, 0 failed (`test_cult_walk`, `test_guard_apart`, `test_kronk_wind`, `test_crowd_readback`).
- Scenarios: none run by me; the change of the game is one line that runs only for a compressed sheet, and that sheet is not one. Full suites not run, as the brief says.
- One export, made at 04:10 when both exit files were there; the release build ran only while they were.

## See it
`node tools/export/look.mjs --exe=build/export/windows-test/RTAI-test.exe --out=build/look/a --seconds=40 --keys=2000:5 --shots=9000` (the exe lies in this worktree, 1.5 GB, git-ignored). Takes: `C:/Users/kazda/kiro/gtai-masters/n45/release-look/`.

## Written outside my own files
`kronk_cult_edge.gd` (kronk-scrap was merged by then), `tools/export/look.mjs`, `look_probe.gd` and `look.test.mjs`, a section in `tools/README.md`, two lines in `docs/decisions.md`.

## What a player will not notice
The mended assert: that sheet is lossless today.

## For the owner
Nothing to decide tonight. For Athena: the limiter (1) is small and I would do it next; the shop's first scene (4) needs a title before any build goes out.

## Still weak
- `windows-test` was exported, not `windows-steam`: that one has never been started here. No sound, no pad, no Steam, one graphics card.
- The check goes by names: a function of ours that is called like an engine read (`has`, `get`) passes unread.
- "The same picture" rests on four ticks, not on a whole fight.
