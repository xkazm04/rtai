# n45 card-steady: Rivet's health card does not flicker

## Now against before
- **Before:** the city card faded out and back whenever a foe's feet point came within 40 px, tick by tick. Half of those spells were under a second.
- **Now:** only a drawn body counts. Rivet, or a blow or round on its way, turns it at once; a foe standing there after 0.25 s. It stays until the place
  has been free for 1.5 s, then comes back over 0.4 s.
- Under `--roam-health-n45`, no new switch. The HUD's top corners are unchanged.

**Expected, and did it hold.** The brief's guess (one tick in, one tick out, the card answers each) held. Also: it tested the feet with a wide pad, so a
man just above the card turned it with nothing under it.

**Earlier work used.** bar-clear (`BossBarClear.body_rect` and `gap`, a near and a far distance, a hold before coming back); the 2026-11-07 `hud/see-through
corners` decision (civilians do not fade it; they still do not).

**Landed** `20171f63f` and this report. Nothing taken back. **Quest 1 does not use the city card:** the one caller of `enter_city` is
`project/boot/roam_world.gd:106`, and `test_the_overlays_alone_never_make_the_city_card` fails on a second.

## See it
`node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn --windowed -- --seed=1 --roam-take=chase --roam-seconds=30`

## Measured
`project/dev/n40_roam/card_probe.tscn`, foot chases of 60 s, one per seed, 1422x800 view (a 16:9 window). The old rule and the new one are stepped on
the same run. "Changes" = the card turns toward see-through or back while it is on the screen.

| seed | card on screen s | changes before / now | spells < 1 s before / now | see-through s before / now |
|---|---|---|---|---|
| 1 | 48.8 | 2 / 0 | 1 / 0 | 0.4 / 0.0 |
| 2 | 36.5 | 0 / 0 | 0 / 0 | 0.0 / 0.0 |
| 3 | 36.5 | 6 / 2 | 4 / 0 | 2.0 / 7.9 |
| 4 | 58.8 | 12 / 6 | 6 / 0 | 9.0 / 12.1 |
| 5 | 50.6 | 14 / 3 | 9 / 0 | 13.0 / 10.8 |
| 6 | 40.4 | 0 / 0 | 0 / 0 | 0.0 / 0.0 |
| 7 | 47.2 | 25 / 5 | 15 / 0 | 10.4 / 12.6 |
| 8 | 59.0 | 22 / 8 | 13 / 0 | 12.3 / 17.9 |
| 9 | 51.3 | 6 / 4 | 3 / 0 | 2.4 / 5.3 |
| 10 | 51.3 | 12 / 4 | 5 / 0 | 5.8 / 6.4 |
| **all** | **480.4** | **99 / 32** | **56 / 0** | **55.3 / 73.0** |

Per minute with the card on the screen: **12.4 changes before, 4.0 now**; spells under a second **56 before, 0 now**.

`hidden` (ticks Rivet was drawn under a card more than 65 % solid) was 0 in every run.

**Film** (`C:/Users/kazda/kiro/gtai-masters/n45/card-steady/`, seed 1, tick 300, 14 s, the same fight and camera): before, the card fades at about
second 12 with nothing under it; now it is solid throughout. I looked at the card cut out every fifth of a second, both takes, not at every frame.
The before was filmed on this tree with the two old files put in place for the take.

**No still with Rivet under the card:** the roam camera keeps him in the middle of the screen, so I could not get him there. The rule for it is a unit test
(`test_rivet_under_the_card_is_urgent`).

**It does still give way:** `see_through_s8.png` (seed 8, tick 570): an officer stands at the card's top edge, the card is faint and he reads through it.

## State
- Lint: all 23 checks pass (the commit hook). One debt line accepted: `dev_loc` of `project/dev/n40_roam` (the probe).
- Unit: `test_hud_see_calm` (new), `test_hud_vitals_city`, `test_hud_vitals`, `test_hud_see`, `test_crowd_readback`: 29 passed, 0 failed.
- Scenarios: none run. Headless, the city view and so the card are not built; the change writes nothing to the sim.

**Written outside my files:** `boot/roam_world.gd` (one line: what the card is given), `dev/n40_roam/` (`card_probe.gd`, `.tscn`; a hook of three lines in
`roam_probe.gd`), `tools/debt/accepted.jsonl`, `docs/decisions.md`.

## Found, not mine
- **The card's portrait wears a striped ring round the neck** (`project/features/hud/art/portraits/rivet.png`). The owner ruled out collar, ring and scarf
  today. It needs a new portrait; I had no images.
- The engine crashed once in a probe run (exit 3221225477, seed 5, the headless view of `bench_world.gd`); the rerun passed. A first run of seed 9 wrote
  no log and passed on the rerun. I did not look into either.

## For the owner
Nothing to decide.

## Still weak
- It is see-through for longer in total than before (table), because a turn now holds. At 35 % the number is harder to read.
- It still fades rather than moving out of the way, as the boss bar does.
- Parked and passing cars under it do not count.
- I did not watch a see-through spell of the new rule at normal speed: I have the counts, the unit tests and one still. The times (0.25 s, 1.5 s) are my first choice.
