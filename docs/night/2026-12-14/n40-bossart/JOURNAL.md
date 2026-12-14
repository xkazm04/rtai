# n40 bossart journal (flag `--bossart-n40`, also under `--n40=on`)

## Design note

What I saw (00:40-00:55): the five duels filmed under `--n40=on` (`tools/bosses/take.mjs --bot=humanduel`,
seed 1, 1500 ticks, `build/n40/base/<boss>_hd/`), a per-blow strip each (`tools/bossart/strip.mjs`), and the
ticks where unify's brace is up pulled out as stills.
- Item 1 (attack poses on every sheet) is already done by n39 rounds 1-4: King has 3 sheets of blow rows, the
  Krump suit and the general have tells / acts / reels, Servo's rig poses every call (the owner dropped his own
  sheet), Torque has his acts sheet and reel rows, Kronk a trunk per blow family. None is a placeholder now.
- Worst 1, **the brace does not read on any body.** It is up a lot (humanduel: Torque 319 of 1334 ticks, King
  215, Servo 199) and all a player sees is a 20 px ink shield badge over the head; the body's own cover-up pose
  (n39) shows only 14 ticks after a glance and only between blows. During a tell or a recovery the boss looks
  exactly as hittable as when it is down.
- Worst 2, **Kronk's legs only walk.** n38 gave him his own legs, but as a walk cycle only: he plants a slam,
  stomps, reels and lies broken on the same striding legs (the strip's DOWN row is a walk frame). On a 8 m boss
  the legs are a third of the body: the stomp has no raised foot, the broken stance no knee.
- Worst 3 (small): no view poses the CHECKED word (a pulled blow); in humanduel takes it never came up (0 ticks).
- Approaches for the brace: (a) a shader on every body part (an iron rim): five different body structures
  (cards, part rigs, polygon quads, a Sprite2D) and King's parts already carry a print material, so a swap
  would fight his hit flash; (b) the cover pose for the whole brace: it would lie over the tells, which are the
  fight's information; (c) the body view's own `modulate`, which every part under it multiplies: one node per
  boss, works for all five, cannot disturb a pose. Chose (c): dull iron while braced, and every glance rings
  (a short hot-cream flash) so a stream of hits is visibly bouncing off him.
- Kronk's legs: generated pose rows in his walk sheet's own layout (one image per view, four poses each:
  wide, lift, buckle, lunge), fitted to the walk feet's size, picked from the duel's state. 5 images.

## Cycle 1 (00:55-01:33): Kronk's legs pose; the brace on the body

- **Kronk's leg poses** (`KronkLegPose`, `art/kronk_legs_{wide,lift,buckle,lunge}.png`). 5 images
  (`gtai-art/n40-bossart-kronk`, one per view, four poses each, all kept at first try). Cut by `cut.py`: keyed,
  one scale 0.37 (the hazard-stripe foot measure gave 0.30-0.68 across views and was dropped; the lift pose's
  standing leg gave 0.39-0.41 in all five views, the side view's feet 0.33), the pelvis centre on the walk frame's,
  the lowest pixel on the walk sole row, then each cell colour-matched (per channel mean and spread) to its walk
  column: two views came out khaki before that. WIDE once a slam / the pull / the stomp's aim locks and through
  their strike, and when a hit glances off his brace; LIFT through the stomp's tell; BUCKLE with the broken trunk
  (stance broken, reeling, counter-strike); LUNGE on the jab's and the hurl's strike. A planted pose gives way to
  the walk above 0.6 m/s (Kronk's PLANTED ticks move 20 % of the time at about 1 m/s: the n38 half-pace walk).
- Found on film and fixed: the first take showed no legs at all whenever he faced left (a negative-width
  `draw_texture_rect_region` draws nothing: flipped by the uvs now), and the colours were the stale import
  (a png changed under the game needs `--import` before a take).
- Filmed before | after, humanduel seed 1, same ticks (render only: the strip's blow ticks are identical): the
  slam's lock now plants him in a wide crab straddle, the strike stays planted, the broken stance sprawls a knee on
  the street, the stomp raises a striped foot. Before, every one of those was a walk frame.
- **The brace on his body** (`BossBraceSkin`, one hook in `BossView.attach`). First pass 0.62 toward
  (0.52, 0.54, 0.58): on Torque 6565 px of the crop changed but it did not read at game zoom (his own olive is
  dark). Now 0.85 toward (0.5, 0.52, 0.56) and a 2.2x cream ring: in a 48-frame strip of Torque under a stream,
  he is dark iron with a hot flash on every glance; the stream is visibly bouncing off him. On King's car the gold
  goes brass. The ink shield badge (unify's) stays over his head.
- CHECKED: every boss row in `boss_duel.json` owns its check (`"check": "own"`), so the shared CHECK state is
  never entered under the stack: there is no word to pose. Each boss drops a tell its own way. Left alone.
- Gates: `run_unit --changed` 7456 passed, 0 failed, 3 skipped; lint failed gd-size (`KronkTrunk.draw` 41 lines)
  and debt (two files past 200): the posed draw moved into `KronkLegPose.draw`, both files back to 200/192.

## Cycle 2 (01:35-01:48): the brace on the big bodies

- Filmed Krump and Kronk against the pressing bot (`--bot=press`, the brace is up 557 and 951 of 1000-1200
  ticks; humanduel barely raises it on them). Two faults on film: the whole view went iron, so Kronk's scrap on
  the street, his boom, the magnet and the floating halo darkened with him; and the 2.2x ring turned his rust and
  Krump's olive amber-yellow, which reads as fire (amber is fire).
- Fixed: `BossBraceSkin.BODY` names, per boss, the view members that draw the body (Kronk: the view's own
  drawing via `self_modulate`; Krump `_body`; Servo `_rig`; Torque `_cast` and `_rig`; King `_rigs`), so the
  street, the tools and the parry glints keep their colours. The ring is cool now, x(1.5, 1.58, 1.8): rust flashes
  pale salmon-steel, distinct from his own warm hurt flash. Krump's olive still flashes a pale yellow-green: a
  multiply cannot whiten a saturated paint; a shader could, which I ruled out in the design note.
- A first build cast `body.get(member) as CanvasItem` (a Variant cast: a warning, so a parse error: 118 script
  errors in the take, the brace skin gone). Caught by the take's error count, fixed (an `is` check on an Object).
- On film after: Kronk's body alone goes dark iron, the scrap stays rust; Servo's cream racks go gunmetal while
  braced; Krump dark olive. Every take ran on the same ticks as with the flag off (render only).

## Cycle 3 (01:50-02:06): a clinch outline (reverted); Kronk's spent legs

- Worst left in the strips: Torque is Rivet's size and fights in a clinch, so with Rivet a step in front (the
  camera looks down Rivet's back) his tell and his legs are behind Rivet (154 of 761 humanduel ticks had Rivet
  within 2.4 m in front and 1.8 m aside). Built `BossClinchGhost`: Torque's pose card drawn again over Rivet as an
  outline only (a shader: an ink line outside the figure and a cream rim inside, widths in screen px). Two bugs on
  film first: no line at all (a canvas fragment's COLOR arrives multiplied by the texel's alpha, 0 where the
  outer line goes: a `fade` uniform now) and a line under a pixel wide (the card's texels are drawn at a third:
  widths divided by the card's canvas scale). Then on film: a few ink strokes cross Rivet's helmet and back during
  the punch's tell. It does not show the pose; it scribbles on Rivet, the player's own figure. **Reverted**
  (code kept in `gtai-masters/n40/bossart/reverted/`, with a still). The real fix is Rivet's side (thinning him
  while a boss of his size is behind him), which is not this lane's file.
- Kronk's blow pose now stays through his recovery while he stands (the claw out, the magnet in the ground) and
  gives way to the walk once he moves; filmed: the jab's lunge holds through its recovery and through the parry's
  hit, then he walks. The slam's recovery in this take walks at once (no change visible there).

## Cycle 4 (02:08-02:19): Kronk stamps into his stance at the hitch

- Traced on film: the slam's WIDE legs came on as soon as he stopped walking, well before the magnet's hitch,
  because a crane row reads `locked` from its first tick (`KronkPress._begin` sets it; the hunting ring's real
  lock is `press.lock_t`, the tick the magnet hitches up its cable: n38's "move now"). `KronkLegPose` now plants a
  crane row at `KronkPoses.hitch_at` and any other row at `f.locked`.
- `KronkBeats._plant`: the tick the legs go wide for a fixed tell while he stands, both feet stamp: a footfall
  mark under each foot (1.3 m either side), one step cue and the camera's footfall kick at weight 1.5, and the
  trunk drops onto the legs (the existing footfall dip). Once per tell; flag off nothing (the pose is &"").
- Filmed (humanduel seed 1, frames 360-425 every 6): walking legs, then on the hitch the straddle with dust under
  both feet, held through the drop. The hitch now has the body, the feet and the clank on one beat.

## Cycle 5 (02:20-02:34): what Rivet's defence did, on Kronk's legs

- Cycle 1 gave every hurt one buckled knee. Generated a second set the same way (5 images, all kept at first
  try, `legpose2_c*`, cut with `POSESET=2 cut.py`): STUMBLE (stepping back off balance), HEELS (thrown back,
  both feet skidding up on their heels), KNEEL (both knees on the street), CROUCH (squatting behind the thigh
  plates). `KronkLegPose._hurt`: the counter-strike BUCKLE; a perfect parry HEELS for its first 14 ticks (even
  when the shared opening puts him DOWN after it: traced on the duel bot, the perfect parry at frame 127 went
  straight to guard_broken, so the throw never showed until it came first); DOWN KNEEL; a parry's reel STUMBLE; a
  glance off his brace CROUCH (was WIDE).
- Filmed against the perfect duel bot (`--bot=duel`, seed 1): thrown onto his heels, then sprawled on both
  knees under the broken trunk while the riposte lands; the counter at 524 folds one knee. Images 10 of 14.

## Cycle 6 (02:35-02:40): keepers, the brace's onset

- Final keepers filmed and cut (`gtai-masters/n40/bossart/`, `frames.json` best first). The Kronk duel take
  with `--bossart-n40=off` and with it on ran the same 522 probe rows (positions and states): render only.
- The brace now also rings the tick it comes up (`BossDefence.raised`), so the iron arrives with a flash and
  the player sees the moment he armours up, not only a body that has gone dark.

## Cycle 7 (02:42-02:58): the delayed slam had no body

- Item 1's audit, done by name: every attack id of `bosses.json` against the boss's view files. All of King's
  23 are named; Krump's sabre rows, Servo's carpet and scan drop and Torque's kicks are reached through their
  moves' constants. One real hole: Kronk's `magnet_slam_slow` (the delayed slam, added to every phase by
  `kronk.json duel.extra` under the brain) is in neither `KronkTrunk.TELL_POSE` nor `BLOW_POSE`: under the duel
  his delayed slam showed his plain trunk on walking legs for its whole 1.6 s tell.
- Fixed under the flag (`KronkTrunk._row`: the delayed slam poses as the slam it delays; it is a plant row in
  `KronkLegPose`). It never came up in seed 1 takes; seed 2 (`--bot=human`) throws it at frame 805. Filmed off |
  on: before plain trunk and walk legs; after he rears up, stamps wide at the hitch and squats over the drop.
- `run_scenarios --changed=int-n40`: 37 passed, no digest moved.

## Cycle 8 (02:59-03:00): the swings from planted feet

- The sweep and the backhand were the last two blows whose strike stood on walking legs. Their tells keep the
  walk (the sweep's aim is led, he keeps coming), the swing itself and his standing recovery now show WIDE.
  Filmed (humanduel seed 1, frames 117 and 515): the backhand and the sweep are swung from a straddle.

## Cycle 9 (03:02-03:11): Torque's tell over Rivet in a clinch

- Second try at cycle 3's problem, the cheap way: `TorqueTellFront.z` wraps the depth sort, and while he is in a
  tell or a live blow with Rivet 0-1.8 m in front and within 1.2 m aside, his card takes the near-side z
  (`FRONT_Z`), so he is drawn over Rivet; between blows the sort is as before. One hook (the same line) in
  `torque_body_view.gd`, which stays at 200 lines.
- Filmed (humanduel seed 1, the punch at 651-700 every 7 frames, off | on): before, Rivet's back covers the
  wind-up; after, the lunge and the gun arm are on top and read, and Rivet's head is under Torque's arm for
  those frames. It is a depth cheat (his feet show over Rivet's legs), on for 33 of the 230 tell and strike
  ticks of the take. Kept, and put to the owner as a call.
- Close gates run early (02:55-03:05): `run_unit --changed=int-n40` 325 passed, 0 failed, 0 skipped; full
  lint all 23 checks pass.

## Cycle 10 (03:12-03:15): the general's clinch (reverted, nothing to fix)

- Tried the same tell-over rule on Krump's general (Rivet's size once out of the suit; `_body.z_index` in
  `krump_body_view.gd`). Filmed phase 3 off | on (humanduel seed 1, the sabre cut and back at 560-622, the 28
  ticks where Rivet stood in front of a tell): the frames are the same apart from the brace's iron; the general
  already draws over Rivet there. A change no one can see: reverted, no commit of code.

## Cycle 11 (03:16-03:22): King's throne car did not go iron

- Filmed King on the throne braced (humanduel seed 1, frames 357-501) after the cycle-2 targeting: only the gang
  riders and part of the bust darkened; the car (most of his outline on the throne) and the cape are drawn by
  the view itself, not under `_rigs`, so they kept their gold and vermilion. `BossBraceSkin.BODY` for King is now
  the view's own drawing (`self_modulate`) and `_rigs`: on film the car, the cape and the riders go dull brass
  together. Tried the whole view's `modulate` too: the same on the bust, and it would tint the parry glints;
  not kept. The bust card in some frames stays bright: when the brace's ring is half way out its tint passes
  through white (the ring eases from x1.5 back to the iron), which is right.

## Cycle 12 (03:24-03:27): Krump's yellow ring (reverted)

- Tried a bluer ring for Krump only, x(1.3, 1.25, 2.0), against his olive going yellow-green under the shared
  ring. Filmed against the pressing bot at the same ticks (frames 849-852): his grey stone parts and hands turned
  lavender, which reads as the police's blue. Worse than the yellow-green. Reverted; a multiply has no answer
  for a saturated olive and a grey on one body.

## Cycle 13 (03:28-03:34): measured; a grid for the morning page

- n39's outline meter on Kronk (`tools/bossart/poses.mjs --boss=kronk -- --boss-poses=on --bossart-n40=off|on`,
  8 facings, the body alone): by each pair's best wind-up tick, pairs mean 0.550 -> 0.571, the floor (least pair)
  0.369 -> 0.455 (magnet_pull / scrap_hurl: the pull now plants); closest facing at tick 9 0.214 -> 0.310;
  strike vs wind-up for the pull 0.492 -> 0.413 (its tell and strike are both planted now: a cost the trunk's
  own poses still carry). No pair under 0.25 before or after; `floors.json` (Kronk 0.33) holds.
- `final_brace_on_all_five_flag_off_LEFT_on_RIGHT.png` (masters): the five bodies at a braced tick, off | on.

## Cycle 14 (03:35-03:39): the lurch gathers and lands on his own legs

- The bound used the walk's widest frame for the air but nothing for the gather or the landing. With the poses
  already made, no image: `KronkLegPose._bound` shows CROUCH while `KronkStride.lurch` is CROUCH and WIDE while it
  is LAND. Filmed against the kite bot (seed 1, the bound at 325-370 every 5 frames, off | on): before he gathers
  on walking legs; after he squats low on bent knees for the crouch, then bounds; the landing reads as a spread
  stance on the frames after touchdown.

## Cycle 15 (03:50-03:53): an explicit --n39=off wins

- `BossPoseFlag`: the n40 flag turned the n39 boss poses on even beside an explicit `--n39=off` (the umbrella
  rule says an explicit off wins). Now `--boss-poses=off` or `--n39=off` keeps them off under `--bossart-n40`.
  Re-filmed the Kronk duel under `--n40=on`: thrown on his heels, then both knees, as before.

## Cycle 16 (03:58-04:12): the King's opening stutter (the director's ask)

- The tooling lane's play-pass: King's fight opens with frames of 50-90 ms in `king_body_view.gd`, night off too.
  Reproduced with `--spans` (dev arena, King, humanduel's boss bot, `--n39=on --n40=off`, 900 frames): his view's
  `_process` max 66.4 ms, spikes at frames 0 (66.4), 31 (52.4), 34 (55.5), 145 (51.6); mean 2.16, p99 5.5 ms.
- Timed inside (temporary `Time.get_ticks_usec` lines, removed): frame 0 is building the five cutout rigs (King
  15 ms, the riders 13 ms); frames 31-34 and 145 are `load()` calls of his textures on the frame a pose first asks
  for them: `footing.drive` 42 ms on the first blow, the big bust sheets (1800 x 3780, imported Lossless) take
  50-70 ms each to decode.
- Built `KingWarm`: from his view's first frame every png of his art at the view's pitch is requested on the
  loader's threads (the bust sheets first), and held once loaded. Tried one synchronous load per frame instead:
  worse (68 and 51 ms frames: each big sheet's decode on one frame); back to threads. The decode still bit at the
  first blow, so the four big sheets now import as VRAM Uncompressed: the same pixels, raw RGBA, no decode.
- After (same run, 900 frames): with the import alone (flag off) max 77.8 at frame 0, 31.9 at 31, 14.9 at 34,
  mean 1.81, p99 5.26; with the import and `--bossart-n40` max 30.7 (frame 31), frame 0 8.3, frame 34 2.1,
  frame 145 gone; mean 1.70, p99 3.7. What is left at frame 31 (about 30 ms) is the rigs' first full pose and the
  car's first blow (the gang's rigs and the King's cutout parts being built and dressed), shared rig code.
