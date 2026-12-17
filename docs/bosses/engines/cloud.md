# Cloudbreak • command battle on a carrier wing

Run `node tools/dev/field.mjs play 03` to command Torque, the red courier on one wheel.
Up and Down select a command. Accept or Interact commits it. A mouse click can choose and commit in one gesture.
On a pad the same actions drive the command rows. There is no time limit at a menu.
On the opening turn, wait 90 ticks (1.5 s) to see the route switch. Press Left or Right
or click the switch for the sunset Flare run. That choice closes when the first move starts.

### Follow the opening

On the standard route, confirm the highlighted command at each of the first three
menus. Torque uses Axle Crush, Daystar dives at Rivet, Halo casts First Light,
then Rivet shoulders a heavy assault rifle and fires a burst. The player can
choose another command at any menu. For example, open with Cover to soften the
dive, or spend Torque's charge on Shell Split before Rivet fires.

These are combat turns. All three couriers start with 60 charge. In party slot
order the initial ready times are 62, 23, 0 and 9, with Daystar last in the array.
The forecast sorts those times. Halo already has the charge to heal. Rivet's
opening cursor favors Strike so the blue Phase Burst remains available later.
The normal pilot accepts the same defaults and takes the dive unguarded. Passing
the first three menus without timing bonuses gives Rivet 73 damage and 47 HP
back. Timing First Light increases the repair to 62 before the missing HP cap.

### Spend charge

The extra button press during a cast is optional. Time it with the moving ring for a
boost or a parry. Strike earns 34 charge, or 44 on a timed hit. Cover earns 60 and
protects the party from one volley. Each operator can spend 60 charge on either command below.

| Ally | Link | Salvage |
| --- | --- | --- |
| Rivet | Phase Burst delays Daystar by 18 or 27 initiative units | Cable Rip deals 225 or 259 damage and delays Daystar by 45 or 54 |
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
| Strike | 47 | 100 | 2 |
| Link | 52 | 109 | 4 |
| Cover | 34 | 63 | 0 |
| Salvage | 56 | 118 | 6 |
| Dive | 55 | 110 | 4 |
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

## Posing a ranged character

* Keep the muzzle and both grips in receiver space. In [rifle.gd](../../../project/dev/field/cloud/rifle.gd)
  local +Z follows the bore, while the stock follows Rivet's moving shoulder.
  Turn from low ready toward the prow in chest space. Determine the two hand
  positions **after** applying the bolt and recoil. Call the shared
  [RivetArmIK3D.elbow](../../../project/dev/field/arm_ik.gd) in the same space using
  the shoulder socket, grip, outward elbow direction and segment lengths. Limit
  the upper segment's reach and telescope the hydraulic forearm to the wrist.
  [The opening tests](../../../project/tests/unit/test_cloud_opening.gd) measure
  both hands against their grips throughout the animation.
* Tie hit resolution to the command. The first shot at contact and follow-up
  rounds at offsets 7, 14 and 21 share one damage change, one charge adjustment
  and one timing opportunity. `score.gd` clocks the audio. `salvo.gd` originates
  each tracer at the current muzzle. `trace.gd` samples the port and initial
  velocity once per spent casing and keeps the remaining flight in world space.
  The blue burst adds a delay to Daystar's next turn. Salvage launches a cable
  toward Rivet's own collector. All three moves keep his feet on the deck.
* Attach gaze to an opponent. `crown.gd` keeps the prow trained on Rivet through
  wing banking and turns to another target for a directed attack. `stunt.gd`
  orients the helmet using the target expressed relative to the neck.
  Halo reaches toward Rivet on First Light. The green arcs show which allies
  can receive repairs. Damage and healing still use the same event tick.
* Size the camera from the projected highest head and the deck below the
  nearest boot. `lens.gd` widens the shot before pitching down, then adds a
  short impact offset. Reduced motion keeps the home view, disables the
  casing trails and stops the cloud drift. `stock.gdshader` and
  `solar.gdshader` evaluate reflections in world space to retain the sun's
  direction as the camera moves. Keep the deck and sky legible behind the gun.
* `cards.gd` keeps the current actor first through recovery and reads the
  following actors from the updated forecast. `lacquer.gd` draws the slanted
  panels from one corner calculation. Match the menu's hit bounds and the
  painted right edge at each row height. Keep the timing prompt clear of
  the lower left boot, and the enemy forecast clear of Daystar's mask.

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
   braces for recoil, Halo raises a reflector, Torque rolls the wheel under load.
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
node tools/tests/run_unit.mjs --select=test_cloud_opening,test_studio_cloud,test_field_harbour
node tools/dev/field.mjs check 03
node tools/dev/field_tape.mjs 03 --stills
$env:RTAI_FIELD_TICKS='89,105,109,189,213,220,358,370,381,497,518,520,527,534,541,808,1257,3691,4006,4100,4160'
node tools/dev/field.mjs review 03
node tools/dev/field.mjs bench 03
node tools/dev/field.mjs film 03
```

Look in `build/field/03/` for the event frames, summary JSON, `pacing.json`,
`play.avi` and the encoded `play.mp4` when FFmpeg is installed. A fixed-rate movie
does not measure live frame pacing. At 60 Hz one refresh takes 16.67 ms.
Keep command checks separate from the human-input replay.

* The rescue pilot in this revision wins at tick 4,214 (70.23 s). Check the first
  four contacts at 105, 213, 370 and 520. Frame 527 shows the next rifle shot.
  The first blue burst lands at 1,257. From 64.0 to 70.0 seconds the last
  command and departure show the rescue. For a shorter gallery sequence, use
  3.25–9.25 seconds for the dive, heal and burst, or start at 0.9 seconds and
  run for 8.5 seconds to include Torque's attack.
* For a normal rescue without any timed input, use Link whenever the acting ally
  has 60 charge and fewer than three completed Links. Use Cover otherwise. The
  non-timed route finishes with all three allies alive. Repeating Strike alone
  loses even if every timed input succeeds.
* [The Flare tape](../../../tools/dev/field_tapes/03.json) sends input actions
  through the viewport and checks the result against the saved receipt. Inspect
  `build/studio/alternate/03/` for the warning at tick 190, Torque's cut at 272,
  reversed Siphon at 369, Halo's cut at 553 and Rivet's cut at 743. The final
  wave knocks out Rivet. Torque lands the finishing blow. This branch wins
  at tick 3,787 without releasing Daystar.
* For visual QA follow both routes with motion on and reduced. At 1280 × 800
  keep the acting or targeted ally's head inside x=43–1237 and y=103–631,
  Daystar's mask center below y=117 and Rivet's ankles above y=655. Check the
  aim of both visors and the rifle at each shot, plus the charge beam's contact
  with the live collector. Inspect the remaining emitters during Heat Wave
  after the first cut. Review the departure, recap and audio tail for both wins.
