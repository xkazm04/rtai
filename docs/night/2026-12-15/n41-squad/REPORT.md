# n41 squad - Where did the car go?

The experiment is off by default. Compare `--n40=on` with `--n40=on --squad-n41=on`.
Its registry key is `squad_n41`, lane `n41-squad`. The tactical order is simulation state.
An explicit `--squad-n40=off` still disables the underlying car orders.

## How it plays

Watch the two patrol caps over the roof. Officers fold down as they reach their posts and
rise to shoot. When Dent takes the car, one catches empty air and his partner glances across.
They start separating immediately. A lone officer reaches for the roof. Their ordinary hit,
attack and death poses take priority. There is no stun, invulnerability, speed bonus or change
to the attack clock.

The squad abandons an unavailable car on the next planning tick, even when its physical
footprint still stops movement. Someone en route drops the old route without acting startled.
Someone already there gets up to 48 ticks to move toward the nearest end. The squad checks
the road boundary, walls, other members and reserved destinations. If there is no clear exit,
normal orders resume that tick. The 18-tick gesture can still play.

## Evidence

`M/` = `C:/Users/kazda/kiro/gtai/build/n41-masters/squad/`

- `M/split.mp4` shows the staged intact control, throw and wreck at half speed. Watch at 2.3 s.
- `M/reach.png` freezes the moment one man reaches and the other looks over.
- `M/dent.mp4` shows the whole frame at play speed. The updated `M/frames.json` indexes the integrated films.
- The three source takes from the director are real scene renders. I inspected the poses,
  synchronized crops and original frame. These early takes include the old barrel art under
  the sedan. Integration commit 4bb42c6d0 addresses the car footprint under the Dent switch.
  The fixture now uses production parking for that reason. Its sedan colour can vary from
  these captures. The integrated films show the corrected street. They include all three staged cases in posts.mp4, street-pair.mp4 at full speed and an unstaged seed 11 taxi claim in encounter.mp4.

The loading bay fixture starts with a deliberately staged pair, one car and seed 3. Its pad
presses Dent on tick 116. The wreck control directly changes the vehicle state, isolating the
response from blast damage. All movement and pose decisions come from the game.

| Case at tick 300 | Posts still held | Cumulative officer ticks at car | New loss / exit count |
| --- | ---: | ---: | --- |
| n40, Dent | 0 | 72 | unavailable |
| n41, Dent | 0 | 72 | 2 / 2 |
| n40, wreck | 2 | 442 | unavailable |
| n41, wreck | 0 | 74 | 2 / 2 |
| n41, intact | 2 | 442 | 0 / 0 |

In the Dent take the two claims are gone by tick 116. The previous-frame card sample at
tick 121 reports two distinct drawings. Both return to ordinary animation by tick 146.
The gap at that tick is 4.63 m after Dent or 5.78 m after the wreck, up from 3.26 m.

The unstaged average bot also triggered one real loss and one clear exit in three waves
on seed 3. Both runs took three car posts. The bot took 37.2 damage in each run, finishing
at tick 3146 on n40 and 3136 with this lane. One seed cannot establish a balance trend.

## Checks and commands

The four focused GUT scripts passed 26/26 and closed cleanly. The larger selection of
29 scripts passed 153/153. It included all squad tests plus gauntlet cars, n40 fling and
Dent's vehicle top. The latter reported one orphaned MultiMeshInstance2D. I corrected the
gauntlet car fixture to use a block with cars and close its sessions. Previously the prop
test could finish without making an assertion.

Five staged headless runs exited 0 with no script errors or leaked objects. Windows sandbox
runs report a certificate-store startup error in both arms. The existing gauntlet gauge
also reports resource leaks on exit. The standard Node launcher could not start Godot in the
sandbox, so the final runs used the pinned 4.7.2 console executable with a worktree log.
The film command below is a reproduction recipe. gdformat, gdlint and the debt check pass.
The debt ledger records the temporary scene for removal after the verdict by 2026-12-31.

```powershell
node tools/tests/run_unit.mjs --select=test_squad_car_break,test_squad_car_boxes,test_squad_cars,test_gauntlet_cars
node tools/dev/run.mjs project/dev/n41_squad/car_break.tscn --n40=on --squad-n41=on --sky-n39=rain --kill-feed=off --case=dent
node tools/film/take.mjs res://dev/n41_squad/car_break.tscn --from=55 --frames=180 --out=build/split.mp4 -- --n40=on --squad-n41=on --sky-n39=rain --case=dent
node tools/dev/run.mjs project/dev/n39_squad/squad_gauge.tscn --bot=average --seed=3 --waves=3 --n40=on --squad-n41=on --start-loadout=ghost_dent --pick-filter=ghost --gauge-out="$PWD/build/gauge3.json"
```

For the controls substitute `--case=keep` or `--case=wreck`. Omit `--squad-n41=on` to
compare n40. For the combined demo add `--dent-n41=on --printworks-n41=on` on integration.
The trace prints held posts, visible card cells, positions and cumulative counts.

## Still weak

Two men behind one car are rare on the ordinary kerbs. The normal bot run only produced
one loss. The gesture uses existing patrol artwork and is small at full street scale.
The duck drawing can look like a stomach hit. Other eligible squad kinds separate using
their own locomotion. Only patrol officers have the new reaction cards. No manual playtest
or full scenario gate ran in this lane.

## Calls for the owner

- Keep the immediate release on a wreck? I recommend yes. Leaving the wreck solid preserves
  the street obstacle while the officers look for somewhere else to stand.
- Keep the short split and paired gesture? I recommend trying it in the combined demo at
  normal speed before commissioning a dedicated crouch drawing.
