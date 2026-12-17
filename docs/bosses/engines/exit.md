# Last Exit · Afterparty

[Play the scene](../../../project/dev/field/exit/game.tscn) with `node tools/dev/field.mjs play 04`. Rivet has 82 seconds to get a battered coupe through 2,736 metres of the midnight parade. Beat both rival cars across the line or collect **24 crowns** to bribe the judges and finish in any place. Falling more than 116 m behind the leader before paying the judges ends the race early. The time limit always applies. Pause with Escape or P to retry or return to the field board.

## Driving the line

| Action | Keyboard | Xbox layout |
|---|---|---|
| Steer | A / D or left / right | Left stick or D-pad |
| Accelerate | W or up | RT or A |
| Brake | S or down | LT or X |
| Handbrake | Space | B |
| Horn | 1 | Y |
| Next radio station | R | Press right stick |

The bottom strip uses [mapped actions](../../../project/data/tables/input_actions.json) via ActionLabels. Letting go of the accelerator coasts. A brief steering tap trims the line. Hold for a lane change, then centre the wheel before reaching the target.

- Above 20 m/s, hold the handbrake through a bend to break rear grip. Release when the strip under the speedometer turns lime at 28% charge. Gold segments track the resulting thrust. Braking on release, losing contact or dropping under the speed threshold cancels the bank. Clear a barrier or tug by less than 69 cm for a short boost.
- Follow green chevrons to the next pickup or ramp. A crown also restores speed. At 1,120 m, take the left ramp road for two jumps or the lower right road across the harbor for more crowns. The roads merge at 1,540 m. The progress strip shows the split, merge and each driver's position.
- The top-left badge shows the horn key and its recharge. The key lights up lime when a runner enters the projected path while there is still time to clear it. The tiny car beside it identifies the leading opponent by paint and tail lights. The gap is positive when Rivet leads. The raw `gap_m` receipt uses the opposite sign. Each tick beneath the crown counter pays one of the 24 shares. The plate turns lime once the judges are paid.
- Watch for groups of adult performers crossing the route. A horn blast redirects nearby runners away from your projected lane. Sound it before contact, while they are within 36 m. The speaker badge recharges in just under two seconds. Hitting a runner takes speed and cancels boost. A wheel strike knocks the victim under the car, a centre hit sends them tumbling. The protected spectators stay behind the rail.

## Reuse the model

1. Feed [ExitChase04](../../../project/dev/field/exit/chase.gd) one `advance(command, horn)` per 60 Hz simulation tick. The `Vector3` holds steering from -1 to +1, brake to throttle from -1 to +1, and positive Z for the handbrake. The second argument is a one-tick horn press. The built-in demonstration calls `race.advance(race.pilot(), race.drivers.horn(race))` so the driver sounds the horn on the final sprint. Both the human driver and the [pilot](../../../project/dev/field/exit/drivers.gd) use this API. Continue while the return value is empty. The resolved result is `win` or `loss`.
2. [ExitGrip04](../../../project/dev/field/exit/grip.gd) integrates two 1/120 s force steps per command. Use metres, seconds and radians. Forward motion increases road distance, positive lateral velocity and positive yaw turn right. The road follows a centre line automatically. Steering controls the path across the deck. This approximation suits a race on a narrow ribbon with no reversing.
3. [ExitRoad04](../../../project/dev/field/exit/road.gd) supplies centre, grade, curvature, bank and split width to camera, deck and traffic. [ExitFreight04](../../../project/dev/field/exit/freight.gd) lists encounters by increasing distance. Put a ramp before its obstacle at the same local X and keep the route id consistent. [Contacts](../../../project/dev/field/exit/intercept.gd) check the approach, flanks and exit for all three cars.
4. [Rivals](../../../project/dev/field/exit/field.gd) draft, change lanes for hazards and aim for different branches. Their actual lane at the fork decides the route. Drivers on the same side queue at the taper. A sideswipe causes a skid. Boosting, sliding hard or catching a rival squarely launches a roll. The tow fades before the final bend. Rival hits have separate counters. The older receipt names `parcels`, `manifest` and `tail` still mean crown count, bribe paid and first across.
5. Keep presentation downstream. [Suspension](../../../project/dev/field/exit/suspension.gd) uses fore/aft loading, lateral transfer and landing impulses to drive the chassis independently of its four spinning hubs. The needle reads km/h. The [engine loop](../../../project/dev/field/exit/engine.gd) follows a five-gear pitch curve with separate upshift and downshift points. The existing radio starts on Static Punk.

## Contact order

1. [ExitHull04](../../../project/dev/field/exit/hull.gd) snapshots each pose. Every car keeps both its current and previous position and local axes in a common X/−Z plane. Normalized lane units are only metres on the main road. Convert through `lane_scale` before applying lateral impulses on either branch. Include outboard tyres, yaw, banking, the rig's point of rotation and its height when sizing another body.
2. Advance grip and all three drivers, project each envelope against the usable shoulder and check scene objects. Pickups, boost strips and ramps cross at the front axle. Only a physical bumper overlap can break a gate or tug. A surviving gate stays eligible through the rear quarter and for trailing opponents. The first strike records the obstacle's own location and launch tick. An airborne driver needs clearance above its full height.
3. [The contact solver](../../../project/dev/field/exit/pack.gd) checks the four face normals of each pair. A correction projects back to each driver's road distance and lateral position. If the rail absorbs a push, the other car takes the remainder. Iterate all three pairs until they separate. When the road narrows too much, make room fore and aft. Recheck nearby gates after the final correction. Cooldowns limit reactions and scoring only. Rollovers reserve landing space throughout the arc.
4. [Crossings](../../../project/dev/field/exit/crowd.gd) sweep a runner's whole tick against each car's moving, expanded footprint including the back bumper. Credit the earliest hit once. Test vertical clearance at the crossing fraction. Runner launch and wheel strikes share the recorded contact. A thrown performer can rebound over a second roof without scoring again. Only adults on the course belong to this 36-slot pool.
5. The visible [spray of hot metal](../../../project/dev/field/exit/sparks.gdshader) starts at the overlapping faces on the bank, using the contact speed and side. Closing speed drives the number and reach of streaks. The camera can pass through the fan without drawing over a solid car. Smoke, skid marks, steering kick and engine strain sample the same tyre state. The rig, HUD and effects never feed back into the steering model.

## Staging the parade

[Districts](../../../project/dev/field/exit/bay.gd) place street modules along the banked deck. [Procession](../../../project/dev/field/exit/procession.gd) assigns the tram crossings, lantern rows, Art Deco gates, floats and bridge pylons. Keep these metre marks on a section centre. Before the split, count in 14 m steps from −12 m. After it, start from 1,120 m. The crowd uses these same marks to leave room for supports.

### Buildings and water

[Arcade](../../../project/dev/field/exit/arcade.gd) combines projecting shop fronts, lamps, balconies, windows and awnings into one surface per module. The first UV set addresses the interior atlas. UV2 selects the material and atlas panel. [Silk banners](../../../project/dev/field/exit/bill.gd) hang from the walls, with fixed anchor points and wind displacement down the cloth. [Bent glass signs](../../../project/dev/field/exit/neon.gd) project over the footpath. The painted [sun float](../../../project/dev/field/exit/solar.gd) has raised cheeks, brow, lips and teeth and a separate collar of bulbs.

[Office towers](../../../project/dev/field/exit/spire.gd) share a second material with individual windows, pilasters, lights and rooftop machinery. On the [waterfront](../../../project/dev/field/exit/harbor.gd), the wheel turns at its hub. Each suspended car counter-rotates locally. Cranes, piers, excursion boats and the breakwater sit beyond the two carriageways. The skyline texture fills the distance beyond these buildings.

The [material manifest](../../../art_src/exit_light.manifest.json) records the generated skyline, shop interior atlas, masonry, road texture and banner designs. The [original manifest](../../../art_src/exit_afterparty.manifest.json) records the parade mask and patina. Keep the corresponding Godot import settings beside each PNG. Mesh construction and all motion happen at runtime.

### Cars and wet pavement

[Coachwork](../../../project/dev/field/exit/coachwork.gd) lofts the car from transverse sections around the two axle positions. Rivet’s coupe has punched metal guards, louvers and a hanging chain. The [rivals](../../../project/dev/field/exit/sport.gd) share the wheelbase. The pink car has a raised wing and split rear lamps. Look for the curved lip, roof intake and four round lamps on the blue car. The [tow tractor](../../../project/dev/field/exit/tractor.gd) has a separate silhouette with amber beacons and an impact variant.

[Paint](../../../project/dev/field/exit/lacquer.gdshader) uses a surface finish code for weathering, glass, rubber, ribbed lamps and chrome, so each body uses one mesh surface. All twelve race wheels spin separately. The [camera](../../../project/dev/field/exit/camera.gd) samples the same lateral load as the suspension. A damped spring follows fast lane changes and takes a single impulse on landing.

[Asphalt](../../../project/dev/field/exit/tarmac.gdshader) derives a reflection ray from the bank normal and lane direction. It samples the shop interiors along that ray, perturbs the lookup with asphalt grain and adds separate pools under the moving cars. These reflections approximate the street geometry. The player's tail lights turn with the rear axle, brighten on braking and throw colour into the [water spray](../../../project/dev/field/exit/spray.gdshader). The spray uses one multi-instance draw for both tyre tracks.

### Performers and spectators

[Performers](../../../project/dev/field/exit/performers.gd) instance a torso, head, thighs, shins, arms and hands per costume. [Stride](../../../project/dev/field/exit/dancer.gd) turns the hips into a run, counter-rotates the head and folds the arms as a runner reaches the rail. On impact the [stunt](../../../project/dev/field/exit/stunt.gd) takes the current pose, applies angular momentum and settles onto the bank. Four [two-link chains](../../../project/dev/field/exit/limb.gd) limit extension, joint angles and ground penetration. The pose follows the contact recorded by the simulation. It has no authority over speed, hit counts or lane positions.

[Road view](../../../project/dev/field/exit/road_view.gd) caches frames every half metre on both branches. [Bleachers](../../../project/dev/field/exit/bleachers.gd) build spectator placements once and update the visible instance buffers every six metres or on a route change. A vertex shader animates the gestures. Keep the half-metre cache bounds and branch lengths in step with the road when extending the course.

World-space contact stamps and projected impact effects use the same positions. A shared alpha mask batches the droplets. The `--blood=ink` launch setting changes splashes and pavement stains to ink. Reduced motion steadies the camera, reduces confetti and debris, and suppresses edge streaks, tire clouds, sparks and spray.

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
| The race is trivial or impossible | Tune the rivals' drafting response and gate spacing after handling. | Idle must lose. Both forks should support a human win. Keep at least a minute of active pilot play. |

The grip values exaggerate acceleration for a short arcade course. A speed-sensitive rack and independent input rise and return rates follow the gamepad and keyboard guidance in [NVIDIA's vehicle manual](https://nvidiagameworks.github.io/PhysX/4.0/documentation/PhysXGuide/Manual/Vehicles.html). Air resistance, longitudinal load shift, axle slip angles and yaw torque draw on [Marco Monster's Car Physics for Games](https://rsms.me/etc/car-physics/). Each axle spends part of its available traction on acceleration or braking, leaving a bounded lateral force. This adapts the combined tire-force idea in [NVIDIA's tire model](https://nvidiagameworks.github.io/PhysX/3.3/PhysXGuide/Manual/Vehicles.html). A saturating curve, lane centring and reduced rear grip under handbrake are local arcade choices.

## Checks before handoff

- `node tools/tests/run_unit.mjs --select=test_studio_exit,test_field_routes,test_exit_parade,test_exit_pose,test_exit_dial,test_exit_spacing,test_exit_contacts,test_exit_clearance` exercises steering, grip, digital taps, analog actions, both routes, airborne clearance, crowd reactions, horn cooldown, rival contacts and both ways to win. The [pose tests](../../../project/tests/unit/test_exit_pose.gd) also check limb lengths through all six impact variants, sheltering at the rail, road interpolation on each branch and all three body meshes.
- [Contact cases](../../../project/tests/unit/test_exit_contacts.gd) cover oblique and glancing strikes, early landing, a sudden route change, a hit at the rear corner and a late impact invalidating a near miss. [Clearance tests](../../../project/tests/unit/test_exit_clearance.gd) verify mesh bounds, banked contact points and a single arc during a roll. [Spacing tests](../../../project/tests/unit/test_exit_spacing.gd) check both full pilot routes and a forced three-car pinch at the merge. Repeat these whenever width, suspension, steering or the roadway changes.
- `node tools/dev/field.mjs check 04` runs the full pilot. Run `review 04` for stills and `film 04` for video. Measure live pacing with `bench 04` separately.
- Inspect the first drift, a crest and the merge. Check the rig leaves the road readable, smoke stays behind the wheels, the progress strip follows all three cars and callouts clear the apex. Repeat with reduced motion and keyboard and pad bindings.
- Keep dialogue keyed through Loc.t. The shipped Rivet card sits beside impact and route remarks. Every optional joke line has a neutral base. The mission writes no campaign state or permanent preference.

## Rebounds and play settings

A thrown performer can hit the near face of an intact barricade after
the score is settled. A second body arriving at the same spot deflects
sideways according to lane order. This does not award a second hit. Check
the gate at 330 m on frames 483–507, then repeat with the gate already broken.

At 1280 × 800, `play 04` and `bench 04` draw the 3D layer at 1600 × 1000
with 2× MSAA. The dash stays at display resolution. Use `play-stills 04`
to compare with the higher sample count in `review 04` or `film 04`.
