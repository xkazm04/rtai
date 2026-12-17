# Boss Workshop movement and contact

Use [the workshop](../boss3d.md) to start a new opponent. This page describes the
60 Hz response and pose contract in `project/dev/boss3d/` and `project/dev/servo3d/`.
Both opponents use the same Rivet controls. The fight leaves the reason for the
delivery and Rivet's next job open.

## First contact

The overhead delivery takes 96 steps. Move, jump, dodge or counter immediately.
A fresh Strike starts an 11-tick jab. Tap on any of the final 3–7 ticks to swat the
token back in either fight. Counter has a wider 14-tick window. In either case
stay within 2.25 m of the landing point. A return gives 32 charge. A missed
opening costs no HP. Holding Strike from the start cannot auto-return the token.

Rivet can move through all 84 steps of the turn into 3D. A jab can be interrupted
immediately by guard, jump or dodge. The 3D models replace the overhead cutouts at
step 30 of the turn. The first enemy attack begins on overall step 180. Damage
starts here. Keep the two projections of the same world positions in agreement.

`DuelStage3D` records each press before the next physics sample. A press and
release between samples still reaches the simulation exactly once. Held Strike
chains. `DuelBuffer3D` retains a Strike for seven steps and a defensive command
for five, counting the step of input. The first valid cancel spends it. A tap
during hit-stop reaches the first live tick. Test with a tap, a hold, a reversal
and a second command during the hold. A perfect pilot cannot exercise these
differences by itself.

| Rivet action | First contact after input | Animation length | Contact hold |
| --- | ---: | ---: | ---: |
| Jab | 3 | 14 | 3 |
| Hook | 5 | 16 | 3 |
| Overhead | 7 | 24 | 5 |

The first contact arrives in 50 ms of simulation time. A miss produces only the
glove trail. A landed strike transfers weight on that same frame, holds both
poses, then rolls the casing beyond rest. Put the arc on the moving glove and
the nearest grounded metal. An enhanced strike holds for six steps. A break,
phase change or air slam holds for eight. The terminal collapse has its own
clock. The jump lock lasts three steps, so an early discharge must still slam on
step three if charged and within 5 m. Avoid treating frame rate or movie duration
as measurements of input latency.

## Arm Rivet against Servo

Run `node tools/dev/boss3d.mjs play`. Choose Servo, click **Kit** or press
Left or Right to cycle the preview, then start any arena. Retry keeps that
choice for this session. Pause and choose **Weapon and arena** to change it
before a new fight. Fists are the initial kit. Kiln keeps its unarmed rules.

Fire or Melee uses the selected weapon. Tap for one attack or hold to chain.
Rivet aims at Servo while moving, so strafe to change the attack angle.
The first 2D catch is still a swat or counter. After arrival the strip below
Rivet's health shows uses remaining, recovery and the next special strike.
The timings below count live ticks from attack start. Contact spends one use
even on a miss or deflection. A dodge or guard before contact cancels for free.
Movement, Counter, Jump and Ghost still work while the strip refills.

| Kit | Reach | Contact / duration | Damage | Cost and opportunity |
| --- | ---: | --- | --- | --- |
| Pistol | 18 m | 2 / 16 | 27 | Six rounds, then a 45-tick reload. Start with Focus. Wait 25 ticks after firing before the next trigger for +32 damage and a piercing shot. |
| Machine gun | 14 m | 6 / 9, then 1 / 4 | 12, then 10 | Spin up, then fire at 62% travel speed. Recover a cell per six idle ticks. Empty all 12 and vent for 55 ticks. |
| Sword | 3.98 m plus lunge | 4 / 15, 6 / 18, 9 / 27 | 30, 40, 70 | Three cuts, then recover for 24 ticks. Restore one cut per 14 idle ticks. Strike over 1 m high for +19 damage. |

### Give Servo evidence before it acts

`ServoReply3D` sees landed strikes while Servo is upright. Store the live tick
and whether Rivet was within 4.32 m. Clear the history on a range change and
forget hits after 79 ticks. Only choose a reply at a natural cast boundary,
after at least two such hits. Leave an ordinary cast between replies. A gun at
point-blank range can earn the same pincers as a sword. A player can bait
that response, circle the committed guard, counter or withdraw.

Servo commits its guard direction at the start of the tell. The front covers
about 57° either side. It closes nine ticks into the tell and opens when the
countdown drops below 14. The weapon can still track its eventual attack
until lock. A deflection costs a use and deals no damage. Focus, a heavy
third cut, a vaulting cut or a perfect-dodge riposte pierces it. Stagger
cancels the guard. The badge reports the current guard and contact result.
Training prompts and floor areas remain optional.

| Response | Condition | Tell | Lock | Active ticks | Recovery | Read and answer |
| --- | --- | ---: | ---: | --- | ---: | --- |
| Rotor pincers | Close hits and still within 5.3 m | 57 / 47 | 30 | 0–16 | 44 / 36 | Crossed horizontal rotors unfold low. Jump or retreat. |
| Return shot | Spaced distant hits | 56 / 46 | 25 | 0–32 | 42 / 34 | One rotor shields the torso. Step off axis or counter the single disc. |
| Three-way spread | Last three distant hits span at most 11 ticks | 64 / 54 | 25 | 0–32 | 46 / 38 | Both rotors stand upright. Dodge through the fan or counter one of its three lanes. |

Use the pause menu's practice list to repeat any response with the equipped
kit. Each attempt gets its own fresh resources and fixed initial guard axis.
A counter holds six steps and sends the caught shot back over 14 live ticks.
The spread is a single volley and can hurt the player at most once.

### Extend a kit

1. Set reach, capacity, reload, movement factor and per-stroke contact,
   duration, damage and stress in `servo_gear.json` and update its schema.
   Register stable IDs and exact stroke counts in `ServoSpec3D`. Reject
   incomplete tables atomically. Keep mutable counters in `ServoArm3D` on
   the duel. Equip when constructing a stage or drill.
2. Author the hold points in `ServoHardware3D` and the pose in `ServoGrip3D`.
   Inspect the off hand, muzzle, blade and helmet in a strafe and at contact.
   Build meshes once. Reuse the arsenal effects during sustained fire.
3. For each new response, decide what landed evidence is sufficient, commit
   its shield axis, and publish its lock, last contact and evasion rules in
   `DuelThreat3D`. Reuse the same path for physical poses, ETA, training
   and damage. The disc advances 0.675 m per tick. The two outer ports are
   0.876 m either side of center and fan outward by 0.146 radians.
4. Add localized kit text, practice titles, a pilot that uses ordinary
   commands and tests for cancellation, cost, miss, flank, contact and
   return. Compare pilots with both aids off and on. These Express pilots
   finished at 100 HP in 1,988 steps with fists, 1,340 with pistol, 2,017
   with machine gun and 1,358 with sword, including arrival and hit-stop.

### Keep the weapon and the reply in the same frame

The pilot uses the live attack commands. A sword opening spends a dash to close
distance before drawing. The first cut crosses the body and settles beside the
opposite hip. The next cut rises out of that pose. The last plants a boot and
takes both hands overhead. On a jump, pitch the blade down toward the plate.
Use [the pose keys](../../../project/dev/servo3d/arsenal/cuts.gd) in actor space.
Key the wrist, edge orientation, chest translation, turn and lead foot together.
At the outer end of reach, lean over the lead boot. Preserve the length of the
blade and the outgoing pose when the player starts another action.
At long reach a recoiling plate can leave the steel on the contact tick.
The charged tip then conducts briefly to the chassis or a nearer knee.

A slash follows the fitted glove. The live effect uses the plate bounds to
place the impact cheaply. The separate review traces the blade segment against
the rendered triangles on each contact, after recoil. For a block, only a
rotor counts. Keep both tests out of damage resolution. Check the first held
frame, release and recovery, especially when the arms cover each other.
The [trail](../../../project/dev/servo3d/arsenal/streak.gd) follows the recent
tip and root samples. It interpolates angles to keep the tip on an arc.

For a gun, put the barrel origin on the mesh with the slide forward. Turn the
bore toward the selected plate on release. The machine gun chooses the upper
barrel as the drum rotates. A lateral grip lets Rivet reach across without
stretching the elbow past its limit. The supporting hand returns from a
counter before the next shot. Fold the shooting elbow when Servo crowds Rivet.
Read the final muzzle after aiming, then check whether the other palm still
encloses its handle. A jump can bring the visor inside the gun. Aim for the
exposed shoulder plate or the lip of the raised rotor in that case.
A cyan focus round pierces the shield. An amber
stream can glance off both raised rotors. The spent case travels in world
space even when Rivet turns. The [magazine](../../../project/dev/servo3d/arsenal/feeder.gd)
drops from the animated socket and the replacement comes from Rivet's belt.
The clock still decides when the weapon is ready.

### Capture armed play

The Express Blue launcher keeps a separate folder per kit under
`build/round/servo/`. With no kit argument, it plays pistol, machine gun and
sword in sequence. Check and review record the live events, contact geometry
and outcome. Review also saves frames and checks both the weapon hand and
helmet against the viewport. The bench records real frame intervals with
no capture or contact inspection. The movie includes the arrival, fight and
result hold with game sound. The ordinary `boss3d.mjs film servo express`
route still films fists by default.

~~~powershell
node tools/dev/servo_take.mjs check
node tools/dev/servo_take.mjs review
node tools/dev/servo_take.mjs film
node tools/dev/servo_take.mjs bench
$env:RTAI_DUEL_TICKS = "212,216,220,236,266,270,612,635"
node tools/dev/servo_take.mjs review sword
$env:RTAI_DUEL_TICKS = $null
~~~

Count pilot steps from one, including held frames. In the movie frame zero
corresponds to step one. Inspect these transitions at playback speed first.

| Kit | Steps | Check |
| --- | --- | --- |
| Sword | 212–241 | Draw, cut, carry across, rise |
| Sword | 261–277 | Both hands lift, drive, stop and follow through |
| Sword | 612–635 | Deflection, recoil, guard pierced |
| Pistol | 182–201 | First focus shot, lifted muzzle, case and second shot |
| Pistol | 280–354 | Eject the empty cell, seat the next and break the single shield |
| Machine gun | 186–230 | Twelve shots, moving aim and barrel recoil |
| Machine gun | 331–343 | Four rounds skip off the double guard |
| Machine gun | 385–412 | Defend against the three-way cast and return one disc |

## The seven signatures

A tell counts down through zero. Lock is the number of live ticks still to go
when tracking stops. Active ticks below are relative to zero and include both
endpoints. Recovery is the difference between the last possible damaging tick
and the next tell on an uninterrupted cast. Paired numbers give phase one then
phase two. They exclude hit-stop, breaks and the opening handoff.

| Move | Tell | Lock | Active ticks | Recovery | Read and answer |
| --- | ---: | ---: | --- | ---: | --- |
| Servo drop | 69 / 59 | 30 | 0 | 58 / 50 | One rotor scoops. Follow the parcel under the banking courier. Counter or leave its landing point. |
| Servo sort | 78 / 68 | 38 | 0, 20, 40 | 46 / 38 | Raised rotors conduct three releases. Cross the row. The second phase skews it diagonally. |
| Servo sweep | 60 / 50 | 34 | 0–30 | 36 / 28 | The working side winds high and dives. Jump the low rim. The second phase delays the lash and extends it from 3.25 m to 3.42 m. |
| Kiln pulse | 54 / 46 | 30 | 0–74 | 8 / 2 | Both hammers rise and drive into the deck. Jump the advancing slag front. The hammers unstick in sequence as the stacks vent. |
| Kiln rush | 56 / 48 | 30 | 0–18 | 42 / 36 | One arm cocks behind the shell, chimneys turn back and both fists ram forward. Counter the charge or move across it. |
| Kiln clamp | 61 / 53 | 34 | 0–16 | 46 / 40 | Both jaws open wide and low. Back out. The leading jaw closes four ticks early in phase two. |
| Kiln vent | 69 / 61 | 40 | 0–38 | 48 / 42 | The presses brace against the ground. Leave the intake axis and strike the exposed side during the jet. |

Pulse's short recovery follows a 75-tick moving wave. A close player can
punish the boiler while the crest travels away. For the other six casts the boss
can start stepping again 16 ticks after its last hazardous tick.

## Author a new move

1. Decide what the machine physically does at work. Give each move a different
   support foot, tool height, line of action and release sound. Make a useful
   silhouette at the distance a player sees it. The team at Santa Monica changed
   hand height and camera framing together to make a giant attack legible.
   [Their combat breakdown](https://blog.playstation.com/2023/04/20/shaping-god-of-war-2018s-climactic-boss-encounter-with-baldur/)
   informed how we frame the raised presses and the overhead cargo.
2. Start with a cast in `project/data/tables/boss3d.json`. Give its rig an
   approved action in `DuelScore3D` and the corresponding schema and tool checks.
   Test the shortest phase. A tell must leave tracking time before lock, and
   recovery in the table must outlast the entire contact sequence.
3. Choose once per recovery in `DuelBrain3D` from completed movement and visible
   poses. Store a bounded lead, heading and side in `DuelPattern3D`. After lock,
   a change of direction must reliably fool the machine. Sample the identical
   integer path for `DuelThreat3D.touches`, `eta`, the active mesh, the optional
   `DuelWarning3D` layer and the study viewer. Keep trails behind real motion.
4. Compose the body from planted soles up. Lead with the eye, transfer the hips,
   accelerate through the release, then pay the momentum back with moving
   suspension and a delayed tool return. On a stagger, fold from the actual
   interrupted pose. Put attack arcs, recoil and the hold in the same beat.
   [Christian Wohlwend's analysis of contact](https://blog.playstation.com/2022/10/04/game-developers-explain-what-makes-god-of-war-2018s-combat-tick/)
   informed this choice. [Takaaki Yamaguchi's game animation practice](https://www.platinumgames.com/interview/2727)
   informed our use of the opponent's design to determine its repertoire.
5. Check the original Rivet references in
   `project/features/characters/art/view/p55/rivet_bust_card.png` and
   `project/features/characters/art/d5/portraits/rivet_neutral.png`. Keep the
   ivory service cap, paired warm slits and red collar legible through every
   lens. Withdraw the near arm during stagger. Fade only a low tool crossing
   the camera ray to the suit. Honor reduced motion for shake, punch zoom and
   Express speed streaks.
6. Start with both aids off. Check the wide shot, flank and wall in all four
   styles. Use the independent area and timing toggles to inspect the exact
   path. A post-contact wave is part of the attack. A projection of where it
   will arrive belongs exclusively to training. Keep alternate banter in
   matching `Loc.t` rows with an `@joke` suffix.

## Measured behavior

A step below is one call to `DuelState3D.step`, including the opening and
held frames. Times show 60 steps per second. They measure simulation pacing.
Use the separate live benchmark for rendered frame intervals.

| Route | Servo | Kiln |
| --- | ---: | ---: |
| Stand still to defeat | 981 steps, 16.35 s | 779 steps, 12.98 s |
| Circle to defeat | 1,852 steps, 30.87 s | 1,798 steps, 29.97 s |
| Hold Strike and advance to defeat | 984 steps, 16.40 s | 924 steps, 15.40 s |
| Pilot victory | 1,988 steps, 33.13 s | 1,821 steps, 30.35 s |
| Pilot health remaining | 100 | 100 |
| Pilot returns, including opener | 4 | 1 |
| Pilot hit-stop steps before finish | 342 | 275 |
| Pilot stagger steps, excluding holds | 309 | 348 |
| Pilot recovery steps, excluding holds and stagger | 262 | 203 |

The study's circle policy waits for the first tell. It then steers perpendicular
to the boss with a radial correction towards 5 m. Stock non-pilot studies stop at
1,800 steps. Servo leaves 19 HP at that point. A local extension of the same
`duel_study_3d.gd` input loop through defeat gave the longer result in the
table. Both machines changed their unlocked bearing within one live tick of
each tell while circling. Once the bearing locks, a player can leave that line.
The pilot gets no special combat privileges. It uses exact contact predictions,
including when display aids are hidden. Its HP is a regression check. Do not treat it as an
estimate of first-time player difficulty.

### Distinguish a pause from an idle pose

We sampled both rigs every advancing combat tick before the terminal step. We
excluded the opening, hit-stop and stagger. We compared the world coordinates
of the eye, body origin, both active tools, both vent or rack origins and each
mounted courier with their previous samples. A tick was quiet if every point
moved less than 5 mm. The initial sample counts as quiet. This conservative
proxy ignores rotation in place, moving feet, projectile travel and effects.
It can catch a stalled rig. It cannot certify that a cue is readable.

| Route | Servo quiet / sampled | Longest run | Kiln quiet / sampled | Longest run |
| --- | ---: | ---: | ---: | ---: |
| Still | 1 / 776 | 1 | 14 / 579 | 6 |
| Circle | 1 / 1,652 | 1 | 52 / 1,598 | 7 |
| Pilot | 1 / 1,157 | 1 | 18 / 1,018 | 3 |

Kiln's first pass returned to an almost stationary pose while the wave was
still advancing. The alternating press lift and stack purges reduced the
pilot's longest quiet interval from 11 ticks to 3. Preserve the active wave
and give the recovery a physical task if a replacement design stalls here.

### Inspect a moving target

Each review folder for one opponent and style contains `anchors.json`
(`gtai.boss3d_anchors/1`). Match `frames[mark].step` against `runs.json` before
using a PNG. `move`, `phase`, `side` and `left` identify the committed action
and the countdown on that pose. During the overhead delivery `left` counts
the arrival. The visible mesh boxes appear only after the switch into 3D.

Each `boxes` row gives left, top, right and bottom as fractions of the image
width and height. Preserve out-of-frame values while checking composition,
then clip to the image for color or contrast tests. An empty array indicates
that at least one corner fell behind the camera. The boxes project all eight
corners of each mesh's local bounds. They can include background and occluders.
For a sweep, choose `tool_0` on the negative side or `tool_1` on the positive
side. Compare its dark metal coverage to the local deck and check that the
helmet stays visible above the rim. For sorting, `slot_0` through `slot_2`
follow the actual locked marks, in order. `target` covers a ground square
centered on the aim point. Ground squares are search regions for color
comparisons between modes. Sample the contact model to test collision.

## Review a change

Run from the repo root. The study and tests can run headless. Reserve the
graphics device for the live benchmark and run the two films separately.

~~~powershell
node tools/dev/boss3d.mjs check
node tools/tests/run_unit.mjs --select=test_servo_gear,test_servo_grip,test_servo_reach,test_studio_boss,test_boss3d,test_delivery_duel,test_delivery_timing,test_duel_brain,test_duel_drill
node tools/dev/boss3d.mjs study
node tools/dev/boss3d.mjs review
node tools/dev/boss3d.mjs training
node tools/dev/boss3d.mjs bench
node tools/dev/boss3d.mjs film servo express
node tools/dev/boss3d.mjs film kiln express
~~~

Compare `build/boss3d/review/index.html` with `build/boss3d/training/index.html`.
Check both `runs.json` files for matching step numbers, HP, returns and keys
across every boss and style. Watch the attack before looking at a highlighted
frame. Confirm that a player can identify it before lock, read the escape
direction, see the contact and still see the suit when circling. Check the
body at a wide angle, the leading tool during a reversal and the nearest arm
during a flank punish. Use `build/boss3d/intervals.json` for the live pacing
report. At 60 fps the budget is 16.67 ms per rendered frame. The movie writer
sets the simulation rate explicitly, so the resulting MP4 cannot establish
that the machine sustains 60 fps.
