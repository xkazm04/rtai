# n37 TORQUE: report (branch `n37-torque`, base `int-n37` = df26dcc87)

Session 1 ran 22:00-02:30 and died on a rate limit with the sheet wiring uncommitted; session 2 (Opus 5.5)
ran 06:30-08:15. All duel numbers are bots only, with `--boss-brain=on --duel-kit=on --stance=on`, hp 380 and a
160 s cap. The director saved this report from the builder's final message (the harness blocks sub-agent report
writes).

## How the fight plays now, against 22:00

**At 22:00** Torque was the thug's charcoal card at 0.8 size, a small blob that vanished behind Rivet. He fought
like a machine:
- jab, spin, jab, punch with 1-tick gaps, 47 picks a minute, 78 % of calm stretches under 0.5 s;
- his dash drew a walk cycle at 20 m/s;
- a hugger beat him for free (3/3), while the human bot died 2.7 times a fight.

**Now** he is a lean brass riveter with reverse-knee legs, two rivet guns and an olive pack, about Rivet's height.
- The fight opens on a beat: he rears up, the pack blows a ring of steam, then he comes.
- He fights in phrases of two or three blows, then breathes, circling at arm's length.
- A phrase you parry leaves him rebuffed (guard down, stars around his head), and that opening is yours.
- He reads your habit (parry, block or roll) and opens the next phrase on its answer. From phase 2 he sometimes
  holds a beat before a blow, and he can hop to your flank.
- Parries heat him into the overheat, and his vent takes 1.5x damage.
- Beaten, he topples in his own body and his pack blows out.

1. **Grounding.** He bounds, hops, darts, leaps and lunges with lift, lean, landing squash and dust, instead of
   sliding a walk pose. Circling, he shuffles in his guard; running, he runs in low bounds. Since R4 a hit pushes
   him only for as long as Rivet's knockback lasts.
   - *Still weak:* his rare plain walk is unproven. The sole-slide number reads about 1 either way over about 2 m
     a fight.
   - His sheets are drawn at 70 degrees but shown under the 55-degree boss camera.
2. **Agility.** Step-ins, the zigzag dash, the slip hop, the wall-kick leap and the lunge that leads a runner all
   show on his body. Against a kiter he still loops lunge, spin, dash, lunge: readable, not clever.
3. **Intelligence.** He has phrases, the read, the held beat and the delayed hook. Since R5 a sword fighter at
   arm's length no longer gets the anti-hug spin every 3 s.
   - *Honest:* the hook lands 0-2 times in 6 human fights.
   - The fade of rows you keep beating (`read.fade`) did nothing until R5's reaction fix.
4. **Interactivity.** Parry rebuffs him, the overheat is yours to cause and cash in, his ward turns rounds fired at
   his front, hits flinch and shove him, phase changes rear him up.
   - *Missing:* clashes (blow against blow) and a body part the player can work on.
5. **Visual design.** His own generated sheets, a warm fever tint, FX for every blow, a charge glow on heavy
   tells, and he dies in his own body.
   - *Still weak:* the 70/55-degree mismatch and a little colour drift between facings.
   - His fallen shadow stays a dot at his feet (two tries reverted).
   - The shared hit flash under a human string turns him cream-white about 40 % of the time.

**Is it still mediocre?** The duel now has a shape (pressure, breath, opening) and a body that reads. The human
bot wins 6/6 in 62-89 s with about 1 death a fight. Three things are still thin:
- The middle of the fight is long chip: Rivet's blade does 1-3 hp a hit against 380 hp.
- The spin and the cross still carry most phrases.
- Against guns he is a wall: the bots never win in 160 s. The bots read every tell at a fixed delay, so whether
  the hold and the hook feel good needs a person.

## Table: baseline (22:00, n37-base) -> final (n37-r5c, build c7371e6b9 and later)

Dead time counts calm stretches: <0.5 s / 0.5-1 s / 1-2 s / >=2 s. Baseline uses seeds 1-3. Final uses seeds 1-3,
except humanduel, which uses 1-6; humanduel on seeds 1-3 alone is 3/3, 81.1 s, 213 taken, 5 deaths.

| bot | downed | ttk s | taken | deaths | picks/min | entropy | dead time |
|---|---|---|---|---|---|---|---|
| humanduel | 3/3 -> 6/6 | 104.5 -> 79.8 | 288 -> 177 | 2.7 -> 1.2 a fight | 47.1 -> 37.4 | 2.08 -> 2.37 | 193/19/33/1 -> 174/62/73/15 |
| duel | 3/3 -> 3/3 | 77.2 -> 61.6 | 57 -> 27 | 0 -> 0 | 48.5 -> 34.7 | 2.02 -> 2.26 | 163/19/16/1 -> 67/28/27/8 |
| orbit | 0/3 (82 % dealt) -> 0/3 (85 %) | - | 105 -> 75 | 2 -> 0 | 36.9 -> 37.9 | 2.30 -> 2.60 | 224/72/22/16 -> 210/86/31/8 |
| hug | 3/3 -> 0/3 (90 % dealt) | 154.8 -> - | 50 -> 23 | 0 -> 0 | 38.0 -> 34.5 | 1.98 -> 2.34 | 247/28/31/2 -> 219/44/50/13 |
| kite | 0/3 -> 0/3 (77 %) | - | 121 -> 67 | 1 -> 1 | 38.7 -> 34.8 | 2.41 -> 2.65 | 227/79/25/7 -> 166/88/44/10 |

**Grounding numbers**
- Moving ticks with no stepping pose of his own: 89-90 % -> 0.5 %. This is close to a tautology; the eye test is
  the c1 strips.
- The dash: 2.8-2.95 m per walk cycle (drawn stride about 1.1 m) -> low bounds of 2.4 m.
- His own feet drawn as a skidding flinch: 6.4 % -> 0 % of moving ticks.

**Other checks**
- Human-read shooters (session 1): hug 66 % dealt, kite 50 % dealt, several deaths a fight.
- Gauntlet boss wave, 6 seeds: 1/6 down him on 2026-12-09 -> 2/6 at 00cae7a0b -> 2/6 on the final build (30 s,
  43 s). Evidence: `evidence/bosses/n37-gauntlet-final-torque.json`.

## What landed, per commit

**Session 1**
- a6b1c6d3d: he bounds, hops and lands instead of sliding a walk pose.
- ef87874e7: phrases and breaths; a parried phrase leaves him rebuffed.
- 40ac5364a: the read of Rivet's habit, the forearm ward against guns, the card at full size.
- 881effe08: parries heat him, the vent cash-in, the boxer's shuffle, a breath ends after two hits.
- 974cc9ad5: strike FX for every blow, and the run.
- 960d329fc: heavy tells charge on his body, an idle breath, correct draw order with Rivet.
- 00cae7a0b: pick weights for variety, and the held beat.
- 688244c00: the slip hop, and the rebuffed state shows.
- 4b15a63cc: the kill blows out his pack.
- 89885b678: one colour between walk and attack sheets.
- 71bf4fb9b: the night's numbers in his doc; the take tool films any view.
- d06c0ede7: the wardrobe hook for sheets of his own.
- a55f29252: the opening beat.
- da97eb35b: the phase glow.
- Art sub-agent (one Opus agent): 10 images, 9 shipped, 1 rejected, 2 left in the cap.

**Session 2**
- 96ef7c13d (R1): **his own body.** Sheets wired in, 10 provenance lines added (none existed), filmed before |
  after at the same seed.
- 1319127b9 (R2): **he dies in his own body.** He used to turn back into the thug at the kill; now he topples, and
  the plume leaves from his pack.
- 2ad5b9bf0 (R3): **the fever keeps his drawing.** The thug's tint burnt him flat orange.
- 8ac18fe9c (R4): a hit shoves him only for Rivet's 8-tick knockback. The number moved; by eye it is barely visible.
- c7371e6b9 (R5): **the sword duellist no longer draws the hugger's spin.** Hug reaction range 4 -> 1.3 m, plus
  `read.fade`.
- f20d477c9, 1b5dba2f6, 9539021c7: final measurements and the close, in the journal.

**Tried and reverted**
- Session 1: c2a, c2b, c2c, c2e, c4a, c4b, c8b (details in the journal).
- R5, first form: `read.fade` alone moved nothing (spin 77 -> 70 -> 75). The spins came from the instant hug
  reaction, which skips the picker.
- R6: a close-range `shoot` answer for the hugger gave identical numbers to the digit. No reaction ever fires on
  the hug bot.
- R7: a stretched fallen shadow drew a dark band beside him, not under him.
- R9: a shadow on the drawn body was correct but barely visible, and pushed a function past 40 lines.

## Shared edits

- `boss_moves.gd`: `holds_pick` (default false) and `pick_k` (default 1.0).
- `brain/boss_brain.gd`: 1 line.
- `brain/boss_picker.gd`: `_roll` multiplies each row by `pick_k`, 3 lines; brain-only, exactly 1.0 for every
  other boss.
- `tests/unit/test_boss_reactions.gd`: the hug test reads at 1.2 m instead of 2.0 m, inside Torque's new range;
  its intent is unchanged.
- `bosses.json`: Torque's row only.
- `tools/bosses/{take,ground}.mjs` plus a test: new tools.
- `tools/debt/accepted.jsonl`: 2 lines for the dev folder.
- `steam/ai-provenance/2026-12.jsonl`: 10 lines.

## Flags, digests, status at the close

- No new launch flag. Sim changes are all under `--boss-brain`.
- Lint (full): 22/22 pass.
- Unit (full suite): 6264 passed, 3 failed, 2 skipped. The 3 failures are `test_city_cop_fire` and
  `test_city_police_run` x2, the same as at 01:24. They come from the slot's older native DLLs; this lane never
  touched city or police code.
- Scenarios (full): 71 passed, no digest moved.

## Takes in `C:\Users\kazda\kiro\gtai-masters\n37\torque\`, best first

1. `r5_full_fight_humanduel_s6_48ppm.mp4`: the final build, a full human-bot fight to the kill.
2. `r1_own_sheet_before_after_48ppm.png` (and its `.mp4`): his own body against the thug blob, same seed and frames.
3. `r2_kill_before_after_64ppm.png` / `.mp4`: the kill in the thug's fall body, then toppling in his own.
4. `r3_fever_tint_before_after_48ppm.png`: overheated, flat orange, then a warm cast.
5. `c1_grounding_before_after_64ppm.mp4`: the 22:00 slide against bounds, lean and dust.
6. `c13_...`, `c9_...`, `c6_...` stills: the opening beat, the wall-kick, every blow's FX (these show the earlier
   thug body).

The art director's sheets, previews and alignment log are in `art/`.

## Calls for the owner

1. **The hug bot pays less since R5:** 23 hp taken a fight, was 35-49. It still never wins (90 % dealt). Distance
   alone cannot tell a hugger from a duellist at 1.6 m. *Recommendation:* keep it; if the gun-hugger should pay
   more, give the ward a point-blank shove rather than more spin.
2. **Is a gun meant to be this weak on Torque?** *Recommendation:* fine for "the pure duellist", but say so in his
   intro.
3. **The middle of the fight is long chip** (1-3 hp a blade hit on 380 hp). *Recommendation:* try hp 300 with no
   other change, and play it before deciding.
4. **A 55-degree sheet set.** It reads fine to me at 32-64 px/m. *Recommendation:* spend about 6 images on it only
   if the pitch jars in play.

## What I would do next

- A clash: his quick blow meeting Rivet's swing in the same ticks throws both back with sparks, and nobody is hurt.
- A fall sheet and fallen shadow of his own (2 images remain in the cap).
- A point-blank answer that fires while he is busy, to win back R5's cost against the hugger.
- A person playing him for 10 minutes, to judge the hold, the hook and the rebuffed opening; the bots cannot be
  fooled by a delayed beat.
