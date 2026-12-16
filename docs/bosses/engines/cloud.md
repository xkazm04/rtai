# Cloudbreak • command battle on a carrier wing

Run `node tools/dev/field.mjs play 03` and take the first decision as Rivet. Up and Down
select, accept or interact commits. A mouse click can choose and commit in one gesture.
On a pad the same actions drive the command rows. There is no time limit at a menu.
On the opening turn, wait 90 ticks (1.5 s) to see the route switch. Press Left or Right
or click the switch for the sunset Flare run. That choice closes when the first move starts.

The extra button press during a cast is optional. Time it with the moving ring for a
boost or a parry. Strike earns 34 charge, or 44 on a timed hit. Cover earns 60 and
protects the party from one volley. Each operator can spend 60 charge on either command below.

| Ally | Link | Salvage |
| --- | --- | --- |
| Rivet | Phase Skip delays Daystar by 18 or 27 initiative units | Cable Rip deals 225 or 259 damage and delays Daystar by 45 or 54 |
| Halo | First Light restores 47 or 62 HP to the crew and reboots fallen allies | Sun Thief deals 145 or 171 damage and grants up to 30 charge to each living ally |
| Torque | Shell Split exposes armor for one or two hits | Gear Shred deals 263 or 306 damage and exposes armor for three hits |

Damage figures assume intact armor. Exposed armor multiplies incoming damage by 1.5.
One Link lights one of the three diamonds on its operator's card. Fill every card
to release Daystar. The same three collectors physically change on its wings.
Salvage instead ejects that operator's collector, once per ally. On the first cut,
the warning requires a second press in the **menu**. Changing the command or switching
routes cancels the warning. No charge is spent until commitment. The first hit
prevents release and triggers Flare aggression. Link's combat benefits still work.
If the ninth Link also reduces hull to zero, release has priority while all
collectors are intact. Read `retuned` when branching on a win. Otherwise a zero
hull brings Daystar down, and the surviving crew watches it fall.

Flare aggression shortens Daystar's queue interval from 69 to 54. The optional
Flare **route** also changes the move cycle and replaces Sun Lance with Siphon.
The fullest live capacitor is the target. An unprotected hit takes up to 24 charge,
Cover blocks the drain, a perfect parry returns up to 18. Neither ending writes
campaign state. The caller can read `report()` for HP, channels (`links`), release
(`retuned`) and, if any cuts landed, `salvage` with the contact tick per ally
and −1 for an intact panel.

## Timing and animation

The scripts below live in `project/dev/field/cloud/`. `game.gd` receives one
`advance(pilot)` per host tick. Match the input sequence with calls to
`CloudBattle03.advance(option, tap, switch_route)`. Use −1 to leave the cursor alone.
The same input and action handlers run on every route. A buffered event can appear
again in the next physics poll. Consume that duplicate edge once while accepting
a new press even on the next tick. Never poll a second time inside a pose script.

| Cast | Contact tick | Return to queue | Base contact hold |
| --- | ---: | ---: | ---: |
| Strike | 39 | 81 | 2 |
| Link | 52 | 101 | 4 |
| Cover | 34 | 63 | 0 |
| Salvage | 56 | 118 | 6 |
| Dive | 52 | 103 | 4 |
| Heat Wave | 63 | 119 | 3 |
| Lance or Siphon | 45 | 96 | 3 |

* Cast age starts at zero. The first tap from age 10 through contact consumes the
  timing opportunity. Success spans the last 17 ticks through contact, reduced to
  11 on the Flare route. Earlier taps inside the capture range commit the base result.
* Apply the effect exactly once on the contact tick. Add one hold tick for a timed
  hit except on Cover. `CloudStunt03.beat()` gives a negative windup, zero through
  the hold, then scales the remaining recovery to the same end age. `frame()`
  applies that mapping to the animation clock. Damage, audio, input and initiative
  still use simulation ticks. There is no sleep, global slowdown or extra turn.
* `watch.gd` projects nine actors using initiative units. Costs modify the next
  readiness of the caster, separate from the lengths in the table. The forecast
  assumes an untimed result. Recompute it after a cursor change, route switch,
  confirmed hit, push or reboot. `flight.gd` must include any charge transfer when
  forecasting Siphon. No input prediction is needed.

## Building another fight

1. Keep the two seams in `game.gd` small. Feed the mission host a live
   `advance(pilot)`, `outcome` and JSON-safe `report()`. Feed the renderer a battle
   state. Pilot, keyboard, mouse and pad all submit ordinary commands. Keep
   `battle.gd`, `flight.gd`, `watch.gd`, `impact.gd` and `salvage.gd` free of scene
   objects. The local prototype uses fixed constants. When moving the tune into
   shared game data, use a versioned JSON table and schema, stable move IDs
   and explicit fields for charge, initiative, contact, recovery and payoff.
   Resolve the IDs at the boundary. Keep enum ordinals out of saves.
2. Current ally slots are Rivet, Halo and Torque. Slot 3 is the enemy. Command indices
   0–3 are Strike, Link, Cover, Salvage. Enemy actions follow in Dive, Tide, Lance
   order. Keep the contact and length arrays in `battle.gd`, holds in `stunt.gd`,
   windups in `score.gd`, and labels and icons in `ink.gd` synchronized. A new menu
   row needs both a polygon and the corresponding `commands.gd` hover bounds.
   Text belongs under `CLOUD__` in the English catalog. Use `Loc.t` for paired
   base and `@joke` radio reactions. The host chooses the tone.
3. Build indexed, vertex-painted pieces once in `metal.gd`. Use a separate hinge
   for every moving rigid piece. The character faces local +Z, the deck is Y=0,
   the actor root is between the feet. `rivet.gd` matches the ivory shell, top block,
   return cable, two warm slits and diagonal collar of the in-project hero.
   Its HUD badge samples `project/features/characters/art/d5/portraits/rivet_neutral.png`
   through a silhouette polygon. The gameplay helmet uses independent mesh geometry.
4. Evaluate the enemy and its sockets before the party. In `stunt.gd` turn and
   compress the body, track the moving anchor until contact, hold the pose and
   follow through toward the origin. Let the caster own the trajectory. Rivet
   hooks and banks, Halo raises a reflector, Torque rolls the wheel under load.
   Keep the head above the moving hands. Frame the victim during a dive and
   leave room for the wing sweep. A motion-reduced camera should still show
   the same mechanic.
5. The three channels live on wing indices 8, 3 and 14. `collectors.gd` swaps
   a lost blade for a spar, saves its last world transform and lets it tumble
   with 9.81 m/s² downward acceleration. The wing reacts to the missing lift.
   `effects.gd` switches Heat Wave to surviving emitters 2, 9 and 15.
   A per-instance shader value relights a restored collector. `resonance.gd`
   draws the arc to the actual live socket or fragment. Reuse the batched
   `streak.gd` surface. Avoid spawning a mesh or shader per spark.
6. On the final hit stop advertising the next attack. Finish the current
   recovery, then play the 151-tick departure in `finale.gd` and `manta.gd`.
   Radio reactions and recap live in `dispatch.gd`. Changing the outcome should
   change the enemy silhouette, crew reaction, sound and report together.

The pacing draws on Sabotage Studio’s [account of untimed decisions and optional
hit timing](https://blog.playstation.com/?p=366730). Nintendo’s [overview of
paired commands and counters](https://www.nintendo.com/us/store/products/mario-and-luigi-brothership-119272/)
is a useful comparison when testing whether different actors feel distinct.
This prototype gives those roles a shared decision with a visible permanent cost.

## Reproduction and review

Run from the repository root with the usual Godot 4.7.2 resolver. Measure pacing in
a separate live run, with other captures stopped.

```powershell
node tools/tests/run_unit.mjs --select=test_studio_cloud,test_field_harbour
node tools/dev/field.mjs check 03
$env:RTAI_FIELD_TICKS='110,459,744,900,1218,1757,2887,3385,3541,3635,3665'
node tools/dev/field.mjs review 03
node tools/dev/field.mjs bench 03
node tools/dev/field.mjs film 03
```

Look in `build/field/03/` for the event frames, summary JSON, `pacing.json`,
`play.avi` and the encoded `play.mp4` when FFmpeg is installed. A fixed-rate movie
does not measure live frame pacing. At 60 Hz one refresh takes 16.67 ms.
Keep command checks separate from the human-input replay.

* The ordinary rescue pilot wins in 3,741 ticks (62.35 s), 28 turns, eight enemy casts,
  five covers, six strikes, nine Links and 24 timed bonuses. HP ends at
  `[162, 128, 182, 342]`. In the film take the six continuous seconds from
  56.0 s through 62.0 s, zero-based frames [3360, 3720). Torque opens the last latch,
  Halo repairs the final channel and Daystar banks away.
* For a normal rescue without any timed input, use Link whenever the acting ally
  has 60 charge and fewer than three completed Links. Use Cover otherwise. The
  non-timed route finishes with all three allies alive. Repeating Strike alone
  loses even if every timed input succeeds.
* To reproduce the alternate opening, send actual pressed and released action events
  before the matching one-based `advance(false)` call. Send `ui_right` at 95.
  Send `ui_down` at 132, 141, 486, 495, 850, 859, 1030 and 1039. Send
  `ui_accept` at 174, 205, 256, 385, 419, 528, 557, 631, 749, 783, 892, 943, 1072,
  1123 and 1237. Flush the input buffer before stepping. All other ticks have no input.
  At 1260 the three panels are gone, HP is `[162, 79, 172, 877]` and the crew has
  parried Siphon and the dive. The six seconds at 14.9–20.9 s show Halo using stored
  sunlight, Torque exposing armor and Daystar diving.
* For visual QA follow both routes with motion on and reduced. Check the actor
  and target for 24 ticks either side of contact, the last attacking hand at
  contact, and the same pose on every hold tick. At 1280 × 800 keep the acting or
  targeted ally's head inside x=43–1237 and y=103–631. Watch the umbrella clear
  Halo's lenses on the last heal and the charge beam reach the live collector.
  Check the warning before the first cut, the empty spar after each cut, and the
  remaining emitter used on the next Heat Wave. Check the departure silhouette,
  end card and audio tail separately for each ending.
