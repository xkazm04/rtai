# Switchyard · The Witness

Play [the crossing](../../../project/dev/field/switchyard/game.tscn) with `node tools/dev/field.mjs play 07`. Someone blew up Rivet’s workplace. The robot in the long coat left a brass detonator at the first emergency door. Carry it across 35 piers and reach the last gate in under 110 seconds. A press or a fall costs a heart. Lose all three and the crossing ends.

The opening plays as soon as Rivet moves right. Hold the hook while running to pull the welder out of the grate. Follow the mint beam to the landing. The detonator snaps into Rivet’s hand as he crosses it. Watch the helmet counter beside the hearts. All six coworkers can make it out, and each person rescued will be waiting at the gate.

## First crossing

| Move | Keyboard and mouse | Xbox layout | What to watch |
|---|---|---|---|
| Run | A / D or arrows | Left stick or D-pad | Each hazard stripe is roughly a short stride. Wait until the last stripe to jump a long gap. |
| Jump | Space, E or Up | A or B | Release early for a short hop. Hold to float over the lip of a high pier. |
| Swing | Hold F or either mouse button | Hold RT, LT or X | Catch the glowing hook and keep holding for an automatic release. Jump as the cable turns gold to throw yourself farther. |
| Air kick | Press jump again | Press jump again | One extra launch per flight costs three lit cells. A complete mint group pays for one kick. |
| Train rescue | Jump near the edge without holding the hook. Release jump and hold S or Down on descent. | Jump, release, then hold down. | The red spring lifts a worker. A fast drop adds speed and height to the rebound. |
| Crane rescue | Hold the hook and jump on gold | Hold the trigger and jump on gold | Above each train a timed throw uses the recovered detonator to release the worker remotely. |

The last train carries a welder who can shut down the final press. Landing on the train or timing the cable release sends the welder to the overhead breaker. When all three lights switch to mint, run straight across. Without that rescue the press cycles normally. On a retry the breaker stays in the same position. The service lift brings the welder down at the exit beside the actual crew saved along the way.

The [action bindings](../../../project/data/tables/input_actions.json) supply the labels in the live hints. The input reader supports remapped controls. Only physical contact earns a freight stamp. A train's first stamp repairs one missing heart or adds up to three cells if Rivet is healthy. A full nine-cell bank can also repair damage when a cell is collected, leaving three cells. The assisted swing still clears a gap without a timed input. It will leave a worker behind if the train was missed.

## What survives a fall

[Rescue state](../../../project/dev/field/switchyard/rescue.gd) records the first welder independently of five train releases. Both the first stamp and a gold cable throw send a lift to the same worker. The pier ID records the first successful tick so a repeat visit cannot produce a second survivor. The detonator, survivors and opened pursuit beats survive a checkpoint restore. [The escape scene](../../../project/dev/field/switchyard/escape.gd) follows those ticks as the saboteur flees, shutters slam and the winch deposits each worker on a neighboring pier. The mission report gives `rescues` for the whole crew, `remote` for train releases from the air, `seals` for physical stamps and `detonator` for the evidence.

## Reuse the movement

- Feed [YardRunner](../../../project/dev/field/switchyard/runner.gd) one [YardControl](../../../project/dev/field/switchyard/controls.gd) every 60 Hz simulation tick. The continuous axis is signed and the three booleans hold jump, hook and down. Both live input and the [pilot](../../../project/dev/field/switchyard/pilot.gd) follow that contract. Keep the sole as the reference point. Coordinates are pixels, positive Y points down, velocity uses pixels per second.
- [The motor](../../../project/dev/field/switchyard/motor.gd) moves a grounded rider by the deck's displacement first. A jump inherits up to 68 px/s upward and 50 px/s along the run. A descending lift cannot shorten the jump. At a walk-off, store that velocity through the seven-tick grace window, then clear it. A landing, cable grab or paid kick must cancel a dive.
- [Footing](../../../project/dev/field/switchyard/footing.gd) checks old and current boot positions against moving one-way tops. A nine-tick press buffer favors a free landing jump when the next few steps reach a platform or spring. Both the probe and movement use the same velocity projection. Keep that projection free of side effects. Losing a heart restores the last fixed pier, including its collision search index.
- [The cable](../../../project/dev/field/switchyard/line.gd) measures angle from downward vertical. At attachment, subtract carriage speed before projecting velocity onto the tangent. Reel toward a safe height, then add carriage speed back on release. The cable, gold cue and launch all read the same angle. The assisted release is important for first-time play.
- To extend the route, add successive [piers](../../../project/dev/field/switchyard/pier.gd) in [the runway](../../../project/dev/field/switchyard/runway.gd). Each specifies width, height, outgoing link, gap and optional drive. A drum carries the rider up the same curved top used to test landing. Put a fixed recovery point near each moving section. The contact search spans the previous pier through two ahead. Retest long chained launches if a new route can skip several platforms.

The timing model draws on [Maddy Thorson's discussion of jump forgiveness](https://www.maddymakesgames.com/articles/celeste_and_forgiveness/index.html). The separation of a rider's movement from the platform's own displacement follows [the moving-solid discussion](https://www.maddymakesgames.com/articles/celeste_and_towerfall_physics/index.html). Switchyard uses continuous foot coordinates, one-way surfaces and a powered cable. Its values are tuned to this dock.

## Tune one thing at a time

| Symptom | First adjustment | Check after changing |
|---|---|---|
| A short tap lurches forward | Inspect `YardControl.response` and the action dead zone. The response is zero at the dead zone and reaches full travel at 0.86 action strength. | Try mirrored slow steps and a hard reversal. `BRAKE` should stop a full run in about six ticks. |
| The apex feels hard to steer | Adjust the `HANG` velocity window before changing gravity. While jump is held near the peak, gravity scales to 62%. Descent beyond 156 px/s uses 116%. | A tap climbs about 45 pixels and a hold about 170. Check the same exit from both phases of the lift. |
| The player wastes charge near a ledge | Keep `WAIT`, `COYOTE` and `BOOTS` separate. They govern early presses, late presses and contact width. | Test the last free tick, the next paid one and a buffered landing with three cells. |
| The cable gives no time to react | Widen the angle between `SNAP` and `OPEN`. Keep the gold phase visible and make its boost exceed the assisted launch. | Clear a moving hook with a long hold, a timed jump and an early release. Check the next press after each. |
| Springs land short | Inspect the cap height and exit speed together. The initial launch keeps at least 385 px/s for 30 ticks with forward input above half strength. A fast drop adds 74 px/s of lift and starts at 487 px/s or faster. | Retest the last spring at 80% command. Stamp once per train. |

## Presentation and checks

[Rivet](../../../project/dev/field/switchyard/rivet.gd) solves the gripping hand before the elbow. The paired warm eyes, ivory service block and diagonal collar come from the campaign design. The shoe phase and footstep cue share distance traveled. The [HUD](../../../project/dev/field/switchyard/hud.gd) reserves the space between Rivet and the next platform for play. Reduced motion suppresses the blast, falling kilns, swinging furnaces, flying sparks, speed crescents and airborne wreckage. It slows the molten channel. The gate, hoists and rescue cues still track the simulation. [Event remarks](../../../project/dev/field/switchyard/dispatch.gd) have a neutral line and an optional `@joke` variant. The mission never writes campaign progress. The seven built-in image generations and prompts are recorded in the [art manifest](../../../art_src/field_witness.manifest.json). The two distant views, articulated hero parts, machinery, cast and blast effect are separate from the playable course.

1. Run `node tools/tests/run_unit.mjs --select=test_studio_switchyard,test_witness_rescue,test_field_crossing`. The [movement tests](../../../project/tests/unit/test_studio_switchyard.gd) cover variable height, stick response, reversals, late jumps, lift momentum, partial-stick spring travel, slam rewards, cable throws, respawn and a complete pilot crossing, the [start of the blast](../../../project/tests/unit/test_witness_rescue.gd), holding evidence over death, the two rescue routes, a rescued operator cutting the power, a live press without the operator and repeat rescues.
2. Run `node tools/dev/field.mjs check 07`, then `review 07` for screenshots. Inspect the first cable at tick 36, the first evacuation, the detonator pickup, boot contact on the turning crates, a fast drop, a gold throw and the last moving lift. Use `bench 07` for live pacing and `film 07` for a fixed-rate recording.
3. For an input probe, add the field host, disable its automatic physics tick and call `advance(false)` once per test step. Duplicate bound events from InputMap, preserve keyboard device IDs and feed them through `Input.parse_input_event`. Flush between changes and allow input edges to advance before repeating a jump. Test a keyboard run on all five trains with a missed hook and a press hit. Then use a stick and trigger for the high route. Expect a recoverable fall, one stamp per train, device-specific prompts and a damage-free upper crossing with good timing.
