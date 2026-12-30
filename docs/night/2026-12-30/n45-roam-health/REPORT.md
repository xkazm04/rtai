# n45 roam-health: report

**Now against before** (with `--roam-health-n45=on`; off by default)
Before, free roam as launched shows no health: a car's or a bullet's cost reads from the red edge and the fall only.
Now a torn paper card comes in bottom left when Rivet is hurt: his face, the inked number, a bar with the lost part in
vermilion, "BADLY HURT" at 30 % and under, "REPAIRING" while he heals. It leaves 1.5 s after he is whole.

**Expected, and whether it held.** I expected the old bar to have been held back for a fault. It was not: it was
built off "until stills are judged" (ux REPORT, 2026-12-02) and nobody judged them. I expected showing it to be most
of the work; the look was: the old one is a flat black strip with a system-font number.

**Earlier work used.** UX-13 (`docs/week/2026-12-01/06-frontend-ux/PLAN.md`, owner call C4 a: bottom left, over the
ghost strip), its `HudVitals` (same node, same tail that holds and drains; no second widget), the money ticket's memo
paper and numerals, Rivet's shipped portrait, the see-through rule of the HUD corners (`HudSee`), n44-impact's and
the n44 VERDICT's "health bar in free roam".

**Landed** (`1e16afca1` and this report). Nothing taken back.

**See it**
`node tools/dev/run.mjs project/dev/n40_roam/health_take.tscn --windowed -- --roam-take=stand --roam-seconds=30 --roam-health-n45=on`

**Measured and looked at.** Same scene and camera, switch off and on (`health_take`: two cars, then quiet; the game's
default seed). The card went 82, 63, repairing to 100, held, gone. `car_hits` at 1920x1080: 82, 63, 44, 26, 7, 0,
woken at 100 with the traffic notice, then (by the unit test) out. `roam_probe --roam-take=chase` in a 960x540 window:
police rounds bring it up (99 to 92), it is readable there, and it went see-through once when something was under it.
Clashes: none seen with the money ticket (top right), the notice line or the red edge (the card draws over it).
The ghost strip's plate is 14 px below the card (unit test on the geometry); in every take all four ghosts were
padlocked, so **I never saw a ghost's name under the card**.

**Quest 1** (and the prologue, gauntlet, range) mount the same overlays and never call `enter_city`; only
`boot/roam_world.gd` does, behind the switch. `test_the_overlays_alone_never_make_the_city_card` fails if another
caller appears. With `city` false the node runs the old code. I did not film quest 1.

**State**
- Lint: all 23 checks pass. One debt line accepted: `dev_loc` of `project/dev/n40_roam` (my 22-line film scene; the
  rest of that folder's growth since the baseline is n44's).
- Unit `--changed=int-n45`: 941 passed, 0 failed, 0 skipped (15 allowlisted leak scripts).
- Scenarios `--changed=int-n45` (switch off): 16 of 16. I did not run them with the switch on: the card is drawn and
  stepped in the view only and writes nothing to the sim.

**Written outside my folders:** `boot/roam_world.gd` (owned), `data/loc/en.po` (three `HUD__VITALS_*` keys),
`dev/n40_roam/` (`health_take.gd`, `.tscn`, one line of `dev.json`), `tools/debt/accepted.jsonl` (one line),
`docs/decisions.md` (one line).

**Owner's call:** turn `--roam-health-n45` on? Recommended: yes.

**Still weak**
- The setting `hud_vitals` does not turn the city card off; with the switch on it always comes when he is hurt.
- Seated in a car, the card shows Rivet's health, not the car's. I did not film that.
- Scratch damage (99/100 from one police round) brings the whole card up for about ten seconds.
- The shake on a hit is small and I judged it from stills only, not at normal speed.
- The card's text is the fallback font beside the inked numerals.
- The handheld layout was not drawn or looked at.
- The old bar is unchanged in the other modes.

Takes: `C:\Users\kazda\kiro\gtai-masters\n45\roam-health\` (`frames.json`; `before_720.mp4` against `after_720.mp4`).
