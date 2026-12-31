# n45 cap-true: report

No switch: a plain fault, mended and on. Worked 05:03 to 05:42 on 31 December 2026.

## Now against before
1. The exported Windows build draws 60 pictures a second instead of 180, in the menu and in the city.
2. In the city this takes 0.47 instead of 0.79 of a processor core and 16 % instead of 36 % of the graphics card.
3. The editor's build behaves as before, on purpose: there the limiter made the pacing worse.

## What was expected, and whether it held
- *The limiter mends it without a new stutter:* yes for the exported build; two single pictures were late (below).
- *Set it whenever vsync is mailbox:* no. The screen holds the editor's build already, and the limiter lets it slip out of step.
- *The card works at full load, 2,000 pictures a second in the menu:* no. I counted 180 a second and 10 to 36 % load. Half the
  menu's pictures took 0.5 ms, which is where "2,000" came from: they come in bursts, then the screen blocks for up to 16 ms.

## Earlier work found and used
`docs/perf/LEDGER.md` L10, L11, L12, L15, L16 and the pacing A/Bs; `docs/decisions.md` perf/frame pacing, P-1, P-3, f19-mailbox.
**Why the limiter was not the default at 60 Hz:** it cost 0.06 to 0.09 of a core, and vsync alone already held 60. The owner
chose "efficient" for that reason (P-3). It was measured on the editor's build only. In the exported build the limiter saves
0.3 of a core in the city, so the reason does not stand there; in the editor's build it does.

## Measured
`RTAI-test.exe` and the editor's build, 1280 x 720, 59.94 Hz screen, mailbox, `--seed=7045`, the same keys (he walks a square).
Menu 12.8 s of 15, city 31 to 32 s, one run at a time, other builders at work. Release in the order off, on, on, off.

| | release, off (2 runs) | release, limiter 60 (2 runs) | editor, off | editor, limiter 60 |
|---|---|---|---|---|
| menu: pictures a second | 180 / 180 | 60 / 60 | 60 | 60 |
| menu: median, 99 of 100, worst (ms) | 0.5, 16.2, 17.3 / 0.5, 16.2, 17.3 | 16.7, 16.9, 17.2 / 16.7, 17.0, 17.2 | 16.7, 17.3, 18.0 | 16.7, 16.8, 17.3 |
| menu: cores | 0.08 / 0.08 | 0.10 / 0.10 | 0.03 | 0.11 |
| city: pictures a second | 179 / 179 | 60 / 60 | 60 | 60 |
| city: median, 99 of 100, worst (ms) | 5.1, 13.0, 17.8 / 5.4, 11.2, 20.0 | 16.7, 18.3, 27.7 / 16.7, 18.4, 26.9 | 16.6, 19.6, 22.5 | 16.7, 18.7, 23.8 |
| city: pictures over 25 ms | 0 / 0 | 1 / 1 | 0 | 0 |
| city: pictures without a step (the same again) | 3,817 / 3,825 | 0 / 1 | 0 | 0 |
| city: pictures with two steps (one left out) | 0 / 0 | 0 / 0 | 1 | 0 |
| city: cores | 0.80 / 0.77 | 0.50 / 0.44 | 0.48 | 0.51 |
| city: graphics card, 3D load | 35 / 36 % | 16 / 16 % | 17 % | 16 % |
| modelled screen: repeats in the city | 91 / 61 | 29 / 35 | 1 | 39 |

**The modelled screen** is a calculation, not a recording: at each beat of 59.94 Hz the newest picture counts as shown, median of
20 starting points. With the limiter the repeats sit in spells of about 3 s, one every 16.7 s: 60 steps a second meet 59.94 Hz,
and a picture a millisecond early or late falls on the wrong side.

## What landed
- `project/boot/frame_cap.gd`: under mailbox an exported build gets the limiter at 60 at any refresh rate. As they were:
  `--frame-cap=off`, an explicit `--max-fps`, filming, `--fixed-fps`, headless, plain vsync, a fast screen.
- `tools/export/look.mjs --maxfps=<n>`, and counts of pictures without a step and with two or more.

**Taken back:** the limiter for every mailbox window (my first form; it is the last column of the table).

**"Steady" against "efficient":** in an exported Windows build on a 60 Hz screen they are now the same. The choice still means
something in the editor's build and under plain vsync (Linux).

## State
- Lint: 25 of 25 (once without the tool tests, once in the commit hook with the fast ones). Tool tests: fast tier passed; the slow
  tier was **not finished**: my 170 s ran out in `night.test.mjs`, everything before it passed, that file passes alone (12 of 12),
  the files after it did not run. None of them reads a file of mine as far as I know.
- Unit: 36 passed, 0 failed (`test_frame_cap`, `test_player_settings`, `test_minimized_cap`, `test_menu_idle`,
  `test_crowd_readback`); `test_frame_cap` covers mailbox and plain vsync at 59.94, 60 and 144 Hz.
- Scenarios: none run; they are headless, where `apply` returns before it does anything. `nogo.mjs`: no quest file touched.
- The committed code in the editor's build, 14 s windowed: limiter 0, vsync mailbox, 60 pictures a second, as before.

## See it
`node tools/export/look.mjs --exe=C:/Users/kazda/kiro/gtai-masters/n45/release-look/build/RTAI-test.exe --out=build/look/a --seconds=52 --keys=15000:5 --maxfps=60`,
and the same without `--maxfps`. No pictures or films: nothing drawn has changed. The raw times of the six runs and the script
that reads them lie in `C:/Users/kazda/kiro/gtai-masters/n45/cap-true/` (`node read.mjs <folder with look.json>`).

## Written outside my own files
`tools/export/look.mjs`, `look.test.mjs`, `look_probe.gd`, a line in `tools/README.md`, a section in `docs/perf/LEDGER.md`, a
line in `docs/decisions.md`.

## What a player will not notice
Probably the picture itself. The gain is less heat, noise and battery.

## For the owner
The settings row "Frame pacing" does nothing in the exported Windows build on a 60 Hz screen. I would hide it there. It is drawn
in `quest1_settings_panel.gd`, which I may not touch.

## Still weak
- **The new code has not run inside an exported build.** `--maxfps=60` leaves the same limiter, and the old exe reports the
  `template` feature the code asks for. The next export should show `frame_cap: display 59.94 Hz, vsync mailbox: frame limiter 60 fps`.
- Each limited release run had one city picture of 27 ms, the unlimited ones none. Two in 64 s, cause not looked for.
- One screen, one graphics card. A debug export was not measured; it gets the limiter too.
- Why mailbox holds the editor's build and not the exported one I still do not know. Plain vsync should stay in step with the
  screen and need no limiter, but it brought the freeze of F-19 in the editor's build (0 of 40 in exports) and the owner chose mailbox.
- The processor share is one reading a second, the graphics card's too.
