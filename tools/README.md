# Builder tools

Tools a builder reaches for without being told. Each section has one example you can paste, and says
what the tool refuses. Every evidence tool here reports three outcomes, not two: **pass**, **fail**
and **unverifiable**. Unverifiable means it ran but could not observe the thing, and it is never a pass.

Run these from the root of your worktree. Exit codes are shared: `0` pass, `1` fail, `2` usage
(nothing launched), `3` unverifiable.

| When you want to | Run |
|---|---|
| film or still a named shot (arena, street, quest 1, a chapter, a weapon) | `node tools/film/film.mjs <shot>` |
| a clip of any scene from a late tick without paying for the pre-roll (no Movie Maker) | `node tools/film/take.mjs <scene> --out=<file.mp4> --unit=tick --from=<tick> --seconds=<s> -- <game flags>` |
| film every signature death: weapons x victim kinds x directions, 32 and 64 px/m, a sheet per weapon | `node tools/film/kill_reel.mjs --out=<dir> --weapons=all` |
| how long each death's aftermath stays on the street (body ~7 s, stains ~16 s): a measured curve per film | `node tools/film/kill_reel.mjs --out=<dir> --weapons=all --quick --after=600` |
| show before and after at the same tick | `node tools/film/compare.mjs <shot> --a=<commit> --b=<commit>` |
| the old bytes of a file at a commit (LFS assets smudged, not the pointer `git show` writes) | `node tools/film/blob.mjs <rev>:<path> [--out=<file>]` |
| one sheet of a film's stills, labelled | `node tools/film/sheet.mjs <film dir> --out=<file.png>` |
| read head, feet, facing or body size per tick | `node tools/film/numbers.mjs <film dir>` |
| catch the lint you keep tripping, before the commit | `node tools/gate/quick.mjs` |
| commit a journal without waiting for lint | (automatic: the hook skips lint when only inert paths are staged) |
| check one script or scene parses, in seconds | `node tools/godot/check.mjs <res://path>` |
| run every gate while you keep editing (results in the tree you run it from) | `node tools/gate/run.mjs` |
| gate mid-session with one reel view (~5 min of reels, not ~23; the final commit needs plain `--reels`) | `node tools/gate/run.mjs --rev=<sha> --reels=combo` |
| run a dev scene with its flags checked (its own KNOWN_FLAGS, else every flag literal in the project) | `node tools/dev/run.mjs <entry>` |
| make a new worktree able to run the game | `node tools/dev/wt_init.mjs <worktree>` |
| have Codex write tests for an untested module | `node tools/codex/factory.mjs pick`, then `run --stems=<stem>` |
| see how to launch every game mode and dev entry of this build, with tonight's switches | `node tools/play/play.mjs` |
| know whether the native DLLs here are this tree's, and build them if not | `node tools/native/build.mjs --check`, then without `--check` |
| give every worktree the freshly built DLLs | `node tools/native/sync.mjs --dry-run`, then without |
| see what is lying in Temp and who owns it | `node tools/merge/sweep.mjs [--older=<minutes>]` (`--apply` removes the stale ones) |
| free the disk of old run output: build/<run>/ folders untouched for 7 days, uncited evidence media older than 14 (pin one with a `.keep`) | `node tools/storage/prune.mjs` (`--apply` removes them; `night clean --apply` runs it) |
| set a night's lanes up, see where they stand | `node tools/night/night.mjs setup --night=<n> --lanes=<a,b> --int`, `... status --night=<n>` |
| check every lane left a REPORT and a complete frames.json, and get them on one page | `node tools/night/night.mjs collect --night=<n> --out=<file.md>` |
| judge ONE lane that has come back (what it touches, whether it merges, switches, off/on pictures, smells, the tests to run), then merge it | `node tools/night/judge.mjs <lane>`, `... <lane> --merge --message="<text>" --busy=<gate file>` |
| know everything the night's merge will hit, before the merge window | `node tools/night/night.mjs rehearse --night=<n> --lanes=<a,b,c>` |
| do the night's merge (lint per lane, gates once, debt fold) and clean up after | `node tools/night/night.mjs merge --night=<n> --lanes=<a,b,c>`, `... clean --night=<n>` |
| close a round in one line: wait for the lanes, merge, gates, debt, smoke, page; stop at the first red with `--resume` | `node tools/night/night.mjs close --night=<n> --since=<hh:mm> [--dry-run]` |
| know why an engine fell over (exit 3221225477 and the like): code, scene, seed, tick, script line, last lines, the whole log | `node tools/lib/crash_log.mjs [--all]` (every `runGodot` keeps one, outside the worktree) |
| know whether every mode still runs with the night's switch off and on (errors, crashes, slow frames, the lane that owns the line) | `node tools/night/smoke.mjs [--windowed] [--rev=<ref>] --report=<file.md>` |
| find rules the game breaks when it is played at random (bodies through walls, dead fights, blows with no tell, script errors), each cut to a tape of a few seconds; replay one; ask whether it is fixed | `node tools/fuzz/fuzz.mjs hunt [--minutes=5] [game flags]`, `play <tape> [--windowed]`, `why <tape>`, `check <tape>... [game flags]` |
| see what looks broken in a scene (a car in a car, a man in a wall, somebody gliding, popping in or painted over), a still each | `node tools/doctor/doctor.mjs <case\|scene>\|all [--seed=1] [--seconds=30]` ([`doctor/README.md`](doctor/README.md)) |
| know which foe's or boss's wind-up cannot be read: twenty stills of him out of a real fight, chosen by rule, for a reader who is told nothing, and the score | `node tools/tells/tells.mjs shoot\|sheet <kind>...`, `score` ([`tells/README.md`](tells/README.md)) |
| know what a player would notice when the bots play each fight with the night on (a foe idle in reach, a foe stuck at a wall, 10 s of nothing, errors, spikes), one line a lane | `node tools/night/play_pass.mjs --night=<name> [--recheck-off] --report=<file.md>` |
| know whether two ways of starting a street fight play the same one (with or without a window, with or without the cards, at 20 or 60 frames a second), and at which tick they part | `node tools/night/same_fight.mjs [--seeds=7,1,3] [--ways=bare,play,cut,film,film20,w-film] [-- --n45=on]`. For a film of exactly the fight a count without a window plays: 1280x720 and `--pick-view --pick-hold=0` |
| build the owner's morning page from the lanes' reports and masters | `node tools/night/page.mjs --night=<n> --out=<dir>`, edit `<dir>/lanes.json`, `... --from=<dir>/lanes.json --out=<dir>` |
| turn the owner's answers from PoF's Night room (`verdicts.json` beside the page) into the day's VERDICT.md | `node tools/night/night.mjs verdict --night=<n> [--partial] [--dry-run]` |
| know where the game stands right now (main, CI, the last night and its open calls, work in flight, flags) | `node tools/where/where.mjs` (writes a git-ignored `WHERE.md`; `--stdout`, `--json`) |
| do the morning merge | `node tools/merge/morning.mjs --worktree=<integration> --lanes=<a,b> --date=<yyyy-mm-dd>` |
| see what the morning merge will meet (no worktree, no ref written; does my change clash with a lane?) | `node tools/merge/preview.mjs --lanes=<a,b,c> [--base=main]` |
| does MY commit make a new conflict with a sibling lane? | (automatic in the hook and `quick.mjs`; by hand `node tools/merge/clash.mjs [--repo=<worktree>]`) |
| is a flag matched in a helper (`CastFlags._walk`) actually routed there? | (lint `flag-routes`; by hand `node tools/style/flag_routes.mjs <file.gd>`) |

## tools/film/film.mjs: one film or still of the real game

```
export APPDATA=<your lane's appdata>
node tools/film/film.mjs weapon:gatling --out=build/film/gatling --stills=300,500
```

| Shot | What it runs |
|---|---|
| `arena` | the arena fight (showcase reel, pistol) |
| `city` | a city street fight with a crowd |
| `chapter:<id>` | one director chapter (`chapter:pistol`, `chapter:katana`, ...) |
| `weapon:<id>` | one lone kill with a table weapon (`weapon:gatling`) |
| `quest1` | quest 1 through its scripted pad (needs `--stills=<even ticks>`) |

It always passes the scene, the bot, the loadout, a fixed seed and a fixed 60 Hz step. You get
`t<tick>.png` (lossless, saved after that tick's own draw), `probe.json` (numbers for every tick and
every fighter), `film.json` and `film.log`. An mp4 only comes when you give `--movie` or ask for no
stills, because `--write-movie` is slow (about 1.5 fps with other lanes running).

**Queue films while you edit: `--rev=<commit>`.** A film reads the tree as it stands when Godot loads
each script, so an edit during a queue breaks the films after it (n15 combat: 4 films died with SCRIPT
ERROR). `--rev=HEAD` films that commit in compare's snapshot (`%TEMP%/gtai-film-<sha>`, probe injected,
kept for the next film of it; `--native=donor` as in compare). A live-tree film with uncommitted
`project/` paths prints them before it runs. Example (a parse error planted in the live tree):
`film.mjs arena --rev=HEAD --stills=300` PASS, `film.mjs arena --stills=300` FAIL with the warning.

The camera: `--lock=auto` (the default) holds it at Rivet's spawn, except on the street shots, where
it follows him and freezes at your first still. `--lock=at:<tick>`, `--lock=<x,y>` and `--lock=off`
are there when you need them. A locked camera also turns the hit-feel shake off, so a frame
difference means the world changed.

`probe.json` per tick and fighter: `pos` (m), `screen` (px), `on_screen`, `draw` (opaque size in px,
`-1` means no card), `feet_y` (the screen row of the lowest opaque pixel), `facing_off` (degrees
between the drawn facing and the sim's aim; `999` means no rig), `alive`, `hp`.

Frames by range or by what happened, in one run (no guessing a tick and relaunching):

```
node tools/film/film.mjs weapon:pistol --out=build/film/pistol --stills=330-340
node tools/film/film.mjs weapon:pistol --out=build/film/pistol --on=fire:1+4,kill:1+3
```

`fire:<n>[+<k>]` saves the frame of Rivet's nth firing tick (1 is the first) and the k frames after
it; `kill:<n>[+<k>]` does the same for the nth hostile death. Every film also prints and records
`fire at 333; kill at 337` (`events` in `probe.json`), so one run says when things happened. Crowd
deaths are not kills here: only `hostiles`. On the street shots the lock becomes `--lock=trigger`: it
freezes on the first frame `--on` saves, and that first frame is still following (a few px), because
the view has already read it. `--lock=at:<tick>` has no such frame.

A film whose assets changed since the last import runs `--import` first and says which: Godot does
not re-import on its own, so a film after a PNG swap drew the old pixels and looked like a result.
The check is the source's MD5 against the one recorded at import, not its date: a Windows or `cp -p`
copy keeps an old date, and Godot's own `--import` trusts the date and skips it. So film gives every
stale source a new date before importing, checks again afterwards, and calls the film
**unverifiable** if anything still does not match. The first film in a tree hashes every asset once
(it says so; under a minute), later ones only what changed.

A chosen victim on the weapon shot (combat n11 REQUEST line 225), so a thug's or a SWAT's fall is
filmed rather than judged from a packed sheet:

```
node tools/film/film.mjs weapon:machine_pistol --victim=cop/head_swat --out=build/film/swat --on=kill:1+30
```

The kinds are the card rows of the filmed tree's `StreetDeadPlan.CLASS_OF` (did-you-mean on a typo).
The kind is the game's choice, so it needs a dev-only hook in `gunplay_hook.gd` `lone()` that reads
`--victim` and logs `gunplay: lone victim <kind>`. Until a tree has it, film refuses and says so;
with it, a run that never logs the line, or logs another kind, is **unverifiable**, never a pass.

The director's run-by-name extras are chapters too (combat n15 REQUEST): `chapter:electro_baton_left`,
`chapter:katana_cam` and the rest of `ReelChapters.extras()`, read from the loop that builds them.
Camera feel (combat n15 REQUEST): `--feel=auto` (default: off whenever the camera is locked, since a
shake moves the frame), `--feel=on` or `--feel=off` outright; `compare.mjs` passes it to both sides.
Give it before the `--`: the game reads the FIRST `--feel=`, so a trailing one is refused.

```
node tools/film/film.mjs chapter:electro_baton_left --feel=on --stills=60-70 --out=build/film/baton
```

`--subject=kill` (film and compare, kills-new n16 REQUEST): the first kill's victim. A signature death hides his
rig, so `dead` read him off screen (or picked an older body); `kill` places him from the sim (Rivet's screen
point + the metres between them at `--ppm`) once his card is gone.

To compare the frame something happened on, learn the tick once with `--on`, then compare it:
`node tools/film/compare.mjs ... --at=333`. The tick is the same on both sides as long as the change
under test is visual, because the sim is deterministic; if the shot moved, the verdict's numbers show
a different subject position.

**Refuses, launching nothing:** an unknown shot; a weapon, chapter or view id that tree does not have
(with a did-you-mean); a game flag no script in that tree reads; stills past the end.
**Unverifiable:** no fresh `probe.json`, a still that was not saved, a drawn size other than the one
asked for, a subject (`--subject=rivet|hostile|dead|id:<n>`) off screen at a still, or an `--on` event
that never happened (`--on fire:3 never happened: 1 fire event(s) in 900 ticks`).
Quest 1 has no numbers and no locked camera; a still that exists is all it can claim.

## tools/film/take.mjs: the cheap standard take, and what a film costs (n39)

A lane's take of gauntlet wave 6 was 18 minutes a side under Movie Maker (n39 impact). Measured where the
time goes, the gauntlet with the average bot, 600 frames, 2026-12-13, the machine at about 70 %, startup
(10.6 s) taken off:

| how the frames are written | a frame | 600 frames | note |
|---|---|---|---|
| no film, window 1280x720 | 8 ms | 5 s | what the scene itself costs |
| no film, window 1920x1080 | 20 ms | 12 s | |
| `--write-movie x.avi` | 70 ms | 42 s | **`--resolution` is ignored under Movie Maker**: both "1280x720" and "1920x1080" wrote 1280x800, the project's size. A 1080p film needs the scene to size its window (`gauntlet_take.gd` does), and then costs about 2.2 times this |
| `--write-movie x.ogv` (what a take over 4000 frames falls back to) | 76 to 95 ms | 46 to 57 s | Theora on the main thread |
| `--write-movie x.png` | 340 ms | 204 s | and 1 GB on disk |
| `--write-movie x.avi --fixed-fps 30` | 68 ms | 20 s for the same 10 s of play | half the frames; the sim still steps every tick (last tick 575 against 576) |
| `tools/film/take.mjs` (below) | 20 ms | 12 s | no Movie Maker |

So the 18 minutes were: 80 s of pre-roll written frame by frame (4909 of the 6400 frames), at 1080p, in
Theora. The morning page shows 720p. **The standard take for a night is now:**

```
node tools/film/take.mjs gauntlet --out=<file.mp4> --unit=tick --from=4909 --seconds=25 -- --bot=average --waves=8 --seed=1 --n39=on
# take: OK: 1500 frame(s), tick 4909 to 6362, 1280x720, in 182.4 s (pre-roll 96.7 s, the run 174.1 s, encode 7.8 s); <file.mp4> 26.5 MB
node tools/film/take.mjs gauntlet --out=<file.mp4> --from=300 --frames=300 -- --bot=average --seed=1      # frames of the run, not ticks
node tools/film/take.mjs arena --out=<file.mp4> --seconds=20 --res=960x540 --dry-run -- --boss=king --bot=boss
```

That wave-6 take is 3 minutes instead of 18. How: the scene runs as a child of `dev/frames/take.tscn` with
the render loop OFF up to the window (the sim and every `_process` run, nothing is drawn), the last 30
frames before it are drawn (`--settle`) so particles and trails are live, then each drawn frame is read back
and saved as a JPEG on a worker thread, and ffmpeg writes H.264 at 60 fps. The JPEGs are deleted in the same
step (`--keep-frames` keeps them). Checked on a gauntlet take from tick 1500: the 600 frames are identical,
frame for frame, to the same take with every pre-roll frame drawn (`--settle=1500`; PSNR infinite): the
blood and the bodies on the ground are all there. `--unit=tick` reads the first `World` in the tree, so
`--from` is the number the game's own log prints ("wave 6 tick 4909"); the default unit is the run's frame.
The game flags after `--` are checked against the scene's list and the registry before anything launches.

It does not give you: audio; a 1:1 frame-to-tick mapping (a pick card that holds the sim still draws
frames); the tick-exact stills and per-tick numbers of `film.mjs`, which stays the tool for a before | after
at one tick. A scene that waits for a drawn frame during the pre-roll would hang until `--timeout`:
`--settle=<from>` draws everything and still skips Movie Maker. When a Movie Maker file is what you need:
AVI not OGV or PNG, `--fixed-fps 30` for half the frames, the project's own size unless the scene resizes,
and never more pre-roll than the take needs.

## tools/film/kill_reel.mjs: every signature death, one command (n16)

```
export APPDATA=<your lane's appdata>
node tools/film/kill_reel.mjs --out=build/kreel/now --weapons=katana,rocket_launcher --victims=thug,cop/head_swat --dirs=90,270
node tools/film/kill_reel.mjs --out=build/kreel/ab --weapons=katana --dirs=90 --before=main --rev=HEAD
```

Each film is film.mjs's new `kill:<weapon>` shot: the KillLab on the city block (`--arena=city --sig-lab
--sig-gun=<id> --sig-solo=start:-10,0`: Rivet 10 m west of his start, where the station dummies no longer take
every full rig, so the guard is drawn in every direction), one guard 3 m from Rivet, turned `--sig-dir=<deg>` (0 east,
90 south: screen down), or with `--dirs=wall` stood where a wall (the stage's push_out: a building or a parked car) is
1 m behind him along the shot (`--sig-wall[=<m>]`, KillLabTurn; Gloria's pin case; the log says `--sig-wall: dir D,
guard X m`), and drawn as `--victim=<kind>` (StreetDeadPlan.CLASS_OF rows). Same seed, same tick at every zoom. Out:
`<weapon>_<ppm>.png`, one row per film (`before` above `after` when `--before` is given), columns = the lab's
trigger tick 60, kill-2, the kill, +1 +2 +4 +6 +10 +20 +40 +80 and +`--after` (default 150), each cell a 12 x 9 m
window between Rivet and the victim (each cell is labelled with its tick; `reel.json` `sheets[].rows` says which
film each row is, and `table` holds each weapon's signature_kills row: style, hitstop_ticks, grind_ticks,
flash_ticks). `--clips` adds `clip.mp4` per film (60 fps, cropped, trigger window to kill+after). `--weapons=all`
= every weapon Rivet can carry into the lab that has a signature row (burn films with the flamethrower and the
molotov; the ghost rows are not lab weapons; since n16 s5 Rivet's charged claw `claw_shock`, `PlayerShock.WEAPON`
read from the filmed tree, which no weapon table lists: `kill:claw_shock` films it). Extra game flags go after `--` (`-- --gore=reduced`); the reel
refuses `--sig-dir`, `--victim`, `--seed`, `--ppm` there, since it sets them.

Each film line also gives the measured side of the beats, from its beat frames inside the kill window:
`settled by +N` (the first beat after which the window stops changing; walking people count, so an upper bound)
and `aftermath X %` (the share of the window at kill+after that still differs from the trigger frame: what stays
on the street). Example (n16): rocket dir 90 6.3 % at both zooms, settled only by +150; katana 1.7 %, by +80.
The aftermath LIFETIME (n16 s6): `--after` takes up to 1200 ticks without `--clips` (a clip stays inside the lab
shot's 230), the sheet adds +150 / +300 / +600 columns as they fit, and each line and `reel.md` give the curve,
`+20 4.7 / +80 1.4 / +300 1.4 / +600 1.0 %, gone by +600 (outside his standing spot)` or `still there at +600`. The
curve is the whole window's share; `gone by +N` is the first beat from which, leaving out where the victim STOOD at the
trigger frame (`standMask`: his tick-60 card from the probe, padded by a quarter of its width; `aftermath_mask` in
reel.json), the window stays under 0.5 % to the last beat. Not counted: anything left inside that spot (a gun dropped
where he stood). n16 s6 `--weapons=all --quick --after=600` on b9dba1da8: electro gun, claw, plasma rifle, plasma
sword and ray gun gone by +600; every death with blood or scorch still there (stains last 16 s); rocket `--after=1000`
gone by +1000. The data
line names the street's clock from `corpse_decay.json`: bodies and their pieces gone by linger + fade (6 + 1.2 s),
stains by 12 + 4 s. Example: `--weapons=claw_shock,rocket_launcher --after=600`: the thrown cop lies at +300 and is
gone at +600, the rocket's gibs likewise, its scorch and spray stay. A film run with the feel off (film's
`--feel=auto` under the lab's lock) reads `hit-stop off (... --feel=on measures it)`, never `0 frames`.
`hit-stop N frames` (measured): frames the game drew while the sim HELD a tick (SimClock.hold, FeelCam's hit-stop),
from the tick before the kill to +12, read from the gaps in the probe rows' process `frame`. No still or clip shows these
frames (a still is saved per tick): the sheet prints it on the kill cell (`HS6`) and a `--clips --feel=on` clip plays it. `window still N ticks`:
the ticks after the kill that the drawn kill window does not change (a held pose). The reel's camera is locked, and
a locked film runs `--feel=off`, so a DEFAULT REEL HAS NO HIT-STOP AND NO CAMERA PUNCH: pass `--feel=on` to judge
the pacing. Proof (n16 s2, katana dir 90, 32 px/m): `--feel=on` hit-stop 6 frames (hit_feel.json `kill_hitstop` = camera.json `kill`, 6 ticks),
default 0.

The signature row's `hitstop_ticks` is NOT the screen freeze: SignatureKills.hold makes the death's pieces (gibs,
halves, marks) wait that many sim ticks. The freeze is FeelCam's: a lethal hit takes hit_feel.json `kill_hitstop`
(camera.json `kill`, 6 ticks) or its class's bigger stop (the rocket measured 8 frames with a row hit-stop of 0). To
change how long the screen holds on a kill, change hit_feel.json, not the signature row.

`--quick` (n16 s3, the builders' inner loop): 32 px/m only and dir 90 unless `--ppm`/`--dirs` name others, so one
film per weapon (`kill_reel.mjs --out=build/kreel/q --weapons=katana,rocket_launcher --quick --feel=on`: 2 films,
about 5 min beside the other lanes). Sheet cells are labelled with the tick and its offset from the kill; the first
cell of a row names the film (`60 -8 AFTER GUARD D90 32`), and the kill cell carries the measured hit-stop
(`68 KILL HS6`) since no still can show it (tools/film/font.mjs: a 5x7 font, digits, capitals, `+ - . : / _`).
`--clips --feel=on` cuts each clip from film's `--write-movie` (every frame drawn, a held tick's too) at the probe
rows' process frames (`movieSpan`), so the clip plays the hit-stop and the camera punch at the game's timing, from
kill-30 to kill+after; without `--feel=on` the clip is the per-tick stills as before (no freeze to show).

With more than one weapon the reel also writes `reel_<ppm>.png`, the OVERVIEW: one row per film, every weapon,
the first cell naming it (`-8 ROCKET_LAUNCHER GUARD D90 32`), and `reel.md`, a table per film (outcome, kill tick,
measured freeze frames, the row's pieces wait, settled, aftermath, whole) to paste into a REPORT.
`--resheet=<reel dir>` rebuilds a reel's sheets, overview and reel.md from its reel.json and kept beat frames, with
no Godot (a reel filmed by an older kit, or after a label change). The reel judges the DEATH on screen
(`--subject=kill`), not Rivet: with `--feel=on` the mini nuke's camera drift (BlastLead, ~270 px toward the blast at
32 px/m) takes Rivet, who stands still, off the top of the frame. Each cell is anchored to the street: the window
moves by the probe's camera shift from the kill tick (`anchorShifts`, `boxAt`, kept in reel.json `shifts`), so a
kick, a shake or the drift no longer slides the street out of it (the clip keeps the screen, punch included). When Rivet and the victim are
too far apart to share the 12 x 9 m window with 2 m to spare (the nuke kills ~25 m off), the window centres on the
victim. Proof (n16 s3): `build/kreel/s3all` (`--weapons=all --quick --feel=on`, 12 films, ~25 min beside the
other lanes): 11 PASS, the nuke UNVERIFIABLE (Rivet off screen; before the subject fix) -> s3nuke.

A reel with no `--rev` films the LIVE tree, and each film's Godot loads project/ as it stands when that film
starts (a reel is 2.5 min a film): an edit, a commit or a new class not yet imported part-way lands in the films
after it (kills-new FRICTION 15:15: `after gatling dir 0 64` died on a SCRIPT ERROR mid-edit). Since n16 s4 the reel
stamps the live tree (HEAD + every uncommitted project/ path with its size and mtime, tools/film/live_tree.mjs)
before it starts and before each film: uncommitted paths at the start print one line naming them; a film whose tree
moved prints `the live tree moved since the reel began (HEAD a -> b; N project/ path(s) changed (...))` and its
reel.json film gets `tree_moved`; a failing film on such a tree says commit and re-run `--rev=HEAD`. To keep
editing while a reel runs, commit and pass `--rev=HEAD` (a snapshot, it cannot move).

`--gore-check` films every death with `--gore=reduced` and judges each from the probe: the victim must still be
drawn as one lying card 20 ticks after the kill (a signature death hides the body: FAIL, naming it); a victim
without a card the tick before is UNVERIFIABLE. Each film in `reel.json` gets `whole: true|false`.

Cost (n16 s4): writing PNGs is most of a film (s3all: ~165 stills took 58-68 s of Godot per film, 12-still films
15-21 s). Without `--clips` the first zoom of each combo now runs a SCOUT first (stills 60 and the kill frame only,
same flags, seed and camera lock) to learn the kill tick, then films only the beats and the hold run kill..kill+12
(`filmTicks`, ~20 PNGs); later zooms reuse that tick (the zoom is view only). A film whose kill comes on another tick
than its scout or first zoom is **unverifiable** (the reason names which). `--clips` keeps the full window (about 170
PNGs: the clip needs every tick) and never scouts. Each film's timeout, unless `--timeout=<s>` is given, is
120 s + 2.5 s per still it saves, at least 300 s (n16 s5, kills-new FRICTION 15:30: a `--before --clips` Gatling
film writing a still every ~1.2 s beside a gate died at the flat 300 s on t239 of its ~245; a full window now gets
540 s, a scout or beat film keeps 300). Unpicked frames are deleted
unless `--keep-frames`. A tree older than n16 has no `--sig-dir` or lab `--victim`: film refuses the flag
(nothing launched); cherry-pick the n16-tools kill-reel commit or film `--dirs=0` without `--victims`.
Since bbee28a9c Rivet stands 10 m west of the station dummies, so the lab guard holds a full rig in every direction
and `--victims` is judged on the drawn card row like the `weapon:` shot (s2gore: katana and rocket as `thug`, PASS).
`--gore-check` proof (build/kreel/s2gore, katana + rocket dir 90, `--gore=reduced`): both `whole: true`; the control
without it (s2wall katana) has the victim undrawn at kill+20, which the check would FAIL.

## tools/film/sheet.mjs: one labelled contact sheet of a film's stills

```
node tools/film/sheet.mjs build/film/pistol --out=build/film/pistol/sheet.png --crop=540,290,260,170 --cols=4
```

Stops the hand-built PIL frame sheet: every cell has its tick written above it (the frame itself is
never covered) and the same input always makes the same file. `--ticks=<a,b-c>` picks frames,
`--shrink=<n>` keeps every nth pixel. Written by Codex (`n11t-exec-sheet`) against a contract and
hidden tests.

**Refuses (exit 2):** an `--out` that is not a `.png` or that names one of the film's own frames (it
deletes `--out` first), a bad flag, a crop outside the frame, a sheet over 16384 px a side.
**Unverifiable (exit 3), and it still writes what it could read:** no frames, a requested tick with
no file, a damaged PNG, frames of different sizes (nothing is written then), every frame identical
("nothing moved"), or a `film.json` that is not a pass.

## tools/film/numbers.mjs: read a film's numbers without pasting Python

```
node tools/film/numbers.mjs build/film/arena --ticks=60-200 --subject=rivet
```

Prints min, max and range of `feet_y`, `head_y`, `draw_h`, `draw_w`, `screen_x`, `screen_y` and
`facing_off` over the window (`--json` for the same numbers). `-1` (no card that tick) and `999` (no
rig) are excluded and counted, never measured. **Unverifiable (exit 3):** no readable `probe.json`,
no ticks in that window, no such subject, or no card drawn at all.

## tools/film/compare.mjs: before/after at the same tick

```
node tools/film/compare.mjs chapter:pistol --a=main --b=n11-combat --at=240,330 --clip=200-340 --subject=dead --out=build/film/cmp
```

`--a` and `--b` are a commit or a worktree path. A commit gets a throwaway checkout in the temp dir
(your tree is not touched and you can keep editing while it films), and when the commit is older than
this kit the probe is injected there. You get `compare-t<tick>.png` with a label on each side, a side
by side clip with `--clip`, and `comparison.json`.

**Unverifiable:** the two sides are the same picture (under 0.005 % of pixels differ), or the subject
is missing or off screen on either side. The composite is still written, with UNVERIFIABLE on it.
A note, not a verdict: if the subject has moved more than 5 cm between sides, the timelines differ.
**Refuses:** a side that is neither a worktree nor a commit git knows; a worktree with no probe
(it says to film a commit instead).
A commit whose `native/` differs from this tree's HEAD (n15): its checkout would run THIS tree's DLLs,
so it would not be that commit's sim. Film a worktree at that commit with its own DLLs as the side, or
pass `--native=donor` when the change under test is view-only.

**A before of an art change:** commit the new sheet, then compare that commit with its parent
(`--a=HEAD~1 --b=HEAD`). Do not move the sheet aside by hand: its `.import` stays, `ResourceLoader`
still finds the cached texture, and the "before" is the after (hero n11, `JOURNAL.md` line 170). If you
did, compare says UNVERIFIABLE (the same picture) rather than letting it pass as a before.

**Not committed yet:** `--a=HEAD --b=.` films HEAD in a throwaway checkout (git's LFS filter gives the
real PNGs there) against your tree as it stands, re-importing what you changed. Never write
`git show HEAD:<png>` into your tree: that is the LFS pointer, and the broken import outlives it (combat n11,
line 201). An UNVERIFIABLE "identical" here often means the view does not draw the file you edited:
city props are drawn from `features/city/art/view/<p55|p70>/prop_*.png` strips, not `art/props/*.png`.

**Disk (n39):** each commit side's temp checkout is about 2 GB (the tree + a copied import cache). Every
process that uses one holds a lease on it (`tools/lib/snapshot.mjs`); the last one out removes it as it
exits, so nothing is left for the next night and a commit two lanes compare at once is safe. A killed run
leaves a dead lease, reaped by the next snapshot of any commit or by `node tools/merge/sweep.mjs`.
`GTAI_SNAPSHOT_KEEP_MIN=<n>` in the environment keeps an idle snapshot n minutes (a queue of films of one
commit); `--clean` releases it before the run returns.

## tools/gate/precommit.mjs: the hook skips lint for a journal-only commit

Nothing to run: `.githooks/pre-commit` calls it. A commit that stages only inert paths (`docs/**`,
`evidence/**`, root `JOURNAL.md`, `REPORT.md`, `ASSETS-REPLIES.md`, the set in
`tools/evidence/scope.mjs`) prints `pre-commit: 1 staged path(s), all inert ...: lint skipped` and
lands in under a second (measured 0.6 s, against 51 s for a full-lint commit on an idle machine and up
to 8 min contended). **Never skips** a commit with any other path, root `AGENTS.md` included, or one
where git cannot list what is staged. Lint's tool tests run with every `GIT_*` variable stripped:
inside a hook git points `GIT_DIR` at your repo, and a test's `git -C <tmp>` once committed into it.

**It lints the commit, not your tree** (`tools/gate/staged_tree.mjs`). When a path lint could read has
an unstaged edit, or an untracked file sits in the tree, the hook writes the index out to
`%TEMP%/gtai-precommit-*` and lints that, then removes it (13.9 k files with their binaries: 8.3 s until
n39, 3.2 s now: the text is checked out on git's four parallel workers, a binary the tree holds unchanged is
a hard link to the tree's file and not a copy of 1 GB of art, and the finished export is renamed to
`gtai-precommit-*.gone` and removed by a detached process the commit does not wait for; the export is only
ever read):
`pre-commit: 2 path(s) in your tree differ from what you commit (project/x.gd, project/y.gd): linting
the staged snapshot (5064 files) in ...`. So a half-edited file you did not stage no longer blocks
the commit, and a broken staged file no longer passes because its fixed copy is unstaged. A clean tree
lints in place as before. It follows `GIT_INDEX_FILE`, so `git commit -a` and `git commit <paths>`
lint what they commit; an entry marked `--assume-unchanged` or `--skip-worktree` counts as differing,
because git does not compare it, and is exported with its index bytes (so a film probe patched in under
`--skip-worktree`, as combat's `probe.sh on` does, stays out of what lint reads). The export is a checkout of the index, so the commit's
`.gitattributes` apply (LF here). **Refuses** to pretend: if git cannot list the drift or the export fails, it
lints the working tree and says `linting the WORKING TREE, which is not exactly what you commit`. It
removes only a `gtai-precommit-*` dir directly in the temp dir.
**The hook keeps that export** (n39 round 4, `tools/gate/kept_export.mjs`): `%TEMP%/gtai-hookkeep-<id>/tree`,
one per worktree, brought up to date at each commit instead of written anew: a file stays only when its blob
id is the index's and its size and mtime are what the last sync left (so an edit in the export, or in place
through a linked binary, is rewritten), anything the index does not hold goes (a removed path, what a check or
tool test wrote), the rest is written as the fresh export writes it. On this tree (14.3 k files, the machine
at 65 %): fresh 6.1 s, kept 0.7-1.1 s. The line says `kept: N file(s) brought up to date, M removed`. A sync
that did not finish leaves no manifest (the next starts over); a second commit of the same worktree while one
lints finds the lock and takes a fresh export; the Temp sweep removes a kept export unused for 6 h.
`GTAI_HOOK_EXPORT=fresh` turns it off. The tests compare it byte for byte with a fresh export after every
kind of change (`kept_export.test.mjs`).

**A commit wholly under `project/` lints its own `.gd` files** (n15; `tools/lint/scope.mjs`, `lint.mjs
--scope=<file>`). The hook hands lint the staged list; when every non-inert staged path is under
`project/`, gdformat and gdlint run over the staged `.gd` only (both are per-file: an unstaged file
cannot change their verdict on it), and the Node tool tests run only when a staged path is a file a tool
test reads from the real tree: each `join(ROOT, '<path>')` literal in a lint-run test, and anything under
`project/dev/`, `project/data/` or `project/project.godot` (what `tools/lint/fs_trace.mjs` saw film,
native_side and factory tests read through tool code; re-run it when a tool test changes:
`TRACE_ROOT=$PWD TRACE_OUT=<file> node --import ./tools/lint/fs_trace.mjs --test "tools/film/*.test.mjs" ...`). Every
whole-tree check still runs in full. Measured: `lint: all 15 checks pass over 1 staged of 1428 GDScript
files` in 3.6 s, against 88 s for the full lint on the same tree. Any staged path outside `project/`
(`tools/`, `gdlintrc`, `gdformatrc`, `versions.toml`, `native/`, `AGENTS.md`) gives the full lint, and
every gate (`tools/gate/run.mjs`, `tools/evidence/run.mjs`) always lints everything. An empty commit
skips lint only when git says the index tree is the HEAD tree (`git write-tree` = `HEAD^{tree}`); an
empty path list alone still runs lint.

**It warns when the commit makes a NEW conflict with a sibling lane** (n15; `tools/merge/clash.mjs`).
Every commit, inert ones too (`docs/decisions.md` stops the morning merge as well), turns the staged
index into a dangling commit on HEAD and merges each sibling lane with HEAD and with it (`git
merge-tree --write-tree`, about 0.4 s for two lanes). A conflict on a file `morning.mjs` cannot
resolve (anything but the root JOURNAL/REPORT and the debt baseline) that only the commit has is named:

```
merge-clash: WARNING this commit makes project/features/characters/cast_flags.gd conflict with n15-combat (git merge-tree; morning.mjs would stop on it). Move your lines off theirs, or say so in JOURNAL
merge-clash: no new code conflict with n15-combat, n15-hero (2 known, unchanged)
```

It never blocks (the other lane's lines are not yours to refuse). Siblings are the branches checked out
in this repo's worktrees that share your branch's prefix up to its first `-` (`n15-tools` ->
`n15-hero`, `n15-combat`); `GTAI_MERGE_LANES=<a,b>` names them, `GTAI_MERGE_LANES=off` skips the
check. It writes git objects only: no ref, index or worktree. By hand: `node tools/merge/clash.mjs`; from a
lane that does not have it yet: `node <n15-tools>/tools/merge/clash.mjs --repo=.` (on a temp copy of your index:
`git write-tree` rewrites an index's cache-tree, and the planted test showed it).

## tools/gate/quick.mjs: the lint rules you keep tripping, on your changed files, before the commit

```
node tools/gate/quick.mjs          # every changed, staged or untracked .gd
node tools/gate/quick.mjs --fix    # gdformat and strip CRLF first, then check
```

CRLF (gdformat on Windows and Python text-mode writes), gdformat, line length and the other gdlint
rules, the 40-line function and 300-line file caps, banned APIs, and the engine's own parse check,
which is the only one that sees a warning-as-error such as `float(Variant)`. A file crossing 200
lines fails here because the debt ratchet stops the commit for it. Seconds, against about 40 s for
the full lint in the commit hook, and it shows every problem at once. `--no-godot` skips the parse
check, and `--files=<a,b>` names the files yourself.

It first prints the merge-clash line for your WORKING TREE (n15, `tools/merge/clash.mjs`, staged or
not; a temp index takes `git add -u`): `merge-clash: WARNING your changes make
project/features/characters/cast_flags.gd conflict with n15-combat ...`. A warning only, the exit code
is lint's. `--no-clash` skips it.

**Refuses:** a file that does not exist, an unknown flag.
**Unverifiable (exit 3):** gdformat, gdlint or Godot could not run. A checker that failed without
naming a file counts as not run, so a missing tool can never read as "ok".

## tools/godot/check.mjs: does this script or scene parse, in about 3 s

```
node tools/godot/check.mjs res://features/combat/react/human_react.gd project/dev/my_scene.tscn
```

A `.gd` gets Godot's `--check-only`; a `.tscn`/`.tres` is `load()`ed by a throwaway script in the OS
temp dir. Warnings count as errors, as in the game. `--check-only` does not register autoloads, so
`Identifier not found: Log` (and the "Failed to compile depended scripts" cascade it causes in the
same run) is not reported. `quick.mjs` calls this check.

**Refuses (exit 2):** a path outside `project/`, a missing file, no Godot.
**Unverifiable (exit 3):** Godot printed only "Failed to compile depended scripts" cascades and no
cause. That is neither a pass nor a FAIL: the run says so, shows up to 6 other lines Godot printed,
and asks you to check the dependencies one by one or run the unit tests that load the file (hero n11,
an unchanged file the tests load fine). A real FAIL in the same run still exits 1.
**Never a pass:** that cascade; a run killed at its 60 s budget.

## Every window opens on the second screen (`tools/lib/godot.mjs` `placed`, n39)

The owner's rule is "windowed Godot always at `--position 0,1440`, never on the main display". Forty tools
launch a window through `runGodot`, and about half did not place it, `tools/dev/run.mjs --windowed` and
`tools/film/film.mjs` among them (n39 impact: "move it to the second screen by hand"). The launcher now
places every windowed run itself. A run that names its own `--position`, is `--fullscreen`, or is no window
(`--headless`, an export, an import) is left alone; `GTAI_WINDOW_POSITION=<x,y>` names another machine's
spot and `=off` leaves the window to the OS; `runGodot(args, { place: false })` is for a run that measures
where it opens (`tools/bench/run.mjs`: its baseline was taken there). A tool that spawns Godot without
`runGodot` (the perf gate's exported exe, `tools/handheld/sim.mjs`) still places its own.

## A soft memory budget before every Godot launch (`tools/lib/mem_budget.mjs`)

When a wrapper caps the whole run (a status JSON it keeps rewriting), set `GTAI_CAP_STATUS` to that file and `runGodot` waits before spawning until `usedMB + GTAI_GODOT_EST_MB` (default 1200) fits `GTAI_MEM_BUDGET_MB` (default 80 % of `capMB`). It logs one `mem-budget: waiting for ...` line and after `GTAI_MEM_WAIT_MAX_S` (default 1800) logs `mem-budget: waited <n> s, starting anyway`. An unset, missing, finished (`done`) or older-than-60-s status file means no cap: no wait. The class-cache `--import` waits too.

**Who waited, how long.** With `GTAI_WAIT_LOG` naming a file, every launch that had to wait at this gate adds one JSON line when the wait ends (`gtai.wait/1`: `at`, `tree`, `for` tests/take/import/probe, `s`, `why` processor/memory/turn/window, `split` seconds per reason, `label`). Unset, or a file that cannot be written: nothing happens. `node tools/lib/wait_report.mjs <file> [--builder-min=45]` sums it by tree and by reason, with the median and the longest ten. A run killed while it waits leaves no line; perf-reservation waits are not logged.

**One at a time** (`mem_ticket.mjs`, the folder `<status file>.gate/`): runs that look at the same instant all see the same room, so each pass leaves a stamp and the next run passes only on a status written more than `GTAI_GATE_SETTLE_MS` (3000) after it. Waiting runs queue, first come first served, and look about once a second, each at its own moment. A dead run's stamp or ticket blocks nobody, and a ticket left untouched for 30 s is stepped over. Where no status can vouch for a start (the governor gone while runs wait, or the longest wait over) starts are `GTAI_GATE_GAP_MS` (8000) apart. If the folder cannot be made the run starts and says so.

## tools/gate/run.mjs: the gates on a snapshot, so you can keep editing

```
export APPDATA=<your lane's appdata>
node tools/gate/run.mjs --rev=HEAD
```

A detached checkout of that commit goes in the temp dir with the DLLs, the baked city and the import
cache copied in, and that commit's own `tools/evidence/run.mjs` runs there. You can keep editing and
no log lands in your tree. Results are in `build/gate/<sha>/` (`gate.json` plus one file per kind) of the game tree you run it FROM (cwd or an ancestor; n16 s6: `node ../n16-tools/tools/gate/run.mjs` from a lane writes into the lane), and the snapshot takes that tree's DLLs; gating a commit whose `native/` differs from that tree's HEAD prints `gate: WARNING native/ at <sha> differs ...` (parity and the sim scenarios then run your DLLs).
`--reels` adds the reel gate, `--bench` the bench, `--no-parity` and `--no-selftest` skip those;
The snapshot (about 2 GB) is removed when the gate ends (n39; `GTAI_SNAPSHOT_KEEP_MIN=<n>` keeps it n minutes); `--clean` is accepted and means the same.

The gate holds the lane's one Godot for 30-40 min with reels (n16: evidence ~9 min, reels top 319 s, tilt70 745 s,
combo 310 s; both kill lanes' FRICTION). Since n16 s5 `gate.json` keeps `timing` (`evidence_s`, `reels` per view, s)
and `reels` (`all`, the views run, or `none`), and the next gate prints the newest one first: `gate: the last gate
here (<sha>) took evidence 9.0 min + reels 22.9 min (top 319 s, tilt70 745 s, combo 310 s)`. `--reels=combo` (any of
`top,tilt70,combo`) runs only those views, a mid-session check of the view you changed, and says `PASS reels (combo
only: not the full reel gate)`: the final commit still needs plain `--reels`.

**Refuses:** a revision git does not know, an unknown flag, a `--reels` view that is not top, tilt70 or combo.
**Unverifiable:** a kind wrote no result, or wrote a result naming another commit.
A wall-clock scenario can go red because other lanes are filming; read the failing line first.

## tools/codex/factory.mjs: Codex writes tests, a machine grades them, Claude decides

```
node tools/codex/factory.mjs pick                                 # what may go, and why
node tools/codex/factory.mjs pick --explain=features/combat/fighter.gd
node tools/codex/factory.mjs run --stems=oil_leak --ledger=<file>
node tools/codex/factory.mjs queue --ledger=<file>                # what is waiting for review
node tools/codex/factory.mjs review n11t-fac-oil-leak --verdict=accepted-after-revision --changed=4 --iteration=7 --ledger=<file>
node tools/codex/factory.mjs ledger --state=<lane logs/state.json> --ledger=<file>
```

It picks pure RefCounted rule modules with no test yet, writes the task with the laws that forbid
pinning accidental behaviour, dispatches through PoF's `scripts/codex/dispatch.ts`, then grades:
tests green on the real code, inside the scope, lint clean, mutation score. It allows one repair round
and leaves a review queue. **It never lands a file:** the score can only reject, and at or above the bar it
means "Claude should read this", nothing more. After your review, copy the test from the task's worktree
yourself and `discard` the task.

A reject under the bar ends with `likely equivalent survivors, member initialisers _init reassigns:
line N` when some survivors are initialisers `_init` always overwrites (no test can kill those). Check
them in the module before you judge the tests; the reject stands either way. Each phase prints a line
as it starts (Codex round done, unit grading, mutation running, repair round).

Every run writes a `started` line first, so a run killed from outside (a timeout of yours shorter than
the factory's own, a session that ended) shows in `queue` as STARTED AND NEVER FINISHED instead of
vanishing from the count. Running a discarded task again gets a new id (`-r2`), because the dispatcher
keeps the old run's record and refuses that id. Give the factory no outer timeout shorter than about
45 min: Codex, then the unit run, then mutation.

The ledger keeps measured and estimated apart. Measured: Codex seconds, machine results, verdicts,
lines review changed, the dollars of the sessions that reviewed. Estimated, and labelled so: one
session's cost split across the tasks it reviewed, which is an upper bound, since a session also
builds other things.

**A control run** is how the saving gets measured: a Claude subagent writes the same module's tests
from the factory's own goal and laws, in a scratch worktree cut from the same base (so the landed test
is not visible), and is graded the same way (commit, lint, the same 15 mutants, which are picked in
file order). Record what the harness reported, never an estimate:
`node tools/codex/factory.mjs control oil_leak --tokens=50249 --secs=309 --tests=12 --killed=<n> --mutants=15 --changed=0 --ledger=<file>`.
A control is never counted as a Codex task, and its saving holds for that module only.

To measure the other side, have a **subagent** do the review (it reads every line of Codex's test
against the laws and returns its edits; you check its diff) and record what the harness reported:
`factory review <id> --verdict=... --changed=<n> --review-tokens=<n> --review-secs=<n>`. A module with
both a control and a measured review shows in `ledger`'s `paired`: Claude tokens alone against Claude
tokens with Codex, measured both sides, Codex's seconds beside them. Your own check of the subagent's
diff is not in that number; say so when you quote it.

**Refuses to pick:** generators, tuned tables, drawing code, anything touching a scene or the disk,
anything already tested (ask `--explain` for the reason).
**Exit 3:** the weekly meter refused the dispatch; nothing was built, and the meter is never worked around.

## tools/merge/morning.mjs: the morning merge in one command

```
node tools/merge/morning.mjs --worktree=../gtai-wt/int-day --lanes=n11-tools,n11-hero,n11-combat --date=2026-11-10 --debt-reason="n11: film kit and combat polish"
```

Lanes merge in the order given, each lane's `JOURNAL.md` and `REPORT.md` go to `docs/day/<date>/<lane>/`,
then the debt ratchet with your reason, both DLLs, the bake, the gates, the three reel views, the
checked export. It stops at the first red and prints what to do; `--resume` carries on from there.
`--steps=merge,debt` runs a part, `--dry-run` only lists them.

**Refuses:** a worktree on `main`, `master`, a lane being merged or a detached head; a dirty tree; a
merge in progress; a lane that does not exist. **It cannot push:** every git call goes through a short
list of verbs, and `push`, `checkout`, `reset` and `branch` throw before git is called.
A conflict only on a lane's `JOURNAL.md` or `REPORT.md` takes the lane's copy. A conflict on
`tools/debt/baseline.json` (alone or beside those) takes the looser of both sides per metric and file,
keeps both sides' accepted reasons (`tools/debt/merge_baseline.mjs`), says so in the output, and the
debt step re-ratchets it to the merged tree. Any other conflict stops.

Each step's output goes to `build/merge/logs/<step>.log` while it runs (tail it). A step past its limit
(`--timeout`, at least 65 min for reels and 90 for gates) has its whole process tree killed by
`step_guard.mjs`, Godot included, and its log ends `morning: <step>: timed out after N min`.
After the gates (green or red) it prints one line per evidence kind of that run (`tools/merge/gate_lines.mjs`),
and names any kind written for another commit STALE. Its lines for the n15 scratch integration's real evidence
(read after that run; the run itself predates this print):

```
morning: gates: lint pass: lint: all 16 checks pass over 1428 GDScript files
morning: gates: unit-tests pass: unit-tests: 2529 passed, 0 failed, 2 skipped (GUT, headless)
morning: gates: green
```

## tools/dev/wt_init.mjs: make a fresh worktree able to run the game

```
git worktree add ../gtai-wt/my-lane -b my-lane main
node tools/dev/wt_init.mjs ../gtai-wt/my-lane
```

Copies what a checkout lacks (native DLLs, the baked city, `.godot`, `native/godot-cpp`) from a sibling
worktree and sets `core.hooksPath`, in about 16 s. `--dry-run` shows the plan, `--donor=<worktree>`
picks where from. It never overwrites anything, and it says when a bake came from different code than
your branch, by comparing the git objects. The DLLs are judged by their build stamp (n39, see "The night
run"): a donor's stale pair is refused, not copied on with a note nobody read.

**Refuses (exit 2):** a path that is not a checkout of this game, a donor that does not exist, an
unknown flag. **Unverifiable (exit 3):** no donor has something it needs, or the tree still is not
usable after the copy (judged on your tree afterwards: a donor's bake can be whole for its own chunk
list and short for yours). Also exit 3: the only DLLs on offer are stale for this tree (`--allow-stale`
copies them anyway), or the tree's own DLLs are stale.

## tools/export/export_checked.mjs: a release export that proves its exe

```
node tools/export/export_checked.mjs                       # build/export/windows/RTAI.exe
node tools/export/export_checked.mjs --out=../build/export/try/RTAI.exe
```

Checks every baked chunk against `city_chunks.sha256` first, makes the output folder (a fresh worktree
has none), exports `windows-showcase`. **Refuses:** a missing or mismatched chunk (it names them; run
the bake, or `node tools/dev/wt_init.mjs .` to copy one), before Godot starts. **Never ok on exit 0
alone:** the exe must exist, be non-empty and be written by this run, or it says `wrote no`, `empty`
or `did not rewrite`.

## tools/export/look.mjs: play the release build, and the editor's build the same way

```
node tools/export/look.mjs --exe=build/export/windows-test/RTAI-test.exe --out=build/look/a --seconds=40 --keys=2000:5 --shots=9000
node tools/export/look.mjs --editor --out=build/look/b --scene=res://dev/arena/arena.tscn --take=1500+61 -- --boss=kronk --bot=boss --seed=3
```

A release template refuses a scene argument and has no `-s` script, but it reads an `override.cfg` beside the exe, as the
editor's build reads one beside `project.godot`. The tool writes one (the scene, and `look_probe.gd` as one more autoload) and
removes it afterwards. The probe presses keys, holds the stick of a car, saves pictures and writes when the first frame was drawn
and the first step made, and every frame's time. `--take` saves the same ticks of both builds as jpg. `windows-test` is the
preset to export for it: it ships the modes of the test menu. `--maxfps=60` sets the engine's limiter from the
start, and the summary counts the pictures in which the game made no step (`again`) and two or more (`leftOut`). **Refuses:** an `override.cfg` that is there already.

## Stop at the first script error (`tools/dev/run.mjs`, `tools/film/film.mjs`)

```
node tools/dev/run.mjs res://dev/my_scene.tscn --timeout=150
# FAIL stopped at the first script error after 4.5 s (--keep-going to wait it out); SCRIPT ERROR 3 (first res://dev/my_scene.gd:5); ...
```

A dev scene whose script does not parse used to leave the engine idling until the timeout: the
verdict was FAIL anyway, but only after 150 s. Both front doors now kill the run 1.5 s after the first
`SCRIPT ERROR`, `Parse Error`, `Compile Error` or `Failed to load script` line, keeping the lines under
it so the verdict still names the file and line. `--keep-going` waits for the entry to end or time out
(for a run whose later errors you want in the log). Built on `runProcess`'s `stopOn` option in
`tools/lib/godot.mjs`; the gates do not use it, they report every error.

## A flag nothing reads is refused (`tools/dev/run.mjs`, `tools/dev/flag_index.mjs`)

```
node tools/dev/run.mjs cursor_sweep --dry-run -- --rigs --rivet-windup=of
# run: unknown flag --rivet-windup=of for res://dev/rivet_motion/cursor_sweep.tscn (did you mean --rivet-windup=off?)
# run: refused before launch; flags checked against the project's flag literals (no declared spec): 2 (--any-flag launches it unchecked)
```

An entry with its own `const KNOWN_FLAGS` is checked against that list, as before. An entry without
one used to launch "flags unchecked", so hero's `--ohm-hand=sim` (CastFlags reads
`--ghost-ohm-hand=sim`) ran and gave a 0.0 % before/after. Now every flag is checked against the
string literals of our GDScript (not unit/integration tests, not addons): the name must be read
somewhere (`"--x"`, `"--x="` or `"--x=<v>"`), and when it is only read as exact values
(`arg == "--x=sim"`), the value must be one of them. A family prefix (`begins_with("--ghost-")`)
does not make a longer name known. The suggestion is the nearest literal (a swap of two letters is
one edit) or the one known name that ends in the passed one (`--ohm-hand` -> `--ghost-ohm-hand`).
`--any-flag` skips the check (a flag built at run time; none existed on 2026-11-11) and the verdict
says `flags unchecked: no declared spec`. `tools/film/film.mjs` checks the game flags after its `--`
with the same index (it used to check names only, so a wrong value of an exact read passed).

## A flag a helper matches but its caller never routes (lint `flag-routes`, `tools/style/flag_routes.mjs`)

```
project/features/characters/cast_flags.gd:65: "--rivet-walk-armed=off" is matched in _walk() but no caller routes it there (guard: arg.begins_with("--rivet-walk=") or arg.begins_with("--rivet-swipe") or arg.begins_with("--rivet-bob")): it can never fire
```

That is main's `cast_flags.gd` from c8d71e34a (2026-11-09) to 05e519be8. A function-size split moved
`--rivet-walk-armed=off` and `--rivet-stride=off` into `_walk`, but the guard stayed narrow, so both flags did
nothing for two nights. For every `func _name(<v>: String)`, each `"--..."` literal in its body must pass the
`if`/`elif` condition above some `_name(<v>)` call in the same file. The condition is made of `<v>.begins_with("P")`,
`<v> == "L"` and `<v> in CONST` (a same-file string list), joined by `or`. A guard with anything else is not judged.
It takes 0.1 s over the tree. The flag index above cannot see this, because the literal does exist: it just never fires.

## A dev run draws the current pixels at a fixed step (`tools/dev/run.mjs`)

```
node tools/dev/run.mjs stride_film -- --rigs --ppm=64 --film-out=C:/tmp/walk
# run: 1 asset(s) changed since the last import (res://.../tonnage_walk8.png): running --import first, ...
```

A plain `--path project <scene>` run does not re-import a PNG you just repacked, so a before/after can
be pixel-identical. `dev/run.mjs` now re-imports any asset whose source no longer matches its import
(as `film.mjs` does) before it launches. An entry that films every tick declares
`const FIXED_FPS: int = 60` and always gets `--fixed-fps 60`: under contention real-time frames skip
ticks (hero dropped 28 of 64 grabs). It is not the default, because the arena and the benches quit by
themselves too, and a fixed step would distort a bench or speed up a windowed scene. `--fixed-fps=<n>`
on the command line still wins.

**Unverifiable (exit 3):** an asset still does not match its import after `--import`; nothing is launched.

**Refuses (exit 1, `film.mjs` too):** a changed asset that is a Git LFS pointer (`git show HEAD:<png> > <png>`
writes one; restore with `git checkout -- <png> <png>.import`), before anything imports it, so its `.import`
is not rewritten `valid=false`; and an `--import` that exits 0 but prints `Error importing` or
`ERR_FILE_CORRUPT`, with those lines. Godot alone would film without the texture and report 0 SCRIPT ERROR.

## A misspelled `--select` name no longer costs the run (`tools/tests/run_unit.mjs`)

```
node tools/tests/run_unit.mjs --select=test_sim_clock,test_sim_clok
# note: --select=test_sim_clok matches no test file (did you mean test_sim_clock?): the other 1 file(s) run, and this run cannot pass
# unit-tests: UNVERIFIABLE: --select=test_sim_clok matched no test file and never ran (5 passed, 0 failed, 0 skipped in the rest)
```

One wrong name in a `--select` list used to exit 2 and run nothing, which cost a gate slot on a busy
machine. Now the names that match run, the one that does not is named with the nearest test file,
and a green run exits **3 (unverifiable)**, never 0: the file you asked for did not run, so the run
cannot vouch for it. A failure in the files that ran still exits 1. When no name matches at all it is
still exit 2 before Godot starts, now with the suggestion. A glob gets no substring guess.

## Scenario progress (`run_scenarios.gd`, `tools/tests/run_scenarios.mjs`)

```
node tools/tests/run_scenarios.mjs --only=autosave_input,arena_range
# run_scenarios: [1/2] arena_range ok, 3.5 s
# run_scenarios: [2/2] autosave_input ok, 10.8 s
# scenario-tests: 2 passed (headless)
```

The suite prints one line per scenario as it finishes, live through the tools runner and on stderr
when you run Godot directly, so a ten-minute run on a shared machine shows where it is. Send the run
to a file rather than through `tail`: the verdict is the last `run_scenarios: N ran, M failed` line.
`--only` takes exact names; an unknown name exits 2 before anything runs.

## The full suites in parts (`--parts`, `tools/tests/parts.mjs`)

```bash
node tools/tests/run_unit.mjs --parts=3          # also with --select, --changed, --failed
node tools/tests/run_scenarios.mjs --parts=3     # also with --only, --changed
node tools/tests/run_unit.mjs --part=2/3         # one part alone (a GitHub job); run_scenarios too
```

n engines side by side, the files split evenly by each one's last wall time (`tools/tests/part_times.json`
committed, `build/test-results/part-times.json` this checkout's, a new file the median), and one report at
the end: counts, JUnit, log, leaks, triage, flaky re-run. Every file must report; a part that crashes, times
out or writes nothing names its missing files and the run is red. Each part has a private `user://` under
the temp dir. `load_all` runs beside the parts. Each engine passes the memory budget by itself, started one
after another, so with no room they run one by one. A unit part keeps the 10 min step limit. `--part` splits
by the committed times only, so separate machines agree; `load_all` runs in part 1 alone. A scenario budget
missed beside the other parts is CONTENDED and re-judged alone. Without these flags nothing changes.

## Reel progress (`tools/reel/run_reels.mjs`)

```
node tools/reel/run_reels.mjs --out=build/reels --views=top
# run_reels: top chapter 1 <name> 3/3 down        (one per finished chapter, on stderr)
# run_reels: [1/1] top OK, 640 s; log build/reels/1-top.log
# top: OK; code 0; log build/reels/1-top.log
```

Each view's verdict prints the moment that view ends, and its log is written line by line as Godot
runs, so a wrapper killed at a tool's background limit still leaves the partial log of the view it
was in and the verdicts of the views before it. Three views take 30 min or more on a shared
machine: run one `--views=<view>` per command when your shell has a shorter limit. It refuses an
unknown view name or a non-integer `--expect` (exit 2) before anything launches.

## The night runner's live control (PoF `games/gtai/night/night.mjs`, branch `n11-runner`)

```
node games/gtai/night/night.mjs stop --root C:/Users/kazda/kiro/gtai-n11 --lane hero --now
node games/gtai/night/night.mjs schedule --root C:/Users/kazda/kiro/gtai-n11 --until 07:00 --freeze 06:30 --report-at 06:40
node games/gtai/night/night.mjs status --root C:/Users/kazda/kiro/gtai-n11 --siblings C:/Users/kazda/kiro/gtai-n11t
```

Run from the PoF checkout. A running night re-reads `<root>/control.json` at each lane's next step:
`stop` ends the night or the named lanes (the session in flight ends first; `--now` kills only those
lanes' sessions), `schedule` moves the times and checks the change against the running night's own
`<root>/times.json`, `status --siblings` flags a loop gone silent or a launch that never started.
`--reserve-min 90` on `run` keeps the last open billing path for the freeze and report sessions.
**Refuses:** a bad time, freeze after report-at, report-at not before until, a time already passed,
and an earlier `--until` alone when it would move the freeze or report into the past (name all three).

## A test that kills a child on a timer (`tools/lib/node_start.mjs`)

```
import { budgetMs } from '../lib/node_start.mjs';
const limit = budgetMs(1800, 1); // what you mean (1.8 s) + one cold node start, measured now
```

The timer starts before the child's first line runs, and a cold `node` start is 0.1 s on a quiet machine
and seconds beside two Godot runs. A fixed budget that holds a node start is a flake (n15: morning_run and
step_guard.break). `budgetMs(base, starts)` adds 3x the measured start per start. Prove a timer test with
every node start delayed: `SLOW_MS=2500 NODE_OPTIONS="--require <a file with
Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, Number(process.env.SLOW_MS))>" node --test <file>`.

`node tools/lint/lint.mjs` names every failing tool test (`FAILED <file:line:col> <name>`); a check's issue
lines past 40 go to `build/lint/<check>.txt`, and the last line printed says where and how many.

Film a ghost in both native-scale views with `node tools/film/ghost_films.mjs --ghost=kerf --look=spectral --out=build/ghosts --takes=move,attack,close --stills=163`. Each take gets a 1920 by 1080 movie and a JPEG poster. Turn stills use 64 px/m.

Use `node tools/film/ghost_films.mjs --all --look=spectral --out=build/ghosts --name=all_ghosts_32` for a 40-second reel. Each form gets five seconds of movement and five seconds of attack at 32 px/m. The JPEG poster shows Tonnage at arena tick 163.

## The night run: `tools/night/`, `tools/native/`, the Temp sweep (n39)

A night is a name (`n40`): lanes are the worktrees on `<night>-<lane>` branches, the integration worktree
is the one on `int-<night>`. Nine commands replace the director's hand work; each ends with one verdict
line, changes nothing under `--dry-run` (clean: without `--apply`), and never touches `main`.

```
node tools/night/night.mjs setup  --night=n40 --lanes=unify,gfx,foes --int [--base=main] [--reuse=<idle worktree,...>] [--donor=<worktree>] [--dry-run]
node tools/night/night.mjs status --night=n40 [--since=13:05]  # per lane: ahead, behind, last commit, dirty, REPORT, DLLs, live runs, conflicts; `finished` = report committed since, tree clean
node tools/night/night.mjs collect --night=n40 [--masters=<dir>] [--out=<file.md>] [--json]   # reports, flags and takes per lane, checked
node tools/night/night.mjs rehearse --night=n40 [--lanes=unify,gfx,foes] [--lint=scoped|full|off] [--keep]   # the merge, on a throwaway worktree
node tools/night/night.mjs merge  --night=n40 [--lanes=unify,gfx,foes] [--lint=scoped|full|off] [--steps=...] [--debt-reason="<why>"] [--dry-run] [--resume]
node tools/night/night.mjs clean  --night=n40 [--older=60] [--lanes] [--apply]
node tools/night/night.mjs close  --night=n40 --since=18:10 [--lanes=tooling,unify,gfx] [--wait=240] [--smoke=quick|headless|both|soak|all|off] [--page=<dir>] [--resume] [--dry-run]
```

- **setup** keeps a lane that exists (fast-forwarding a clean one with no commits), re-points its folder or a
  `--reuse` worktree to the new branch (the 1 GB checkout and import cache stay), adds the rest, then runs
  `wt_init` on each, copies fresh DLLs in and gives the lane this worktree's gdformat/gdlint pass cache (its
  first lint does not re-judge every script). It only adds, switches and fast-forwards.
- **status** defaults `--base` to `int-<night>`, so a merged lane reads 0 ahead. `--json` for a page. Its
  `conflicts with` column names, for each lane, the lanes whose committed head it would conflict with and the
  files (`git merge-tree`, pair by pair, about 4 s for ten lanes): the one thing in the table a lane can still
  fix before the merge window.
- **collect** gathers what each lane left for the morning page: its REPORT, its commits since the lanes
  forked, the flag rows it added, and the takes its `frames.json` lists in `gtai-masters/<night>/<lane>/`
  (best first). It names a lane with no committed REPORT, no or a broken `frames.json`, a take the list
  names that is not on disk, or more than 3 GB of takes; `--out` writes the page, `--json` feeds one.
- **rehearse** really merges every lane, in order, into a throwaway worktree in Temp (branch
  `rehearse-<night>-<pid>`, both removed at the end) and runs the per-lane lint, the fast tool tests once
  and the debt check there. It does not stop: a conflicting lane is left out and named, a red lint is
  recorded, the next lane goes on. Verdict: `OK`, `NEEDS --debt-reason` (everything merges and lints, the
  merged debt is over the baseline), or `WOULD STOP` (a conflict, a red lint or red tool tests). One
  run before the merge window lists everything a person will have to settle; `merge --dry-run` is the 6 s
  version that sees textual conflicts only. Without `--lanes` it takes every lane, tooling first. Like the
  merge it says which lanes hold uncommitted work (a builder cut off mid-step): that work is not merged.
- **merge** is `tools/merge/morning.mjs` with the night's steps: per lane `git merge --no-ff`, a conflict stops
  with the files named, then lint (`scoped`: whole-tree checks + gdformat/gdlint on the lane's files; a lane
  that touched `tools/` gets the full lint), then `native` (sync fresh DLLs in, build only if no worktree has
  them), `gates` (the tool tests, `run_unit`, `run_scenarios`: each once), `debt` (the fold). Red: fix,
  commit, `--resume`. The lint after a lane runs without the tool tests (`--no-tool-tests`; a flag row is a
  tool-test input, so they were 3 min after every lane), and a lint whose only red check is the debt ratchet
  does not stop the merge: each lane accepted its own debt, the merged sums are for the debt step to fold
  once (`--debt-reason`). The integration worktree gets this worktree's gdformat/gdlint pass cache.
- **close** is the director's whole after-round in one line: `wait` (`status --since`: every lane's REPORT
  committed since the round began and its tree clean; not yet: it stops and names them, or `--wait=<min>`
  looks again every `--poll` minutes), `merge` (the command above, all its steps: lint per merge, DLLs, the
  gates once, the debt fold), `smoke --tree=<int>` (`--smoke`: `quick` by default since n40: headless on the
  off and on arms, four windowed cases short, each boss 40 s with the night on; 16 min of runs measured on int-n40
  before the bosses were added, ~4 more) and `page --night`
  (`--page=<dir>`, else `<int>/build/night-close/page`). It stops at the first conflict or red step with the
  files or failures named and prints the same line with `--resume`: green steps are skipped and a merge that
  stopped resumes from its own record. `<int>/build/night-close/close.md` has each step's verdict line, time
  and log. `--dry-run` reads the lanes' state, runs `merge --dry-run`, prints the smoke and page commands and
  ends with the close's time a step at a time against the hour (`MINUTES` in `close.mjs`). The smoke and page
  steps run the copies of `smoke.mjs` / `page.mjs` beside the `close.mjs` you started: run close from a tree
  with tonight's tooling (the tooling lane's worktree), not from an older checkout.
  `--lanes` sets the merge order and leaves a lane that will not finish out of both the wait and the merge.
  `--dirty-ok` takes a lane whose REPORT is committed since `--since` as finished even with uncommitted files (a
  stray take or note; only committed work is merged and the merge names the files).
  `--section="Round 4"` makes the page a later round's: `page --section="Round 4" --since=<the same time>` reads
  only that section of each REPORT and leaves out takes filmed before the round (`page.mjs` takes both, and
  `--base=<ref>` to count a lane's commits from the round's base).
  Without `--lanes` it takes every lane of the night, tooling first; a lane is found by its branch, whatever
  its folder is called (`n38-krump` on `n39-squad`), and the command runs from any worktree of the repo, the
  integration worktree included. `--dry-run` prints the order, the command(s) each step would run (with
  `--resume`: `[done]` on what the record already holds) and `git merge-tree`'s conflicts per lane and lane
  pair. Every merged lane, linted lane, gate and step is recorded in `<int>/build/merge-state.json` as it
  goes green, so after a red one the same line with `--resume` goes on from there and runs nothing green
  twice. One gate alone is a step: `--steps=tool-tests`, `--steps=unit`, `--steps=scenarios`
  (`--steps=debt --debt-reason="..."` for the fold); add `--resume` to keep the record.
  A data table (`project/data/tables/*.json`) that conflicts only as text, as when two lanes each added a
  flag row into the same gap of `launch_flags.json`, is merged key by key (`tools/merge/json_merge.mjs`) and
  written canonical; a value both sides changed stops the merge and is named (`flags.alpha.default`). The
  dry run and the commit hook's merge-clash warning judge tables the same way.
- **clean** lists (and with `--apply` ends) the Godot runs the ledger knows in the integration worktree,
  runs the Temp sweep, lists raw `.avi` under the night's `build/` folders and any `rehearse-<night>-*`
  branch a killed rehearsal left.

**The umbrella smoke** (`tools/night/smoke.mjs`, also `night.mjs smoke`; n39 round 2). When the lanes share
one tree, every mode a person will play is launched once per arm, one Godot at a time, through the launcher:

```
node tools/night/smoke.mjs --both --report=<file.md>       # this tree: headless (50 runs, about 15 min), then windowed (42 runs, about 20 min), one report
node tools/night/smoke.mjs [--report=<file.md>]            # the headless pass alone
node tools/night/smoke.mjs --windowed --report=<file.md> --append   # the windowed pass alone, on the second screen
node tools/night/smoke.mjs --rev=int-n39 --report=<file.md>         # a throwaway snapshot of that commit (removed at exit)
node tools/night/smoke.mjs --night=n39 --both --soak --gates --report=<file.md>   # what the merge WOULD produce now: every lane's head merged, throwaway; all three passes, then its unit and scenario gates
node tools/night/smoke.mjs --soak --report=<file.md> --append        # 90 s a fight, windowed, the night on: a boss's second phase, the third wave (12 runs, about 20 min)
node tools/night/smoke.mjs --only=arena,gauntlet --arms=on --frames=300 --list   # narrow it; --list launches nothing
node tools/night/smoke.mjs --quick --report=<file.md>       # the close's pass (night close's default): headless on off/on, 4 windowed cases short, each boss 40 s (about 20 min)
# smoke: FAIL: 40 run(s), 1 failed (1 only with the night on), 0 with a frame-time outlier against the base; first: arena:king@on SCRIPT ERROR at res://features/bosses/king/king_duel.gd:5 (unify)
```

- The cases are the play page's modes (`tools/play/modes.json`, the arena once per boss) plus what
  `tools/night/smoke.json` adds: the flags that put a bot on a mode, the arms (`off` = `--n39=off`, `on` =
  `--n39=on`, `on+stance`, and `on+rain` = the `--sky-n39` the umbrella does not turn on, for the modes that
  draw the city), the dev entries (the arena's pit, gunplay and city fights, and each lane's own showcase
  scene: the foes lab, the soul take, the crowded street, the drive reel), and the folder-to-lane table. A
  new night edits `arms` and `dev` there; 50 headless runs as of n39.
- A run fails on a crash (a crash handler line or an NTSTATUS exit code), a timeout, a `SCRIPT ERROR` / parse /
  compile error (warnings are errors here, so a script warning is a parse error), a flag the game refuses, a
  non-zero exit, or an `ERROR` line its `off` arm does not print (numbers aside; a case with no `off` arm
  has nothing to excuse an error line). Warnings only the night
  prints are listed, not failed. The headless tick cap of the gauntlet is the smoke's own cut-off.
- An `ERROR` line the `off` arm prints too is listed with its owner and fails nothing, unless the commit
  that last wrote that line is one of the night's (`n39(<lane>): ...`): then the night's code runs with the
  night off, the line is "not gated", and the smoke fails.
- Frame times are the game's own hitch log (`--hitch-log`, every frame over 25 ms with its tick and cause),
  read after a 120-frame warm-up. An outlier is a worst frame over 50 ms that is also twice the `off` arm's.
  Frames the recorder blames on `present` or `outside` (the compositor, the whole machine: the neighbours on
  a shared night) are counted apart and never called the build's. `--again=<dir>` judges a finished run's
  files again without launching anything.
- The owner of a failing line is the lane named by the commit that last wrote it (`git blame`: `n39(<lane>):`
  or `Merge n39-<lane>`), else the folder's lane, else `base`.
- Where the game writes a fight frame log (`--frames`: the arena, the gauntlet, survival, the range) the
  report also has "what a frame costs": the CPU work of a frame and the GPU time, median and p99, off beside
  on. It is one run an arm, and on a machine other builders share that is not a measurement: the same
  gauntlet pair read 8.5 -> 12.4 ms and five minutes later 8.8 -> 6.3 ms. So only a median that doubles and
  gains 3 ms is called dearer; a real price is min-of-k on a quiet machine (`tools/perf`).
- **Headless builds few views**: `World` skips its own, and the gauntlet and survival step the whole run
  inside `_ready`. It proves the sim, the tables and every script that loads; the arena builds its views
  even headless. `--windowed` runs the draw code and its frame times include the render; run both.
- `--night=<name>` is the check before the merge window: every lane's committed head is merged, tooling
  first, onto `int-<name>` in a throwaway worktree (branch `rehearse-<name>-smoke<pid>`, both removed at the
  end, also on Ctrl-C) that is given the DLLs, the bake and the import cache, and the smoke runs there. A lane
  that conflicts is left out and named, and the report says which lanes hold uncommitted work (it is in no
  head, so not in the run). `int-<name>` is not touched. `--gates` then runs the merge's two long gates there,
  `run_unit.mjs` and `run_scenarios.mjs` (about 16 min), and adds their verdict lines to the report: a clash
  between two lanes' tests, or a digest that moves with every flag off, is known while the lanes are still
  awake and not in the merge window. One suite, run by one lane; the lanes' own closes stay `--changed`.
- `--soak` is the long look: the fights a person will play (the gauntlet, each boss, survival, quest 1, the
  city, the lanes' fight scenes) windowed with the night on, 5400 frames with the bot and five waves instead
  of one (`smoke.json` `soak`). The short passes stop after a few blows; this one reaches a boss's second
  phase and the third wave. It has no `off` arm: an error line is the night's unless git names an older
  commit for its line.
- The night: `smoke.json` `night` (n40) fills `{night}` in the arms; `--night=<name>` overrides it. The off arm
  is the shipped play line before the night (`--n39=on --n40=off`), on is `--n40=on`: off against on is
  tonight's work alone. Update `night`, the off arm and `owners` when a new night starts.
- A windowed or soak report opens with the screens' state (Windows' Kernel-Power 566: on, or off for idle
  since when; `tools/lib/screen_state.mjs`) and whether presentation throttled (a run where a tenth of the
  settled frames waited on the compositor: its wall times are the display's). n40 measured: screens off for
  idle alone do NOT throttle (three windowed runs, 0-2 `present` frames each).
- Logs: `build/night/smoke/<stamp>/<case>_<arm>.log` and `smoke.json` beside them.

**The play-pass** (`tools/night/play_pass.mjs`, n40). The bots play the soak's fights, windowed, the night on,
90 s each, and the report lists what a player would notice: one row a run, then one line a lane.

```
node tools/night/play_pass.mjs --night=n40 --report=<file.md>    # what the merge would produce now (throwaway tree)
node tools/night/play_pass.mjs --rev=int-n40 --only=gauntlet,arena:king --frames=1800 --report=<file.md>
node tools/night/play_pass.mjs --list
node tools/night/play_pass.mjs --night=n40 --cases=<lanes.json> --report=<file.md>   # + scenes the table does not know: [{id, entry, flags[]}]
```

- Checks (`--play-watch=<json>`, `dev/play_watch`, carried wherever FightFrames is: the arena, the gauntlet,
  survival): a foe idle within 1.6 m of Rivet for 3 s while he loses nothing; a foe still for 5 s out of reach, beyond 3 m
  or pressed to a wall; 10 s of no fight (nobody hurt, no tell, swing or shot, nobody arriving; foes walking about do not count). For every run: error lines (lane by
  git blame; older lines are the base's) and frames over 25 ms after the warm-up.
- `--spans`: NodeSpans in every run; a stutter is then told with the nodes behind its worst frames and sent to the
  lane of the costliest one's folder (gauntlet, 02:30: `ghost_deploy_view.gd 53 ms` -> souls).
- `--recheck-off`: every case with an anomaly plays again with the night off (smoke.json's off arm); what that run
  shows too is marked "also with the night off: not the night's".
- The lane of an anomaly: `play_pass.json` (a foe kind: n39 street kinds foes, bosses duel, the rest squad; a
  case: arena duel, lanes' scenes their lane). Quest 1, the city and the lanes' own scenes have no watch.

**The morning page** (`tools/night/page.mjs`, also `night.mjs page`; n39 round 2). The owner's verdict page
from the lanes' reports and masters, in two steps so a person's pass on the wording is cheap:

```
node tools/night/page.mjs --night=n39 --out=<dir>            # reads reports + frames.json, encodes, writes <dir>
#   edit <dir>/lanes.json: the verdict lines, the order of lanes and media, the lede, shared_calls
node tools/night/page.mjs --from=<dir>/lanes.json --out=<dir>   # the page from the edited file; nothing is encoded twice
node tools/night/page.mjs --night=n39 --out=<dir> --no-media    # only the text, in a second
# page: OK: n39: 10 lane card(s), 40 call(s), 18 clip(s) and 9 still(s), 31.4 MB of 40, 0 outside request(s); <dir>\index.html; edit <dir>\lanes.json and run again with --from=
```

- Per lane, from its `REPORT.md` in its worktree, verbatim but trimmed to whole sentences: the calls ("Calls
  for the owner", split at `Recommendation:` / `Recommend:` / `I recommend`), what the player gets (the "how
  it plays now against the base" section or bold paragraph, else the opening, the design note, the commit
  table), what is still weak (the "still mediocre / weak / wrong" section). The one-line verdict is the
  report's subtitle or the first sentence of what the player gets: **drafted, meant to be rewritten**.
  `sources` in `lanes.json` says where each field came from.
- Media: the first `--max` (3) takes of `gtai-masters/<night>/<lane>/frames.json` that exist. Clips are
  re-encoded inside 1280x720, 30 fps, H.264, no audio, 30 s at most, with a poster jpg; stills become
  jpg (1600 px wide at most); a `.txt` take is shown as a table. The first pass starts at the CRF the cap
  allows for that much film (n39: 285 s for 40 MB starts at CRF 34; measured 2.2 Mbit/s at CRF 27, half that
  every 6 CRF), so the clips are encoded once; a page still over `--cap-mb` gets every clip again at one
  harder CRF computed from the miss, and a page that cannot fit is a FAIL that says by how much.
- The page is one `index.html` beside `v/`: relative paths only, system fonts, no request to anywhere (the
  command checks every `src` / `href` / `poster` / `url()` and fails on an outside one). Its structure and
  style are the director's hand-made page (lane cards, the calls as radios, a copy-verdict button that also
  keeps the answers in `localStorage`). It publishes nothing.
- ffmpeg waits while the governor's status file shows cpu or ram at 70 or more.

**Native DLLs.** They are git-ignored and copied between worktrees, so a build stamps them
(`project/native/bin/gtai_sim.stamp.json`: the git tree object of `native/` and each DLL's hash):

```
node tools/native/build.mjs --check       # FRESH / STALE / UNSTAMPED / MISSING, exit 0 / 1 / 3 / 3
node tools/native/build.mjs [--jobs=4]    # builds both targets only when not fresh, waits for the governor, stamps
node tools/native/sync.mjs [--dry-run]    # copies fresh DLLs + stamp into every worktree on the same native/
```

`wt_init` refuses a donor's stale DLLs (exit 3; `--allow-stale` copies them anyway, loudly), prefers a donor
with fresh ones, and exits 3 for a tree whose own DLLs are stale. `run_unit` and `run_scenarios` print a
`note:` when the DLLs are stale or missing. Measured 2026-12-12: both targets with a cold godot-cpp, `-j4`: 4 min + 4 min.

**Temp.** `node tools/merge/sweep.mjs [--older=<minutes>] [--apply]` lists every `gtai-*` leftover with age,
size and verdict. Stale = older than `--older` (default 360) and owned by no live process (run ledger,
locked worktree, mutate lock, snapshot lease, or a running process whose command line names the folder).
Snapshots themselves now go when their last user exits (see compare's **Disk** note above). The mutation
worktree (`gtai-mutate-<hash>`, about 2 GB, one per checkout root) is kept between runs on purpose (a fresh
one paid a 277 s baseline for one test); `--remove-worktree` on the last run removes it, on any way out of
the run, and the sweep takes an idle one. Tools with their own temp folder
(precommit's index export, merge-clash, release-compile, the gauntlet takes) remove it in a `finally`; what
a kill leaves is the sweep's.

## tools/play/play.mjs: how to play this build, one page (n39)

```
node tools/play/play.mjs                      # prints the game modes, writes build/play/PLAY.md
node tools/play/play.mjs --shell=bash --with=--seed=7 --out=<file.md> --all
node tools/play/play.mjs --check              # only: does tools/play/modes.json still match the tree
node tools/play/play.mjs --dry-run            # prints the modes, writes nothing
# play: OK: 9 modes, 4 switch(es) added 2026-12-12, 127 dev entries; the page is ...\build\play\PLAY.md
```

Ready-to-paste launch lines (PowerShell by default, absolute paths, `--position 0,1440`) for every
playable mode, one per boss for the arena, then the night's switches and every dev entry with its own
flags. Nothing on the page is typed by hand except `tools/play/modes.json` (which scenes are modes and
the flags a mode needs): the night's switches are the registry rows added on its newest date (an
"umbrella" row such as `--n39` goes on every line), the bosses come from `bosses.json`, the dev entries
are every `project/dev` script that declares `KNOWN_FLAGS`. A mode whose scene moved or whose flag was
retired is exit 1 with the line named, and `play.test.mjs` runs that check in lint.

## Lint skips files that already passed (`tools/lint/pass_cache.mjs`, n39)

`gdformat --check` and `gdlint` judge a file by that file alone, and were 82 s + 93 s of every full lint
(3330 files, a loaded night machine). `node tools/lint/lint.mjs` and the commit hook now skip a file whose
bytes passed under the same gdtoolkit version, flags and rc file; the summary says how many
(`gdformat: 3329, gdlint: 3329 unchanged since they passed`). A failing file is never cached. The cache is
`build/lint-cache/*.json` (per worktree, git-ignored). `--no-cache` judges everything, and the gates
(`tools/evidence/run.mjs`) always do.

The tool tests (154-168 s of a full lint, sequential under the governor) are skipped by the same full lint
when nothing they could read changed since they last passed in this worktree
(`tools/lint/tool_test_stamp.mjs`). The rule is the commit hook's own `narrow()` over every path that
differs from that green tree: a path outside project/ (tools/, AGENTS.md, ...), `project/project.godot`,
`project/data/`, `project/dev/` or a `join(ROOT, '<path>')` literal of a test runs them and is named;
feature code, tests and docs do not. The check line says `ok   tool-tests (not run: <why>)`. `--no-cache`
runs them, and the gates always do. The commit hook still narrows by its staged paths; when it widens to the
full lint (a path outside project/ is staged) and lints the worktree in place, the same record applies, so
a lint that was green on these very bytes a minute before the commit is not paid twice (measured on a
tooling commit: 3 min 54 s -> 10 s).

When they do run (n39 round 2): the fast tier, 193 of the 212 files, runs in ONE node process
(`--test-isolation=none`): most of those files cost more to start than to test (median 151 ms a file under
load). Measured, the same 1595 tests: 64.7 s a process a file under the night's load and 44 s idle, against
39 s and 35 s in one process. One process shares globals between files, so a red run there proves nothing
alone: the tier is run again a process per file and only that verdict counts (a green run is never run
twice). The slow tier (process trees, timers, real git) keeps a process per file. `node
tools/tests/run_tools.mjs --all --times` runs every file alone and prints the twenty slowest. At 02:20 on
2026-12-13 they were 150 s of the 210 s: `night.test.mjs` 36 s and `film/kill_reel_scout.break.test.mjs`
27 s (one test of it is 20 s), then `film/kill_reel.test.mjs` 9 s and eight files between 5 and 7 s that
each spawn real git or a process tree.

## `run_unit` imports only when an import would read the change (`tools/tests/import_stamp.mjs`, n39)

The explicit `--import` before GUT ran whenever project/ differed from the last import or HEAD had moved,
so every script edit and every commit paid it (20 s of a 34 s `run_unit --changed` on a leaf script). An
import reads assets and the class list, not script bodies or data tables: when the only paths that differ
from the last import are `*.gd` and `project/data/**/*.json`, and the class cache is fresh (a new, moved or
removed `class_name` makes it stale), the run says `import skipped (only scripts and data tables changed
since the last import: N file(s); class cache fresh)`. Anything else (an asset, a scene, a `.uid`,
`project.godot`) imports and names the first such path; `--import` forces it.

## Command reference

Moved from AGENTS.md on 2026-12-02 (09 CH-11) to keep AGENTS.md short; the rows are unchanged.

| Command | `just` recipe | What it does |
|---|---|---|
| `node tools/achievements/gen.mjs validate\|emit\|--check` | `just ach` | achievements schema + ACH-04 rules; emits `AchIds` and runtime JSON |
| `node tools/native/build.mjs --force --targets=template_debug` (scons underneath, plus the build stamp; `cd native && scons ... tests` for the core tests) | `just native` | builds the CitySim GDExtension (+ `scons tests`: the standalone core tests); then `--import` once so Godot registers it |
| `node tools/native/build.mjs [--check] [--jobs=4] [--targets=<a,b>] [--force] [--dry-run]` | | builds the DLLs from this tree's `native/` only when they are not fresh, waits for the governor (cpu and ram under 70 %), writes the build stamp; `--check` is one line and exit 0 fresh / 1 stale / 3 unstamped or missing |
| `node tools/native/sync.mjs [--from=<worktree>] [--to=<worktree,...>] [--dry-run]` | | copies fresh DLLs + stamp into every worktree on the same `native/` (skips other code, reports `IN USE`); exit 3 when the source is not fresh |
| `node tools/night/night.mjs setup\|status\|collect\|rehearse\|merge\|clean --night=<name> ...` | | the night run: lane worktrees from a base, the lanes' table, what each lane left (report, flags, takes; checked), a rehearsal of the merge on a throwaway worktree, the ordered merge with lint per lane + unit/scenario gate + debt fold, and the cleanup (section above) |
| `node tools/merge/sweep.mjs [--older=<minutes>] [--apply]` | | `gtai-*` Temp leftovers with age, size, owner and verdict; `--apply` removes the stale ones (no live owner, older than `--older`, default 360 min) |
| `node tools/play/play.mjs [--out=<file.md>] [--shell=powershell\|bash] [--with=<flags>] [--all] [--check] [--dry-run]` | | "how to play this build": launch lines for every mode (one per boss), the night's switches, every dev entry, generated from `modes.json`, the flag registry, `bosses.json` and the entries' `KNOWN_FLAGS`; writes `build/play/PLAY.md` |
| `node tools/survey/survey.mjs [<target\|prefix>...] [--list] [--with-player] [--out=<dir>] [--dry-run]` | | survey captures for the Floor Plan: an area's real level content seen straight down (`top`, 90 degrees) with no combat, tiled at a fixed px/m and stitched. Targets come from the tables: the prologue yard, each `bosses.json` arena on its dev-arena area, the whole city (4 px/m), each zone (8 px/m; the docks in four pieces), quest 1's street and each `places.json` place (16 px/m). A stage scene runs 30 frames, then the tree pauses and every actor, fx, marker and HUD layer is hidden (the dressing on the actor layer stays: `project/dev/survey/survey_stage.gd` DRESSING); the city is built with no crowd or traffic and a world that never ticks. Writes `<name>.png`, `<name>.webp` (longest side 2048 px, under 1.5 MB) and `survey.json` (`gtai.survey/1`: `boundsM` in world metres, px/m, tiles, commit) to `build/survey/<stamp>/`; about 2.5 min for all |
| `node tools/tests/run_parity.mjs` | `just parity` | NAT-06 gate: native vs GDScript reference, 1200 steps exact + a planted mutation caught |
| `"$GODOT_BIN" --headless --path project -s res://dev/bake_city.gd [-- --check]` | `just bake` | bakes the 256 GTCH chunks (git-ignored) + the golden hash list; `--check` = AST-12 |
| `node tools/bench/run.mjs [--headless]` | `just bench` | exports `windows-bench`, runs the crowded drive + 400-actor riot, judges section 20 |
| `"$GODOT_BIN" --headless --path project -s res://dev/bench/rig_bench.gd -- --out=build/evidence/rig-bench.json` | | F-09b rig stress at 50 and 200 people (16 full rigs, the rest baked), judges the section 20 rig cost |
| `"$GODOT_BIN" --headless --path project -s res://dev/sim/car_route_trails.gd -- --out=<abs path, no ext> [--seconds=60]` | | the reference sim's real car code on a hand-made map (roads ending at a plaza, a kerb, void): trails at 4 px/m, each U-turn boxed, `.png` + `.json` (U-turns per car and the tile ahead). Run it in two worktrees for a routing before/after |
| `"$GODOT_BIN" --headless --path project -s res://dev/sim/city_audit.gd -- --out=<abs path, no ext> [--zone=<id>]` | | w07 VC-12 city arena audit: generates the city in memory and writes per 64 m window and per zone walkable m2 by kind, cover pieces per 100 m2 and per 10 m of sidewalk, parked cars per 100 m of kerb, sight lines, enclosed spaces with entrances and dead ends (`gtai.city-audit/1` `.json`) + a cover heat map `.png`; about 45 s. Baseline: `evidence/week/07-vehicles-city/audit_v35.*` |
| `"$GODOT_BIN" --headless --path project -s res://dev/sim/drive_course.gd -- --out=<abs path, no ext> [--arm=<label>]` | | w07 VC-10 drive course: `VehicleAutopilot` drives a sedan through `VehicleService` on a hand-made 2 x 2-block square (four junction turns, one fast, a slalom between two parked cars), then a sweep of right turns at 8-20 m/s without the handbrake; `gtai.drive-course/1` JSON (lap ticks, wall contacts, hp lost, handbrake and sidewalk ticks, junction entry speeds, max slip, highest clean entry). Baseline: `evidence/week/07-vehicles-city/drive_course_shipped_car.json` |
| `"$GODOT_BIN" --rendering-driver d3d12 --path project -s res://dev/showcase/rig_showcase.gd` | | Rivet, cops and peds at 32 and 48 px/m with `look_d4` + the baked crowd atlas -> `build/evidence/frames/` (needs a GPU) |
| `node tools/evidence/run.mjs [--no-parity] [--no-bench] [--bench-headless] [--no-release]` | | also writes `scenario-tests`, `parity`, `export-audit` (release-compile), `bench` evidence |
| `node tools/mutate/mutate.mjs --file=<project-relative .gd> [--max=N] [--lines=<n,a-b>] [--tests=<basenames>] [--oracle=tests\|bake-check\|tests,bake-check] [--json]` | `just mutate` | plants single-line faults in a temp worktree at HEAD. The default runs mapped tests. Use `bake-check` for city generator golden hashes, or combine both in order. Commit first and quote killed/(killed+survived) before claiming "planted faults caught". See `tools/mutate/README.md` |
| `node tools/tests/release_compile.mjs` | | compiles what a release export ships (a temp copy without `tests/`, `dev/`, `addons/gut`); exit 1 names any script that only compiles with dev code present |
| `node tools/tests/test_map.mjs [<paths>] [--why=<test>] [--history[=600]]` | | what `--changed`/mutate select and why: res:// refs (exact or nearest ancestor dir), tables, class/autoload names plus one dependent hop (`tools/tests/reach_index.mjs`, `reachOf(changed, index)` -> per-test chains); `--why` prints the chain (exit 1 not reached); `--history` replays the last N non-merge commits (FULL share, mean files). dev/ nothing names and tests/scenarios map to no unit tests; autoloads, schemas, support and unreferenced assets stay FULL |
| `node --test "tools/evidence/*.test.mjs"` | | evidence scope (`tools/evidence/scope.mjs`): docs/**, evidence/** and root JOURNAL.md / REPORT.md are inert. `run.mjs` refuses only code dirt, an inert-only dirty tree runs and every summary ends `[inert: N docs/evidence paths uncommitted]`, and import churn fails unit-tests only on code paths. The guard test fails if an evidence-kind tool starts reading an inert root |
| `node tools/perf/fight_gate.mjs [--arms=off:<flags>,on:<flags>] [--scenes=city,horde] [--rounds=6] [--quiet=<cores>] [--no-export]` | | the combat frame gate (n12): exports windows-showcase, runs reel chapter 18's city block fight and the arena horde under the Gatling, both at combo 32 px/m, release, 1080p, vsync off, `--fixed-fps 60`; per arm frame p50 / p99 / worst / frames over 25 ms, process CPU s and the cores OTHER processes took (any process, not only Godot); the first arm gets an identical A/A twin, so every table prints its own noise floor, and each other arm is a paired delta per round with a CI95 and a sign test. Before/after = two flag sets on one build. `--quiet` waits before each run while the machine is busier. Writes `build/perf/fight-gate/<stamp>/gate.json` (`gtai.fight-gate/1`); about 2 min a round. v2 (PF-04): per arm a min-of-k series (frames aligned by tick: the per-frame minimum over rounds), its p50/p99/max, alignment rate and repeatable spikes; GPU busy and other GPU apps (nvidia-smi); arms `name@<export dir>:flags` and `name:flags^ENV=V`; VOID (exit 3) when the A/A p50 half-width > `--floor-max` (0.3) or others' cores > `--load-max` (2). Dev command, not an evidence kind: its verdict is relative to its own A/A, and the absolute section 20 limits are the bench's |
| `node tools/perf/check.mjs [--scenes=city,street,range] [--update] [--accept-regression="<why>"]` | | PF-05, the per-lane perf COUNTS check (any machine state, no lock): runs each scene once windowed with FightFrames and compares draw calls p50/p99/max (+8 % or +30), nodes max/end (+10 %), texture MB at the end (+32), pipelines after the first second, cold/late strip decodes and orphans (any rise) with `tools/perf/baseline.json`; `--update` only tightens, a rise needs `--accept-regression`. Lanes touching features/boot/core/render/native/shaders/.png.import paste its PASS/FAIL lines. Never quote its ms |
| `node tools/perf/reserve.mjs --minutes=<n> --reason=<text> -- <command>` (`--hold`, `--status`, `--release`) | | PF-14 perf window: while held, every other non-perf `runGodot` waits (ETA a minute, never past the end; 60 min cap; a dead holder is ignored; `GTAI_IGNORE_RESERVATION=1` escapes). `node tools/perf/nightly.mjs` runs the PF-01 set (fight_gate with A/A, the WLD-08 bench when native/city/crowd changed) inside one |
| `node tools/perf/street_ab.mjs run --out=<dir> --arm=<name> [--seeds=7,1,3] [--waves=2] [--shots=<ticks>] [--headless] [--play] [--bare] [--series] [-- <game flags>]`, then `... compare --out=<dir> <armA> <armB>` or `... waves --out=<dir> <arm>...` | | n45: what a gauntlet frame costs by node, whole and as wave 2 opens, for two builds or two flag sets on one seed; with `--shots` the stills of both laid over one another instead; `waves` tells each wave's first four seconds from its rest (slow frames, draw calls) |
| `node tools/perf/long_frames.mjs run --out=<dir> [--arm=<name>] [--seeds=2] [--rounds=3] [--drive=chase] [--secs=31] [--headless] [-- <game flags>]`, then `... list --out=<dir> [--arm=<name>] [--ms=100]` | | the long frames of a drive through the city, each with its tick, the phase that took the time, the hitch log's cause, the files read in it and what happened for the first time in it; then the ticks that come again in two rounds of one seed: only those are the game's, the others are the machine's (`outside`, `present`) |
| `node tools/perf/hitches.mjs <file\|dir> [--top=10] [--json]` | | TEL-03 v2 hitch logs (`user://logs/hitches/<utc>-<pid>.jsonl`, one per process, header first; `--hitch-log=<path>` names it): per session frames over 25 ms by cause (outside, pipeline, game, render, present, script, flush, pump), phase means, top frames with ticks |
| `node tools/perf/textures.mjs [--top=30] [--depth=3] [--json]` | | texture inventory: GPU MB per folder and format if resident, the largest files, `.ctex` on disk. The `textures` lint plug-in (`tools/lint/checks/textures.mjs`) holds `tools/lint/texture_policy.json` with a shrink-only baseline |
| `node tools/tests/run_unit.mjs --failed` | | re-runs only the files that failed in the previous `build/test-results/unit-tests.junit.xml` (exit 2 if there is none). Every red run prints one triage block per failure (cause lines from junit + the ERROR/at:/frame under that test in the log; verdict REACHED by <path> / FULL / UNMAPPED: the map is not exhaustive / UNREACHED (only after an exhaustive referrer walk) / PARSE <file:line>; flake history; paste-ready rerun) and writes `build/test-results/unit-triage.json` (`gtai.unit-triage/1`): read that instead of grepping the log |
| (stub) | `just export`, `just audit` | land with the first export ticket |

Godot launcher extras (`tools/lib/godot.mjs`): when `GTAI_CAP_STATUS` names a live RAM-cap status file, every `runGodot` first waits for its turn and until its `GTAI_GODOT_EST_MB` (1200) fits under `GTAI_MEM_BUDGET_MB` (80 % of the cap), giving up after `GTAI_MEM_WAIT_MAX_S` (1800; `tools/lib/mem_budget.mjs`); every `runGodot` first runs `--import` when the class
cache is stale (`tools/lib/class_cache.mjs`; once per process, logged, not for `--import` itself; an import may take 20 min, any other run 10), so a
merge no longer leaves scenarios/parity/bench on a stale cache. `node tools/godot/check.mjs <res://path|file>...`
is the safe parse check (`--check-only` for `.gd`, a throwaway load for `.tscn/.tres`; 60 s tree-kill;
exit 0 ok, 1 errors, 2 usage). Every run registers in a machine-wide ledger (`%LOCALAPPDATA%/gtai/runs`,
override `GTAI_RUNS_DIR`; `tools/lib/run_ledger.mjs`). `run_scenarios.mjs` passes `GTAI_CONTENTION`/`GTAI_CONTENTION_FILE`;
a miss of the two wall-clock budgets (city_chase nav 2 ms, rig_stress p50 1 ms) while others run logs
`CONTENDED: <metric> ...` and passes, then those scenarios are re-run alone once the machine is quiet
(`--quiet-wait=<min>`, `--only=<names>`); an idle-machine miss FAILS, a machine that never quiets leaves the
summary saying CONTENDED. `GTAI_BUDGET_SCALE=0.001` (test only) forces the miss. `tools/bench/run.mjs` queues FIFO
behind other runs and `bench.lock` with an ETA (`--wait=<min>`, default 20, then it runs flagged CONTENDED).
