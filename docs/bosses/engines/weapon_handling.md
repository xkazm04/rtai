# Weapon handling across cameras

These playable experiments live under `project/dev/`. The core campaign, saves
and loadouts are unchanged. Prototype a new encounter with the smallest matching
piece below, then give its state and inputs a home in the mission.

| Design question | Example | Repeatable check |
| --- | --- | --- |
| Can a hand release a weapon and find its grip again? | [Relay Run](relay.md) | Empty the reel. Watch a missed rewind and a timed one. |
| Will the gun point at its target from a different camera? | [Cloudbreak](cloud.md) | Follow the mask, gaze, bore and deck through the whole turn. Repeat after a knockout. |
| Can a boss read what the player actually did? | [Servo](boss.md#arm-rivet-against-servo) | Keep the weapon. Change the range and cadence. Check the reply and the way out. |

## Keep hands attached

[`RivetArmIK3D.elbow`](../../../project/dev/field/arm_ik.gd) is a stateless two-link
solve, shared by Relay Run and Cloudbreak. All inputs belong to the same local
coordinate system. Give it a shoulder point, a desired wrist point, a direction
to bend towards and the two bone lengths in that order. The optional final
argument limits the elbow's distance projected onto the shoulder-to-wrist axis.

1. Pose the receiver and its two hand sockets first. Subtract the rotated
   wrist-to-palm offset from each socket. Simulate recoil once, on the receiver.
2. Choose a pole pointing down and away from the torso. Mirror its lateral
   component for the opposite arm. The solver supplies a stable fallback
   for coincident sockets and parallel poles.
3. Pick what happens out of reach. Relay clamps the wrist just inside the arm
   span before solving. Cloudbreak supplies `Vector2(.01, upper)`, keeps its
   upper arm rigid and extends a hydraulic forearm to the grip.
4. Orient both links through the solved elbow. Animate trigger pressure,
   fingertip curls and latch movement around this fixed contact. When the
   left hand leaves the gun, transfer ownership of the cartridge to its palm
   until the seat catches it. Test the handoff one tick on either side.

See [the first-person arm](../../../project/dev/field/relay/armature.gd)
and [the rifle](../../../project/dev/field/cloud/rifle.gd) for both policies.
`test_rivet_arm_ik.gd` covers the solve. The per-game tests below check the
poses and visible consequences. Servo has its own moving wrist and blade
poses. A sword needs a readable moving edge in addition to a convincing grip.

The order also works in reverse. In an over-the-shoulder view, key the
shoulder, wrist and foot first. Then carry the weapon on the solved hand.
When the weapon fires, place the muzzle at its physical socket and turn the
bore toward the chosen plate. Measure the lateral offset of the barrel from
the wrist. Use the resulting right triangle to find the point along the
local bore at the same distance as the target, then rotate the whole gun
to line them up. At minimum separation, inspect the vector from the
final muzzle to the hit. An overlap can make a correctly aimed gun appear to
fire backwards. Preserve the pose during hit-stop. Once ejected,
a case or magazine inherits its own velocity. Turn the actor sharply to
check the spent part continues in world space. See the [Servo handling
notes](boss.md#keep-the-weapon-and-the-reply-in-the-same-frame).

## Make one contact legible

**First person.** A Relay hit resolves in game state when the player presses
fire. The simulated target is fixed at that instant. Two ticks of visible
travel finish with the impact sound, tag count and flinch. At 60 Hz the
reference fires on 24, lands on 26 and breaks the carrier on 27. Misses leave
no impact. For a slow projectile where dodging matters, move collision into
the flight simulation. Delaying the feedback alone would take that choice away.

**Turn based.** Cloudbreak's rifle uses one command and one damage event.
The bolt, cases and individual flashes follow each of the four rounds.
At the first four contacts inspect Torque at 105, Daystar at 213, Halo at
370 and Rivet at 520. The opening comes from initiative and command defaults.
Alternate choices, failed timing, depleted charge and the salvage route all
remain playable. Compare the [input tape](../../../tools/dev/field_tapes/03.json)
with the rescue pilot before editing the command clock.

**Action RPG.** [Servo's response](../../../project/dev/servo3d/arsenal/reply.gd)
uses landed hits over a short window. Changing from far to close clears the
previous sample. Two close hits can provoke low pincers even with a pistol.
Spaced hits at range invite a return shot. Three distant hits within eleven
ticks can bring up both rotors for a spread. Servo commits its guard direction
early enough for a flank. Guard coverage, telegraph, contact, counter and
recovery are separate choices. Keep them separate when designing another boss.
Use the [gear table](../../../project/data/tables/servo_gear.json) and
[matching schema](../../../project/data/schemas/servo_gear.schema.json) for the
kit and timing data. Give a new enemy its own evidence, silhouette and reply.

## Make constant circling a decision

With the pistol, a steady circle at eight metres used to beat Servo with full
health. The ordinary lead still applies to the first reply. From the second
reply on, a single return disc can lead a sustained sideways run beyond
4.5 m. The [brain](../../../project/dev/boss3d/duel_brain_3d.gd) averages
completed movement, sampled every nine ticks. It blends in a prediction along
the circle when lateral speed exceeds 56% of running speed, reaching full
weight at 82%. The forecast includes time to release and disc flight.
On the lock sound Servo stops steering. There are 25 ticks until release.

At eight metres, holding either direction now lost. Reversing between ten
and sixteen ticks after the cue won in both directions at each tested delay.
Reversals at 27, 30 and 34 ticks lost. These results belong to a repeatable
test with continuous trigger input. Arena edges can change the outcome.
Before tightening any window, ask a new player whether they can hear the
lock and see the expected line of fire. For another boss, choose a distinct
repeatable habit to observe and give the player a way to exploit the read.

Recheck with `test_servo_reach`. In the [review](revisions.md), compare
the three independent fights and inspect the timing of the reply.

## Prove the player has a choice

- Run an accurate pilot, a stationary hold, a moving hold and a no-input case.
  In the December 17 builds all three armed pilots beat Servo at full health.
  Holding attack in place lost with every kit. Before the circling adjustment,
  moving with the sword left 77 HP and a similar machine gun run lost.
- For Cloudbreak, perfectly timed Strike spam lost. Cover and Link won without
  timed presses. Protect this difference when tuning the timing bonuses.
- Inspect the smallest supported view and the brightest background. Relay's
  fixed dial now carries the cell count at all widths. The winding and
  spindle repeat the charge state through color. On a 4∶3 display check the
  dial, grip, flying reel and reticle through a full turn and jump.
- Compare normal and reduced motion. Check the gun's muzzle, grip and
  magazine against the ground through a fall as well as standing poses.
  In a party shot, test projected heads and ankles against the HUD during
  the attack. An unobscured idle lineup alone can miss the failure.
- Review with a physical controller and a first-time player. Automated action
  injection exercises bindings and timing. It cannot judge hand comfort.

~~~powershell
node tools/tests/run_unit.mjs --select=test_rivet_arm_ik,test_relay_response,test_relay_launcher,test_cloud_opening,test_servo_gear,test_servo_grip,test_servo_reach
node tools/dev/relay_take.mjs
node tools/dev/servo_take.mjs review
node tools/dev/field.mjs play 02
node tools/dev/field.mjs play 03
node tools/dev/boss3d.mjs play
~~~

## Reproduce the earlier art selection

Open `build/after/index.html` for the [forty setting briefs](../../../art_src/after_hours.manifest.json).
The selected directions are M09 The Sump, F10 The Witness, A02 Blackout Overpass and L05 Afterparty. None of their images
is a gameplay frame. The first-person, party and boss review lives at
`build/after/play.html`. Use the separate `reel.csv` for source frames and audio
trims for the 30-second cut. Frame 0 is simulation step 1. Movie files have a
short result hold beyond the gameplay duration.

The art originals and videos live in ignored local output. The portable
`Review.zip` opens after extraction. To republish in a fresh checkout, put
its `art/`, `sources/` and `takes/` in `build/after/`. If restoring from raw
recordings instead, unpack the three worktree archives into separate roots
and pass those roots in Relay, Cloudbreak, Servo order to `after_take.mjs`.
FFmpeg and FFprobe must be on PATH for video work. The previous studio stills
are optional when regenerating from source.

~~~powershell
node tools/dev/after_art.mjs
node tools/dev/after_play.mjs
node tools/dev/after_reel.mjs
node tools/dev/after_play.mjs
~~~

The first publish supplies the edit list input. The second attaches the new
film. The gallery reads live timing from a separate uncaptured run, checking
the field mission outcome, route, resolution and gameplay length against
its review and movie receipts. Capture cadence alone cannot measure live FPS.

## Earlier pass on 17 December 2026

These figures precede the rebuilt Relay launcher and Servo weapon poses.
They are individual live desktop runs at 1280 × 800, targeting
60 fps. Use the percentiles and hitch counts when choosing shots. Each average
can hide missed frames. The automated test paths and game recordings use
the same actions. Durations stop at the result, before the recording tail.

| Run | Play time | Mean fps | 99th percentile | Maximum | Over 25 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Relay Run | 68.75 s | 60.021 | 22.41 ms | 43.59 ms | 2 / 4119 |
| Cloudbreak | 70.23 s | 60.001 | 22.32 ms | 38.53 ms | 20 / 4206 |
| Servo · Pistol | 22.33 s | 60.021 | 21.63 ms | 24.57 ms | 0 / 1160 |
| Servo · Machine gun | 33.62 s | 60.004 | 20.89 ms | 22.34 ms | 0 / 1837 |
| Servo · Sword | 23.50 s | 60.011 | 20.98 ms | 23.31 ms | 0 / 1230 |

Servo's sample window excludes the first 180 steps of arrival and transition.
The total play times include them. All three live fights finished on the same
steps as the recordings. A different machine or a different scene can change
pacing substantially. None of these measurements establishes input latency.
