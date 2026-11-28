# n33 foes b10c: dodge pilot and the sidestep takes (64 px/m)

Pilot: `project/dev/foes_n33/dodge_pilot.gd` (`--dodge`, wired in `play_take.gd`, `take_args.gd`, `play_takes.mjs`; 3 GUT tests in
`project/tests/unit/test_dodge_pilot.gd`, passing). Tell field read: `Fighter.swing_left` > 0 (`dodge_pilot.gd` `plan`, fed by `feed` from the followed fighter;
the same field `project/dev/foes_n33/kind_class.gd:47` uses for the shield/riot case and the fallback of `tells`). The riot cop is a `mind.shield`
kind, `tells` reads `h.swing_left` for it too. Aim comes from `mind.agent.aim`. Commit: see git log "b10c".

## What was filmed

- thug: `C:/Users/kazda/kiro/gtai-masters/n33/foes/sidestep_thug64_{left,right,side}.mp4`, seed 3 wave 7, 20 s, 1920x1080 60 fps 1200 frames
  (ffprobe on all three), followed thug id 79 stayed 1.3 to 2.2 m from Rivet for 17 of 20 s. Left and right are both HEAD
  (the `rev:e4927ff3c` side lacks `--dodge`, and its play_take.gd differs; I did not patch the rev tree), so the two sides are an
  identical-run check, not a before/after. Frame 0, 10 s and 19.9 s show Rivet (brown suit, orange collar) and the followed thug.
  Still: `sidestep_thug64_still.png` (t = 8.75 s, claw out left of Rivet).
- riot cop: NOT delivered. Seed 3 wave 5 had no riot cop (followed id -1 all 20 s), so the take is void and its files and frames.json row are removed.
  No second try fits the clock (one take is about 12 min).
- seed 8 wave 6 (the claw_tell64 seed) does not reach wave 6 at HEAD under this pilot path (scout ended at wave 5), so seed 3 wave 7 was used.

## Per swing (thug)

I could not build an honest per-swing table. The take summary logs shots per second, not Rivet hp per swing, and in wave 7 there are 11
foes alive with 3.9 firing per second, so the health bar (`takes_thug_hp.png`: 111 at 1 s, 78 at 5.5 s, 41 at 11.5 s, 4 at 15.5 s, dead by 17 s) cannot be
attributed to the followed thug. Contact sheets at 8 fps show the followed thug's claw coming out (tell) and Rivet walking out sideways in the
frames that follow (about 8.5 to 10 s), but rifle fire and a second thug were still landing in the same seconds.
Counts: swings checked 1 (8.5 s), tell visible y, Rivet moved out before strike y, hit by that claw not separable. Not a 3-of-3 proof.

## What a player sees

- thug: Rivet stands next to a thug in a crowded wave; when the claw goes out he steps away sideways, but the other foes keep hitting him, so the clip shows the step, not a safe fight; Rivet dies at about 17 s.
- riot: nothing filmed.

## Could not do

The riot take; a single-swing table; a left side from `rev:e4927ff3c`; an isolated 1-thug scene that would show hit yes/no per swing (a dev
run logging dodge tick, strike tick, hit would do it: the pilot already has `dodges`, only the logging is missing).
Also: one `taskkill` by image name on a Godot at about 21:53 may have killed another lane's Godot process; none was running afterwards.

## b10d dodge table

With all five gauntlet signatures enabled, the thug hit on **0/11** dodged swings. The riot cop hit on **3/28 (10.71%)**, just above the 10% limit. All three baton hits came from foe 56 on seed 11. The plain bot took 3/12 claws and 4/6 batons. Combining both kinds gives 3/39 (7.69%) after a dodge.

| Followed kind | Seed | Wave | Foes in base wave | Dodge hits / swings | Plain hits / swings |
|---|---:|---:|---:|---:|---:|
| Robot thug | 5 | 6 | 11 | 0/2 | 1/5 |
| Robot thug | 11 | 6 | 12 | 0/6 | 2/4 |
| Robot thug | 18 | 6 | 11 | 0/3 | 0/3 |
| Riot cop | 5 | 10 | 8 | 0/4 | 0/0 |
| Riot cop | 11 | 5 | 4 | 3/7 | 1/2 |
| Riot cop | 18 | 3 | 11 | 0/17 | 3/4 |

For each seed and kind the wave came from the lowest total enemy count containing that kind in the item 1 base result, taking the earlier wave on a tie. Both arms played average, greedy, wheel from tick zero. Observation and dodge steering began at wave entry and stopped on death, wave change or the 120-second cap. The plain arm kept the standard bot's movement, attacks and guard. Seed 5's plain bot reached wave 11 without a completed swing from its followed riot cop.

All 57 completed swings resolved on the tick the followed fighter's `swing_left` reached zero. The claw and baton both use `FoeAttacks.swing`. The contact observer reads the melee attacker ID at the guard check and measures Rivet's HP loss before the next damage call or tick end. At tick 7769 on seed 11 the plain bot took a hit from riot cop 56 at 1.17 m. The dodge bot stepped on tick 7746 and the same attacker missed at 2.25 m. Every swing in the dodge arm had a recorded sidestep.

The per-swing file records the observed fighter, wind-up start, first dodge input, zero tick, release, end-of-tick centre distance in metres, hit, damaging attacker and number of other living foes within 8 m of the followed fighter at release. A value of `-1` means no dodge or no damaging attacker. [Per-swing CSV](b10d_swings.csv)
