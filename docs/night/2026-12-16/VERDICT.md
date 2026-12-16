# RTAI · Night 41 decision

**Promote all eight selected directions.** The owner approved both passes for main on 16 December 2026. The first review used `9fc5c6a58`, the second used `0a74e1aea` and the default change landed in `cb464dd0c`. This decision supersedes the earlier recommendations to keep individual studies separate.

## Play from the repository root

```powershell
node tools/dev/run.mjs test_menu --windowed --timeout=1800
node tools/dev/run.mjs gauntlet --windowed --timeout=600 -- --seed=3 --start-loadout=ghost_ohm,ghost_kerf
node tools/dev/run.mjs arena --windowed --timeout=600 -- --boss=king --seed=2 --view=tilt --boss-cam --ppm=32
```

Choose **6 · One more block** on the test menu to play the cab challenge. It keeps the chosen seed. City drive remains available as mode 5. The arena uses the 3D coach in lifted views and keeps the original painted view straight down. The standalone comparison scene reports the active renderer.

| Direction | What to look for | Independent comparison |
| --- | --- | --- |
| Dent | The claimed car loads its springs and leaves a visible gap | `--dent-n41=off` |
| Printworks | Adjacent presses turn at different times | `--printworks-n41=off` |
| Street squad | Officers separate when they lose the car and stay inside the active block | `--squad-n41=off` |
| Rivet | Watch the supporting foot during a stop and reversal | `--rivet-n41=off` |
| Kronk | The trailing leg takes weight on release | `--kronk-n41=off` |
| Relay | Aim through Ohm to carry Kerf around a corner | `--relay-n41=off` |
| Cab | Bank the first fare or risk it on another block | `--meter-n41=off` |
| King | The chassis, wheels and side steps travel through the turn | `--throne-n41=off` |

A normal launch has the reviewed `--n41=on` profile, including its Night 40 and 39 dependencies. Use `--n40=on --n41=off` for the preceding night or `--n41=off` for the pre-umbrella rules. Naming an earlier night on its own selects that profile. Explicit lane settings take priority. For a first-pass versus second-pass comparison use the two commits or the retained films.

## Evidence and limits

- All six mode shortcuts opened, paused and returned unpaused. Three windowed King runs selected the mesh, the painted override and the top view. Godot still reports resources in use on shutdown.
- The twelve cab recordings reproduced their saved hashes. Five Relay runs matched the earlier controls and state hashes without a Night 41 command-line switch. The [street report](n41b-street/REPORT.md) records why some old inputs cannot follow a corrected squad crossing. Keep those inputs with their original revision.
- A replay with a flags header from before promotion keeps its original profile. Headerless tapes retain command-line simulation choices. New tapes include the effective simulation settings. The historical unit fixtures use the comparison profile. The default profile has direct assertions, live scenario coverage and a separate quest golden. Both quest runs paid 1,500 at tick 19,109 with 49 kills and 64 shots. The last checkpoint moved from tick 16,173 to 16,172.
- The [first review](../2026-12-15/INTEGRATION.md) and [second review](INTEGRATION.md) preserve the tested conditions and known weaknesses. Some demonstrations are staged. Shared-machine timings cannot establish a frame-rate gain. A short Relay preview can be ambiguous, a parked cab permits partial walk-through and a fast reversal can expose a crossing step. The longer play pass caught a contractor waiting at a wall for 5.3 seconds.
- The local offline pages are in `build/n41-review`, `build/n41b-review` and `build/n41b-screening`. Open `index.html` in each folder. Their checks, source captures and recordings stay in the main checkout under ignored build output. The GitHub history contains the code, tests and reports.

## Next batch

[Read the Night 42 plan](N42_PLAN.md) for ordinary enemy movement, decisions, visible intent and final reactions. Start with the wall wait, the interrupted step and a matched normal-speed comparison of Rivet’s different finishing actions.
