# features/vehicles

The player's cars: arcade top-down handling, enter / exit / hijack, crashes and run-overs.
Depends only on `core/` and WorldContext (LAY-05); the city is reached through the
`VehicleWorld` port, which the composition root implements over the bubble sim
(`boot/city_vehicle_world.gd`).

| File | What |
|---|---|
| `vehicle_service.gd` | `VehicleService` (WorldSystem, 60 Hz): `try_enter(at)`, `exit()`, `driving`, `cars`, `spawn_parked()`, `soul_hijack(id)`, `soul_hijack_traffic(slot)` |
| `vehicle_body.gd` | `VehicleBody`: one car and its handling step (steering slew, grip, drift with hysteresis, handbrake, reverse, speed cap, grip-limited and slip-restoring yaw, impact spin) |
| `vehicle_profile.gd` | per-archetype numbers from `data/tables/vehicle_handling.json` |
| `vehicle_damage.gd` | damage rules + the mass-based impulse (two damage states, then a wreck) |
| `vehicle_contacts.gd` | hull vs solid cells, car vs car (three circles per car), car vs people; `hull_points()` = what traffic brakes for |
| `vehicle_cues.gd` | render cues read off the cars after each tick: `crash`, `hit_metal`, `car_wreck` (explosion), `tyre_screech`, `horn` -> `FxTriggers.fire` (fx_triggers.json cue kind `vehicles`; the audio lane hears the same ids) |
| `vehicle_skids.gd` | tyre marks: inked dashes from both rear wheels while a car slides (render only) |
| `vehicle_fire.gd` | a wreck burns for 24 s: the top-down fire loop (`features/fx/art/fx_fire.png`) on its engine bay, on the emissive canvas above the smoke (render only); a held `fire` light off the day grade. The burn time and the fire's place are the sim's (`VehicleContacts.BURN_S` / `NOSE_M`): a person within `FIRE_R` 1.2 m of a burning wreck's fire dies (`pedestrian_struck(slot, true)`, the same event as a run-over) |
| `vehicle_traffic.gd` | the sim traffic the service rammed: render state on custom.y, D2+ taken over as a body |
| `vehicle_world.gd` | the port (an empty world in tests) |
| `vehicle_view.gd` | draws the service cars with the crowd car layer's mesh + look material, one MultiMesh per damage atlas; wrecks print `art/traffic_atlas_wreck.png` (n-d4's burnt wrecks packed in the traffic atlas layout, cell = art id; built by masters `day-d5/vehicles/build_wreck_atlas.py`) |

Night n39 (`--cars-n39=on`, also under `--n39=on`; an explicit `=off` wins; off = everything above, bit for bit):

| File | What |
|---|---|
| `cars_n39.gd` | `CarsN39.on()`: the switch (`override` for tests and dev entries) |
| `vehicle_tuning.gd` | preset `n39` in force when `--car-handling` names none: `corner_grip`, `power_yaw`, `brake_yaw`, `slide_visc`, `restore_slide`, `hb_spin` (optional preset fields; their defaults are the old model) |
| `vehicle_motion.gd` | render: tyre smoke off the rear wheels in a slide, vermilion brake lamps with a printed glow, steam off a stalled cruiser |
| `vehicle_attitude.gd` | render: the drawn heading leans up to 6 degrees into a gripping corner; the body nods 0.2 m toward the nose under the brake and sits 0.12 m back off the line |
| `vehicle_crash_fx.gd` | render: glass off a hard hit (paper triangles on a ground layer), amber sparks off a wall scrape, soot off a D2 engine |
| `vehicle_night.gd` | the sim additions the service calls: fuse + pursuit |
| `vehicle_fuse.gd` | sim: a crash wreck burns `blast.fuse_s` first, still driving, then blasts cars, traffic and people near it |
| `vehicle_pursuit.gd` | sim: up to two police cruisers on Rivet's trail from wanted level 2 (4 an episode, 6 at level 3); sight that keeps the heat (`sees`), the stall |
| `vehicle_pursuit_drive.gd` | sim: a cruiser's stick: the tail follows and PITs, the flank passes and boxes, both pin; it leaves the trail only for a car it sees on its own street and never closes faster than the gap allows |
| `vehicle_pursuit_trail.gd`, `vehicle_pursuit_avoid.gd` | sim: the trail (corners cut where a car's width is clear, bends at 12 m/s braked for by speed); the line through traffic (three lines rated by the seconds each stays free) |
| `vehicle_pursuit_crew.gd` | sim: a cruiser stopped by a pinned Rivet (or by Rivet on foot) lets its crew out (`VehicleWorld.crew_out`) and stands parked |
| `vehicle_twist.gd` | sim: the PIT: a moving car struck on its rear quarter from the side is turned 2.4 times as far (both ways) |
| `vehicle_burn_look.gd` | render: a car on its fuse: the first damage card with a burn line that crawls nose to tail (the countdown) |
| `vehicle_lamps.gd` | render: headlight cones (dusk, night), the siren strobe of a hunting cruiser (every grade), the fuse's flicker, on the light layer |

Also under the flag: a hull corner that clips a wall is turned off it (`VehicleContacts.WALL_SPIN`), a
22+ hp hit fires `crash_hard` (a 4-tick hold of the clock), the car camera defaults to `speed`.

The chase, and Rivet's answers (wanted level 2 and up, the free-roam city only):

| the police do | what it looks like | Rivet's answer | what it pays |
|---|---|---|---|
| the tail comes up beside his rear quarter and turns in (the PIT, from 10 m/s) | a cruiser level with his boot, then its nose swings into his tail and his car comes round | a jink away as it draws level (the slot is 1.5 m long); or brake: it overshoots and its own rear quarter is in front of his nose | no spin; his nose into its quarter spins the cruiser instead |
| a cruiser sits on his bumper | lights in the mirror, closing | brake-check: stand on the brake | its nose loses 4.5 m/s or more in a tick: it stalls 1.8 s, steaming, siren dark |
| the flank passes and pulls in front, then slows (the box) | a cruiser alongside on the open side, then ahead of his nose, brake lamps lit | ram its rear quarter as it pulls in, or a handbrake turn into the side street | it spins; or it is on the wrong street: cruisers take a bend at 12 m/s and leave the trail only on his street |
| both stop a slow car: one across the nose (the pin), then the crews get out | cruisers still, sirens strobing, officers on foot | reverse out before the second arrives, or get out and fight on foot | a parked cruiser hunts no more; a new one comes only once he is 45 m away |
| a cruiser in sight keeps the wanted level | - | break the line: a corner, then distance (45 m) | the level drains as on foot (20 s a level) |

Night n40 (`--cars-n40=on`, also under `--n40=on`; an explicit `=off` wins; off = n39 above):

| file | what |
|---|---|
| `cars_n40.gd` | `CarsN40.on()`: the switch (`override` for tests and dev entries) |
| `vehicle_pursuit_sense.gd` | the cruiser sees the kerb: the hull's width every metre (`open_m` ahead on a line, `run` for the trail's cut, `open_to` before it leaves the trail for his car). The kerb's 1 m props and 5 m parked cars are `C_PROP` cells; n39 sampled 2.5 m on thin lines and never straight ahead |
| `vehicle_pursuit_box.gd` | the flank passes only in a lane open from 8 m behind him to 18 m ahead, else it shadows him 11 m back on his line |
| `vehicle_chase_sky.gd` | render: a chase that starts in play enters the gfx lane's `city_chase` place (dusk over 2.5 s; 3 s after the heat is gone, day over 6 s; left when the world goes) |
| `vehicle_blast_exit.gd` | the car he sits in blows: he lands 3.4 m out on open ground and gets the city body's car-hit knockdown (`VehicleWorld.fling_driver`), no hp |

d40 (same switch): the box comes from ahead.

| file | what |
|---|---|
| `vehicle_pursuit_head_in.gd` | the second cruiser starts 30 m down a side street ahead of him, turns into his street before he reaches the junction and runs the box (`_box`); no junction in 4 s: the trail spawn; he turns off first: a cruiser out of view is taken back (the episode keeps the car). `off` is the dev A/B (`chase_probe --chase-head-in=off`) |
| `vehicle_head_in_spot.gd` | where: the first junction 40-120 m ahead (asphalt 7 m beside his street's centre line, from the 1 m cells) whose side street is open asphalt and whose timing lets the cruiser reach it 0.6-2.2 s before him |
| `vehicle_pursuit_gap.gd` | a hunting cruiser keeps 7 m + 0.7 s of headway behind another hunting cruiser in its lane and nearer than Rivet (lift inside it, brake inside half): cruiser-into-cruiser losses halved |

Numbers and takes: `dev/n39_vehicles/chase_probe.tscn` (one chase with the escape driver, `--seed=<n>
--chase-seconds=60 [--chase-traffic=off] [--chase-out=<abs json>]`), `dev/n39_vehicles/car_numbers.gd` (handling numbers of a profile, `--cars=off|on`),
`dev/n39_vehicles/car_reel.tscn` (`--car-reel=corner|handbrake|power|crash|bootleg|traffic|chase`).

Input (TickInput): bit `BIT_USE` (0) enter/exit on the press, bit `BIT_HANDBRAKE` (1), `move_y < 0`
throttle (`> 0` brake, then reverse), `move_x` steer.

Traffic yields: every tick the service hands the sim its cars' hull circles
(`CitySimBackend.set_obstacles`, native + GDScript twin); tier-A civilian traffic brakes for them
like for a car ahead. Police cars ignore them (cops ram). A car that stood 2.5 s behind one,
mid-block, pulls out into the oncoming lane when it is clear and returns 7 m past it
(`CitySimCarPass` / native `car_pass.cpp`, flag `F_PASSING`); cars queued behind a service car honk
after about 1 s (`VehicleCues`, render only).

Events (emitter here): `vehicle_entered`, `vehicle_exited`, `vehicle_hijacked`, `pedestrian_struck`.
The camera rig eases to `car` (48 px/m, look-ahead) on `vehicle_entered`.

States (`VehicleBody.State`, also the sim's custom.y on the cars layer): 0 intact, 1 d1, 2 d2,
3 hijacked (Gearbox's teal plate), 4 wreck.

Evidence: `tests/scenarios/scenario_vehicle_drive.gd` (feel route + trace),
`scenario_vehicle_carnage.gd` (hijack + rams + crash cues), `scenario_vehicle_yield.gd` (a parked
car in a lane: obstacles on vs blind; queued time, cars that pass, horns), `dev/showcase/vehicle_frame.tscn` (frames in the real game at
32 / 48 px/m; `--scene=carnage|yield`, `--blind`, `--cue-shots`, `--clip`, `--soul`, `--look=`).
