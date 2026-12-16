# Last Exit · arcade pursuit

[Play the scene](../../../project/dev/field/exit/game.tscn) through `node tools/dev/field.mjs play 04`. Finish the 2,736 m run with 24 parcels **or** within 25 m of the courier. Until the manifest is full, a gap beyond 116 m ends the chase. The clock stops at 82 seconds.

## Driving the line

Defaults use **A/D** to steer, **W/S** to accelerate and brake, and **Space** for the handbrake. Arrow keys also work. A pad uses the left stick or D-pad for steering, **RT/A** for throttle, **LT/X** for brake and **B** for handbrake on the Xbox layout. The hint reflects [shipped actions](../../../project/data/tables/input_actions.json) and player rebindings through ActionLabels. Letting go of the accelerator coasts. A brief steering tap trims the line. Hold for a lane change, then centre the wheel before reaching the target.

Hold the handbrake through a bend above 20 m/s. The rear loses grip and the gauge fills. Release when the top edge turns mint at 28% charge. An orange edge tracks the resulting thrust. Braking on release, losing contact or dropping under the speed threshold cancels the bank. Pass just outside a barrier or tug to get a short boost. A glancing impact deflects the buggy and a square one costs more speed. At the split, go left for two jumping overtakes or right for the six-parcel loading road.

## Reuse the model

1. Feed [ExitChase04](../../../project/dev/field/exit/chase.gd) one `Vector3` per 60 Hz simulation tick. X steers from −1 to +1, Y runs from full brake to full throttle and positive Z holds the handbrake. Both human and [pilot](../../../project/dev/field/exit/drivers.gd) use this API. Keep steering separate from pedal strength so a driver can hold full throttle while turning.
2. [ExitGrip04](../../../project/dev/field/exit/grip.gd) integrates two 1/120 s force steps per command. Use metres, seconds and radians. Forward motion increases road distance, positive lateral velocity and positive yaw turn right. The road follows a centre line automatically. Steering controls the path across the deck. This approximation suits a pursuit on a narrow ribbon with no reversing.
3. [ExitRoad04](../../../project/dev/field/exit/road.gd) supplies centre, grade, curvature, bank and split width to camera, deck, map and traffic. [ExitFreight04](../../../project/dev/field/exit/freight.gd) lists encounters by increasing distance. Put a ramp before its obstacle at the same local X and keep the route id consistent. [Contacts](../../../project/dev/field/exit/intercept.gd) consume all crossed gates once, including simultaneous lanes. Clearance tests use the buggy's elevation.
4. Keep presentation downstream. [Suspension](../../../project/dev/field/exit/suspension.gd) uses fore/aft loading, lateral transfer and landing impulses to drive the chassis independently of its four spinning hubs. The screen-space needle reads actual speed in km/h. The map stays aligned to the road while its arrow follows yaw. The [engine loop](../../../project/dev/field/exit/engine.gd) follows a five-gear pitch curve with separate upshift and downshift points. It never sets vehicle speed. Smoke, skid marks, steering kick and engine strain all sample the same tire state. Reduced motion suppresses edge streaks, tire clouds and spray, cuts the debris pool and steadies the camera.

## The axle calculation

Take the vehicle centre as the origin and use radians. Each substep estimates the velocity at the front and rear contact patches from lateral speed and yaw rate. A positive steering angle points to the right.

```text
front_slip = wheel + yaw - atan2(slide + FRONT * spin, speed)
rear_slip  =         yaw - atan2(slide - REAR  * spin, speed)
front_load_target = (REAR - longitudinal * WEIGHT_HEIGHT / 9.81) / (FRONT + REAR)
```

Clamp and smooth load transfer before computing grip. Subtract the squared braking or drive demand from each axle's squared force budget, then take the square root with a small floor. The lateral response approaches the resulting limit through a hyperbolic tangent. The handbrake lowers both the rear tire response and its ceiling. The difference between front and rear moments steers the chassis. A damped yaw spring and neutral-rack assistance let the driver catch it.

## Tuning in order

| What feels wrong | First change | Retest |
|---|---|---|
| A tap sends the car across two lanes | Increase `WHEEL_OUT` before increasing `STABILITY`. Set `SIDE_SPEED` for sustained turns. | At 40 m/s on a straight, 24 ticks at full lock should move about 2.3 m and coast another 1.4 m. |
| A stick feels binary | Inspect the action map dead zone and the response curve in [game.gd](../../../project/dev/field/exit/game.gd). | Hold half stick while accelerating, then compare full stick and mirrored turns. |
| A slide snaps back too hard | Reduce `ALIGNMENT` first. Retune `YAW_SPRING` and `YAW_DAMPING` together if the heading wobbles. | Repeat the 24-tick test with handbrake. Expect roughly 21° peak slip and 2.3 m of carry after release. |
| Braking and throttle feel identical under steering | Check the mass-height factor `WEIGHT_HEIGHT`, the axle distances, `GRIP` and `TIRE_RATE`. | Front loading rises while braking. Ramps isolate the steering rack until touchdown. |
| The chase is trivial or impossible | Tune the courier's drafting response and gate spacing after handling. | Idle must lose. Both forks should support a human win. Keep at least a minute of active pilot play. |

The grip values exaggerate acceleration for a short arcade course. A speed-sensitive rack and independent input rise and return rates follow the gamepad and keyboard guidance in [NVIDIA's vehicle manual](https://nvidiagameworks.github.io/PhysX/4.0/documentation/PhysXGuide/Manual/Vehicles.html). Air resistance, longitudinal load shift, axle slip angles and yaw torque draw on [Marco Monster's Car Physics for Games](https://rsms.me/etc/car-physics/). Each axle spends part of its available traction on acceleration or braking, leaving a bounded lateral force. This adapts the combined tire-force idea in [NVIDIA's tire model](https://nvidiagameworks.github.io/PhysX/3.3/PhysXGuide/Manual/Vehicles.html). A saturating curve, lane centring and reduced rear grip under handbrake are local arcade choices.

## Checks before handoff

- `node tools/tests/run_unit.mjs --select=test_studio_exit,test_field_routes` exercises the steering envelope, mirrored input, braking, drift release, airborne isolation, collision response, cancelled charges, deterministic replay, both routes and idle failure.
- `node tools/dev/field.mjs check 04` runs the full pilot. Run `review 04` for stills and `bench 04` separately to measure pacing. Fixed-rate film captures cannot establish live performance.
- Inspect a hard drift, a crest and the merge. Check that the rig leaves the road readable, smoke stays behind the wheels, the map follows the chosen deck and callouts clear the apex. Repeat with reduced motion and keyboard and pad bindings.
- For a player-input probe, instantiate the field host, disable its automatic physics tick and call the mission's `advance(false)` exactly once per test step. Duplicate the action's mapped event and preserve its keyboard device id. Send press and release via `Input.parse_input_event`, then flush the input buffer. For the pad, choose a bound joystick motion event for a partial stick or trigger. Test 7–12 tick holds as well as a continuously updated driver.
- Keep dialogue keyed through `Loc.t`. The shipped Rivet card sits beside impact and route remarks. Every optional `@joke` line has a neutral base. No campaign state or permanent preference is written by the mission.
