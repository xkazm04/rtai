# n38 lane SERVO: journal

## Design note

**The problem as I see it (code first, then the base runs).** Servo's close blows are almost all "led" rows
(`lead_s` > 0: swipe, backhand, thrust, slam, vault, break-off, led dash, hop). `BossBrain.idle` locks a led row on
the tell's FIRST tick (`f.locked = a.lead > 0`), so from the moment a wind-up starts his aim, his body facing and the
blow's zone are frozen on where Rivet was. Through the whole tell (0.45-0.95 s) he neither turns after Rivet nor
moves, then he swings at that spot. That is the owner's gap 2 seen in one line of code: he does not answer Rivet
inside his own wind-ups, and the zones (now hidden) were the only thing that made it fair. Between blows he steps
(n37 footwork) but turns at 130 deg/s, so a Rivet who rolls past his flank stays outside the 45 deg cone a blow can
start from until the "behind" habit builds up: he looks slow-witted there. With the zones off, the pose is the only
read; his tell poses are pad moves of 0.7-1.3 m (22-40 px at 32 px/m).

**Candidates.**
1. *Track until the lock, per row* (Servo's own `duel.track`): the led close rows unlock on the first tick so the
   engine's own tracking (`BossTurn.track`) turns his aim and body after Rivet until `aim_lock_s`; a lunging row walks
   him in during that part; a Rivet who leaves the row's band before the lock makes him drop the blow and go after
   him. Heavy rows whose area is big get a longer `aim_lock_s` so the lock still leaves time to answer (d8).
2. *A burst pivot* between blows: once Rivet is far off his facing, the outer pad fires and he whips round
   (720 deg/s for 0.25 s) and hops to his standoff, then a cooldown: he out-turns Rivet once, then commits.
3. *Faster standing turn / snap more rows*: rejected. A boss that always faces you has no flank to take; the
   pivot keeps "getting round him" a skill that works once per cooldown, and it is visible (a pad fires).
4. *Make him move in the punish windows*: rejected for now. The recovery is the opening gap 4 wants to pay; a body
   that drifts away in it steals the reward. Stillness in recovery is reported separately from the tell.

**Chosen:** 1 first (it is the root of "he stands through the tell" and costs one data block plus one small file),
then 2, then gap 1 (his own floor drawings ask `BossTellView.zones_shown()`, body tells for what the zones said),
then gap 4 (the choke and the breath as openings that pay). The approved strings 3/3/4 go in when the human bot
still wins 3 of 3. Measured by a new telemetry meter `ServoStill` (close-in ticks he stands still, by stage) next to
the feel gauge, and by films with the zones off.

Brief: `C:\Users\kazda\kiro\gtai-n38\briefs\common.md` + `servo.md`. Slot `gtai-wt/n38-servo`, branch `n38-servo`,
base `4b54d4c75` (zones hidden under `--boss-brain=on`). Run ends 10:00 on 2026-12-12; from 09:15 nothing new.
Takes: `C:\Users\kazda\kiro\gtai-masters\n38\servo\`.

## How I work (for a resumed session)

- Env (Bash): `export GODOT_BIN="C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe"; source C:/Users/kazda/kiro/gtai-cap/gov/env.sh`.
- Numbers: `node tools/bosses/numbers.mjs --boss=servo --bots=duel,humanduel --seeds=1-3 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n38-<label>-servo.json --label=n38-<label> --out=build/bosses/n38-<label>`
  (the machine is loaded: about 15-20 min for 6 runs). No `.gd` edits while a batch runs (n37 lesson).
- Zones are OFF in every run and film (the default under `--boss-brain=on`).

