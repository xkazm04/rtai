# n40 foes: REPORT

Lane flag `--foes-n40` (experiment, off by default, `sim: true` in the registry but nothing it
changes is hashed; on under `--n40=on`; an explicit `--foes-n40=off` wins). The four n39 street
kinds (pouncer, winch, lobber, snapper) now answer the stance book, a hit and a death with their
own bodies. Nobody has played it by hand: everything below is from labs, bot runs and frames I
looked at.

## Design note (three lines) and how it plays now

1. On main under `--n40=on` the book already worked on all four (parried, broken and finished
   every time in the lab), but a broken kind froze in whatever drawing its brain held and leaned
   on the shared slump, and a finisher cut its card into flying pieces: nothing said "pouncer".
2. Chosen: four generated DOWN cards (two broken sways, dying, wreck, five facings) packed like
   the n39 cards, plus code-drawn parts and sounds for the part each kind's question is built on.
   Render only: the same seed gives the same kills with the flag on or off.
3. Now: a parried or clubbed kind slumps in its own drawing (pouncer on its haunches, winch on one
   knee with the hook arm hanging, lobber over its fallen sling arm, snapper with its jaw on the
   street), gets up through its recoil drawing; a hit jolts it along the blow; a finisher throws
   it clear and lays its wreck with its springs, cable, canisters or tongs; a gunned one goes over
   into the same wreck instead of standing riddled or lying as a tipped card; an electric kill no
   longer leaves it standing dead; a stunned one no longer freezes its wind-up and lock glint.

## What landed

| commit | what the player gets |
|---|---|
| `6c2adfa39` | a broken kind slumps in its own generated drawing (two sways), with no lock glint, tremble or leap frozen on it; the winch's cable and the snapper's tongs drop slack; every hit jolts the card along the blow (the n39 cards only flashed); a finisher throws the kind in its dying drawing and lays its wreck, with code-drawn springs, cable, canisters or tongs; the lab's `--answer=parry-late` and per-kind stance counts |
| `215b51812` | a gunned, clubbed or burnt kind goes over (rounds, dent or flames as before) into its drawn wreck instead of a tipped card; the finisher's throw is 1.5 m so the wreck lands clear of Rivet |
| `7710726c3` | a broken snapper's tongs leave from its jaw on the street |
| `e403a6b51` | test: the jolt only with the flag; journal: the wave at play zoom |
| `abdcfbf20` | each kind's own break sound and finisher-part sound over the book's crack and slam; the lab's cue tally names culled cues |
| `3773d0b69` | a broken kind gets up through its recoil drawing |
| `1c6124fa9` | the pouncer's flying springs drawn half again larger |
| `233ad5da7` | **an electric kill no longer leaves the kind standing dead** (found while looking for the next worst thing; true on main under `--n39=on`): it seizes, greys with sparks and goes over into its wreck |
| `296026c0b` | a stunned kind (tazer, electro, a plain parry's hold) shows its recoil instead of freezing its wind-up, tremble and lock glint |
| `0ef539aae` | a held lobber's arrived canister lies on the street instead of hanging 0.6 m in the air |
| `a5656f81b` | a stunned winch or snapper drops its cable or tongs slack, as a broken one does |
| `ec408e431` | a slumped kind's hp bar and the book's sparks sit over its body, not a metre above |
| (closing) | report |

**Tried and changed:** the finisher's first throw (0.7 m) left the wreck under Rivet's feet;
1.5 m lands it clear. The finisher part cue first never played (`foe_pounce_finish:cap`: the
finisher frame already starts four sounds); a deferred call was still culled (the death's frame
is full too); a 0.09 s render timer plays all four.

**Not built, on purpose: item 3 (a new attack per kind).** Each kind already asks a movement
question told by its body. A second question needs a new tell sheet per kind and adds more to
learn on kinds you have not played once (your n39 call: keep all four through your play, then
cut one). Recorded in `docs/decisions.md`.

## Flag and one command

`--foes-n40` (row `foes_n40` in `launch_flags.json`, lane `n40-foes`, default off, on under
`--n40=on`, `--foes-n40=off` wins).

- Play: the gauntlet with `--n40=on` (the stance book is on under it). Parry a pouncer (wave 2)
  or club a winch (wave 3) and watch it slump; finish it with a melee swing.
- One kind against a scripted Rivet who parries and finishes, filmed:
  `node tools/film/foe_lab_take.mjs --out=<abs dir> --name=pouncer --seconds=12 -- --lab=pouncer --answer=parry --seed=3 --n40=on`
  (add `--fire=never` to watch the whole break; `--foes-n40=off` for the before; `--audio` for sound).
- Headless, with the per-kind stance block in the tally line:
  `node tools/dev/run.mjs foe_lab --lab=winch --answer=parry-late --seed=3 --n40=on`

## Shared edits

| file | lines | why |
|---|---|---|
| `project/features/combat/kills/robot_deaths.gd` | 4 | `play` asks `NewFoeFinishFx.death_for` (a finisher kill of an n39 kind, or an electric power-down made a shutdown) and `NewFoeFinishFx.own` for the kind's own death fx before `make` (null = the machines' own); 199 lines |
| `project/features/hud/figure_top.gd` | 1 | `figure_top` scales the top by `NewFoeCard.top_k(card)`: the hp bar and the book's sparks sit over a slumped kind (1.0 for every other card, and with the flag off) |
| `project/features/audio/stage_audio.gd` | 1 | `NewFoeBreakSound.attach` beside `StanceSound.attach` |
| `project/data/tables/launch_flags.json` | 1 row | `foes_n40` |
| `project/data/tables/audio_cues.json` | 8 rows | `foe_*_break`, `foe_*_finish` |
| `tools/debt/accepted.jsonl` | 5 lines | foe_lab.gd 200 -> 206 (parry-late, stance block), dev/n39_foes 885 -> 904, the new dev/n40_foes |
| `docs/decisions.md`, `steam/ai-provenance/2026-12.jsonl` | lines | decisions; 4 provenance lines |

The lane's own files: `features/combat/foes/` (new: `new_foes_n40.gd`, `new_foe_down.gd`,
`new_foe_finish_fx.gd`, `new_foe_finish_parts.gd`, `new_foe_fall_fx.gd`, `new_foe_break_sound.gd`,
`art/<kind>_down.png` x4; changed: `new_foe_card.gd`, `new_foe_marks.gd`, `snapper_neck.gd`),
`dev/n39_foes/` (lab answer, tally), `dev/n40_foes/foe_stance_watch.gd`,
`tools/art/new_foe_down_pack.py`, `tests/unit/test_new_foe_down.gd`, `test_new_foe_held.gd`,
`test_new_foe_break_sound.gd`.

## Numbers

- **The book on the four kinds** (foe lab, seed 3, 40 s, scripted Rivet who parries perfectly
  and claws): parried / broke / finished = pouncer 5/5/5, winch 5/5/5, lobber 5/5/5, snapper
  4/4/4; with the late (plain) parry the same. Unchanged by the lane (render only), which is the
  point: the mechanics already answered; the bodies did not.
- **What a broken kind showed** (dev counter `FoeStanceWatch`): before, its brain's last drawing,
  i.e. the hit drawing after a parry (pouncer 41 ticks, winch 107, lobber 36, snapper 31 in 40 s),
  the recover pose (pouncer pair) or the walk pose (snapper pair), all leaning 22 degrees; after,
  its down card's two sways, then 10 ticks of getting up.
- **Flag on vs off, same seed** (mixed lab, game's own bot, 30 s): identical tally lines (kills
  5.8, 9.7, 11.5, 24.6 s; winch and lobber broken and finished). Lobber gunned: kills 3.3 / 8.4 s
  both ways.
- **At scale:** `foe_lab_batch` waves 1-4, seeds 1-6, the game's bot, flag on vs off: all six
  rows identical (wave, hp lost, kills, hits by weapon).
- **Sounds:** every new cue fired once per take, none culled (four 9 s takes with sound).
- Images: 4 of 8 used, all kept (each read before use; the lobber's re-painted green by script).

## Calls for the owner

1. **Do the drawn slumps and wrecks read as "that one is open / that one is dead" at your play
   zoom?** I recommend keeping them; the 32 px/m still shows the winch and lobber wrecks reading
   as their kinds. If a slumped kind is too easily lost behind Rivet, the cheap dial is the down
   card's scale (`--k` in the pack tool), not a floor mark.
2. **Do the eight new sounds read as their kinds?** I cannot listen here. Play wave 2-6 with
   sound; if one is wrong, change that row's `pitch` (or drop it) in `audio_cues.json`; the
   finisher part waits 0.09 s by design.
3. (carried) A new attack per kind: I recommend not before you have played the four once.

## Still weak

- Nobody has played or heard it. The sounds are blind picks by pitch from the library.
- A broken lobber is short and can hide behind Rivet when he stands over it.
- Only falls (rounds, blunt, fire) and the finisher land in the drawn wreck; a blade cut, a
  plasma hole and a blast still cut or burst the standing card (the machines' own deaths).
- The stunned recoil (`296026c0b`) is unit-tested but not filmed: my lab try with the electro
  gun never drew it.
- The four kinds' register is still 3 of 14 stages (judges, a second pitch); the finisher kill is
  drawn but not a `signature_kills.json` row, so the register's fatality stage does not see it.
- What I would do next: watch a person play waves 2-6; give the blade and blast deaths the wreck
  as their last frame; consider registering the finisher kills.

## Takes worth two minutes (`gtai-masters/n40/foes/`, best first; `frames.json` lists them)

1. `still_wave_32ppm_flag_off_top_on_bottom.png`, then `wave_mixed_32ppm_before_flag_off.mp4` |
   `wave_mixed_32ppm_after_flag_on.mp4`: the mixed wave at play zoom, the game's own bot, same seed.
   Off: the winch's finisher cuts its card in two. On: it lies on its back in its wreck with its
   cable lashed out along the street; the lobber lies green beside Rivet.
2. `still_pouncer_finisher_before_top_after_bottom.png` with `pouncer_parry_finisher_before.mp4` |
   `pouncer_parry_finisher_after.mp4`: parry, finisher; pieces vs a wreck with its springs out.
3. `still_lobber_gun_death_before_top_after_bottom.png` with `lobber_gun_death_before_flag_off.mp4` |
   `lobber_gun_death_after_flag_on.mp4`: a pistol kill; the riddled standing card vs its fall and wreck.
4. `still_pouncer_pair_chain_finishers.png`, `pouncer_pair_chain_finishers.mp4`: parry,
   finisher, the second pouncer broken by the ring and one claw, slumped, finished: two wrecks
   0.8 s apart.
5. `still_lobber_electric_death_before_top_after_bottom.png` with `lobber_electric_death_before.mp4` |
   `lobber_electric_death_after.mp4`: an electric kill; before, the dead lobber stands on.
6. `still_winch_broken_after.png`, `still_snapper_broken_after.png`, `winch_broken_after.mp4`,
   `snapper_broken_after.mp4`, `pouncer_broken_after.mp4`: Rivet
   parries and does not finish; the kind slumps in its own drawing and gets up.
7. `<kind>_break_and_finish_with_sound.mp4` (x4): with sound, for your ear.

## Gate (stated exactly)

- `node tools/tests/run_unit.mjs --changed=int-n40` (02:45, 74 mapped test files): **514
  passed, 0 failed, 0 skipped** (11 leak-allowlisted scripts).
- After the figure-top hook (03:00), `node tools/tests/run_unit.mjs --changed` ran the FULL suite
  (it maps the hud file there; not my intent, the brief asked not to): **7461 passed, 0 failed,
  3 skipped**.
- `node tools/tests/run_scenarios.mjs --changed=int-n40` (03:14, on the final code): **41
  passed**. No digest moved; the lane is render only, and the same seed gives the same tally line
  with `--foes-n40` on or off.
- `node tools/lint/lint.mjs` (03:16, on the final code): **all 23 checks pass** over 3648
  GDScript files.
- Every commit went through the pre-commit hook's lint (no `--no-verify`).
- I stopped changing code at 03:15 so these gates hold for exactly what is merged; nothing of
  mine is running, and the tree is clean.
