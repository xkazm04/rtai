# n45 arms-live: report

## How it is now against before
- **Before**, a normal start had none of the three. Kronk's magnet went down before the sweep, Torque had a fist up between blows, the patrol cop aimed all the time.
- **Now** a normal start has all three: `--kronk-sweep-n45`, `--torque-walk-n45` and `--cop-low-n45` are arms, on by default.
- They stand alone. I found no fault that would keep one of them off, and I changed no drawing code.

## Expected, and did it hold
- *That one of them leans on kronk-seen, cult-walk or another n45 switch:* **no.** Lean, lit magnet, dark magnet and cocked claw all show without them.
- *That nothing in the sim moves:* **held** (below).

## Earlier work used
mends-live (`bafb060f0`: how a row goes on, and that a named older night must turn it off), the reports of the three lanes, `tools/bosses/bar.mjs`, `flat_census`.

## Landed
- Three rows of `launch_flags.json` (kind `arm`, default `on`, retire line and decision as for the six mends), three names in `SHIPPED_N45`, one line in `docs/decisions.md`.
- Off stays reachable: `--<id>-n45=off`, `--n45=off`, a named older night, the comparison profile. The unit test checks each.
- kronk-seen, cult-walk and gunner-tell keep their default, off. Taken back: nothing.

## See it
`node tools/dev/run.mjs arena --windowed --boss=kronk --seed=1 --rigs --bot=boss --boss-brain=on --duel-kit=on --stance=on`
(`--boss=torque` for Torque; `node tools/dev/run.mjs gauntlet --windowed --seed=1 --bot=average` for the cops)

## What I looked at
Film pairs, seed 1, same tick and camera, 720p, in `C:/Users/kazda/kiro/gtai-masters/n45/arms-live/`: Kronk (12 s, and 4 s of the back claw), Torque (12 s),
cops on the gauntlet street (14 s), cops in the city chase (14 s). I read them as sheets: every 20th to 24th frame of a whole film, every 3rd to 8th in
the close strips, and cut-outs of the places where on and off differ. **That is not every single frame:** a fault of one or two frames could have escaped me.
The cut-outs I looked at show only the body the switch is about.

| | seen |
|---|---|
| Kronk | sweep: lean, lit magnet out, swing, dark at his feet. Claw: elbow out, claw up, blow. The arm stays joined to him in every picture |
| Torque | guns low while walking and spent; arm back before a blow; guns barred when he blocks |
| Cop, street and chase | gun at his leg, up with the red dot, up through the volley, down again; no floating gun, no missing arm |
| The other pitch (bosses at 70 degrees, cops at 55) | overview sheets only, at a third of full size; nothing wrong seen. The cops are very small there, so that check is weak |

## Measured
- **State hash, once a second for 60 s, normal start against the one switch off, seed 1:** Kronk 61 of 61 equal, Torque 61 of 61 equal.
- **Shots out of a gun that was not up for three ticks** (gauntlet, normal start, seeds 1 to 5, 1500 ticks each): 0 of 261.
  This applies the switch's own rule, headless, so it says when the gun is up, not how it looks.
- No digest, golden or tape moved; nothing was blessed.

## State of the checks (at `7b99e9192`; only this report came after)
- **Unit**, full suite in three parts: 2948, 3138 and 2964 passed, 0 failed, 3 skipped.
- **Scenarios**, all 73: 0 failed. The first half ran into my own time limit after 30 of 37; the missing 7 were run by themselves and passed; the second half 36 of 36.
- **Lint:** 22 of 23 checks pass in the one full run. The 23rd, the tool tests, was red: I had cut that run short after 280 s, and `night_rehearse.test.mjs` was reported failed without a failing test in it. By itself that file passes (8 of 8), and the fast tier passes. The slow tier of the tool tests, started again by itself, had not finished when the hour was up. This change touches no tool. **So I have no full lint that is green from end to end.**
- `int-n45` has moved on (small-faults is in). I did not merge it or test against it.

## Written outside my own folders
`project/data/tables/launch_flags.json`, `project/tests/unit/test_night_umbrella_n45.gd`, `docs/decisions.md`. Images used: 0.

## Still wrong in the picture, not mended
- **Kronk's back claw** (`kronk_wind.gd`, `CLAW_DROP_K`): while the claw is up the magnet hangs low between his legs. When Rivet stands close in front of
  him the two overlap and Rivet is hard to pick out (claw film, frames 41 to 56). Another builder's file.
- **Kronk near the top of the picture:** in the claw film the raised claw comes right up to the health bar. kronk-sweep reported the same of the magnet; `--bar-clear-n45` is about that and is off.
- **Torque's closed guard** still looks like a coil, as torque-walk said.
- **A cop seen from behind:** raised and lowered gun look nearly alike, as cop-low said.

## For the owner
Nothing new to decide for these three. kronk-seen, cult-walk and gunner-tell still wait for their yes.

## Still weak
- One seed for the films and hashes. Kronk's and Torque's later phases were not looked at: both fights stayed in phase 1 for the whole 60 s.
- No scenario and no unit test looks at the drawings as a normal start shows them; the unit suite plays the comparison profile, where the three are off unless a test names them.
