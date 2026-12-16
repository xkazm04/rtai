# Designing a boss Rivet can outsmart

Start with one sentence a player could say after losing. **"I jumped the first crate,
then the other two landed across my escape."** That sentence gives the animator a pose,
the programmer a spatial rule and the player something specific to try next time.

This is the design guide for the [developer workshop](boss3d.md). It covers the live 3D
experiment. The [2D brain](brain.md) and [combat feel notes](feel.md) remain the starting
point for the city. [Campaign modes](campaign_modes.md) describes the proposed handoff.

## Three lessons applied here

1. **Test a skill, then change its use.** Pick one familiar action from the preceding
   level and one assumption to challenge. The safe overhead catch teaches timing. The
   first lone parcel rewards it. A three-parcel dispatch asks for a route through space
   instead. Use [Itay Keren's Boss Up talk](https://gdcvault.com/play/1024921/Boss-Up-Boss-Battle-Design)
   to review which part of the level the finale should test.
2. **Prototype the motion first.** Play the anticipation and follow-through in the real
   camera before detailing a model. Check both opponents can regain the initiative.
   [Denny Yeh's account of prototyping a boss at Santa Monica Studio](https://blog.playstation.com/2018/08/16/fighting-a-god-behind-the-scenes-of-god-of-wars-first-boss-battle/)
   describes exploratory animation and the problem of a vulnerable opponent that never
   gets to act. Here a normal strike can recoil the shell while the attack continues.
   Filling strain earns a real interruption.
3. **Choose by context.** Give each available move a score for the situation. Inspect the
   competing reasons and change one variable at a time. See David Graham's
   [Introduction to Utility Theory](https://www.gameaipro.com/GameAIPro/GameAIPro_Chapter09_An_Introduction_to_Utility_Theory.pdf).
   In RTAI, deterministic scores and a visible commitment let a player bait a response
   and then change direction.

## Animate the decision

Block the wind-up as a motion a player can describe with the sound off.
Pick a body part that commits to the target, another that carries the weight,
and a release that passes through the actual damage volume. At lock, stop
steering the committed part. A dodge after that instant must be able to work.
Recover through the planted foot. A stagger must visibly interrupt the strike.

Test from both sides with a moving player, then check the silhouette against
the HUD, a close camera and each style. Watch the victim through contact.
A parcel that masks the entire dodge, a lamp that hides the wrist, or a heel
that slides through the wind-up can each make a fair attack feel arbitrary.
Keep the training overlay off for these reviews. Switch it on for alignment.

## Two different jobs

Servo sorts freight. It needs room to place cargo, drifts away from a flurry and
eventually comes in for a low pass when denied one. Kiln is an industrial press.
It wants Rivet between the tools. It steps closer after a miss and exposes its side
when it vents. An artist should be able to identify either machine from a silent
silhouette of its wind-up.

| Move | What to see before release | Player decision and reward | Lock before release | Contact ticks from release |
| --- | --- | --- | ---: | --- |
| Servo · drop | One loaded courier leaves the rack and pitches into the drop | Guard on arrival to return it, or walk out after lock | 30 | 0 |
| Servo · sort | Wings spread and three couriers separate, dip and release in succession | Leave the line or dodge through a landing. A guard cannot return these | 38 | 0, 20, 40 |
| Servo · sweep | One disc flattens as the opposite arm lifts and the far foot braces | Jump for an airborne hit or leave the arc | 34 | 0–30 |
| Kiln · pulse | Both tools lift together, then stamp | Jump the moving front or dodge inward. Distance changes the timing | 30 | 0–74 |
| Kiln · rush | Pistons pull back into an uneven crouch, boosters ignite | Sidestep or counter when the body arrives | 30 | 0–18 |
| Kiln · clamp | Shoulders open wide and the presses reach around Rivet | Back out before closure or dodge through one press | 34 | 0–16 |
| Kiln · vent | Feet set, iris opens and the vents flare | Leave the lane. Strike either side during the jet for bonus damage. Staying in the jet after a dodge still hurts | 40 | 0–38 |

All times are 60 Hz simulation ticks. Hit-stop freezes those clocks. A dodge that
actually intersects danger in its first six ticks grants 16 charge and a 52-tick
window for one stronger strike. That strike adds 31 damage and applies 26 strain.
The vent flank uses the same reward. They cannot stack on one hit. Keep the 2D
opener harmless on a miss. Keep the opening counter, movement, charge and stagger
consistent across opponents.

## How the decision works

- [Observe](../../project/dev/boss3d/duel_brain_3d.gd) the last completed pose.
  Sample displacement every nine ticks. Smooth signed lateral pace, cap dash velocity
  and decay evidence of close swings, guard starts and jumps. A swing is visible even
  if it misses. The chooser never sees the next input, an input queue or a pilot flag.
- [Select](../../project/data/tables/boss3d.json) once after recovery or stagger. Only
  the first entry in phase one is scripted. Each phase lists eligible moves once.
  Blend inside and outside weights over 3–9 m. Add the configured response to pressure,
  orbit, guarding, escape or jumping. Skip the current move if alternatives exist,
  discount the previous one and favour moves left unused. Penalise a short swing at
  long range. Ties follow table order. The short reason shown in the viewer describes
  a signal on the winning move. It does not show all the competing weights.
- [Commit](../../project/dev/boss3d/duel_state_3d.gd) to a type, sweep direction and
  parcel layout. At distance, a straight retreat can put the drops along the path.
  An orbit draws them across it. At the rim the entire formation moves inward to
  preserve the 3.42 m spacing between drops. Each move's lead is measured in ticks and bounded
  by 2.35 m, 52% of the current gap and the arena edge. Aim follows until the lock cue.
  Reverse after lock and the machine can miss. No hidden turn, speed-up or new target.
- [Resolve](../../project/dev/boss3d/duel_threat_3d.gd) using the same integer poses as
  the forecast. [World marks](../../project/dev/boss3d/duel_pattern_3d.gd) drive the
  [optional floor warning](../../project/dev/boss3d/duel_warning_3d.gd), the tracking hands,
  rotor and packages. A stagger cancels remaining contacts. The body rests for 23 ticks
  after danger before it can reposition, if recovery lasts that long. The pulse stays
  centred throughout. Rivet can use this window to close distance.
- **Phase two** starts at 50% hull for Servo and 55% for Kiln. Both stagger and shorten
  future wind-ups and recoveries. Both currently retain their move sets. A future
  phase can change available moves or the task itself. Preserve enough time to read
  the lock and keep at least one escape route.

## Inspect the evidence

Run from the root with Godot and the native components installed.

```powershell
node tools/dev/boss3d.mjs review
node tools/dev/boss3d.mjs film servo express
node tools/dev/boss3d.mjs film kiln night
node tools/dev/boss3d.mjs study
```

Only `study` is needed for the AI view. Open **`build/boss3d/index.html` → AI replay**.
Select an input pattern, then an attack below the diagram. Scrub across lock.
The game records XZ positions in centimetres every three steps and on cues. Mint
shows Rivet, gold shows the boss and orange shows remaining danger. The pulse has a
wind-up marker before it travels. The diagram is a diagnostic trace, independent of
the optional rendered captures. Use `study.json` for the tell times, reasons and events.
Rerun the captures after changing art or timing. Matching finish frames alone cannot
verify the provenance of an old movie.

**Baseline on this pair.** Compare the first five tells, including the opener.
Non-pilot runs use one input policy from the reveal until defeat or step 1,800.
The pilot plays through both phases. Every policy used to receive the same five moves
on each boss at `49ba465dd`. Servo always gave drop, rush, pulse, drop, pulse. Kiln
gave pulse, rush, rush, pulse, pulse. The new logs give the following results.

| Rivet policy | Servo | Kiln |
| --- | --- | --- |
| Still | drop · sort · drop · sweep · sort | pulse · rush · clamp · pulse · vent |
| Close in | drop · sort · sweep · drop · sort | pulse · clamp · pulse · vent · clamp |
| Same approach, hold strike | drop · sweep · sort · sweep · drop | pulse · clamp · pulse · clamp · vent |
| Circle | drop · sort · drop · sort · sweep | pulse · vent · rush · vent · pulse |
| Retreat | drop · sort · drop · sort · sweep | pulse · rush · clamp · vent · rush |
| Pilot | drop · sort · sweep · drop · sweep | pulse · vent · clamp · pulse · clamp |

That is five distinct opening sequences for Servo and six for Kiln. No adjacent repeats
occurred in the twelve runs. Both pilots finished with 100 HP, at steps 2,480 and 2,199.
The pilot reads the same forecasts as the HUD with exact timing. It is a regression
test. Human difficulty, enjoyment and accessibility still require playtests. Servo's
hull also fell from 3,700 to 3,310 to keep duration near the earlier take. Survival
time alone cannot isolate the effect of the AI. Circling still survives both 30-second
samples without damaging either boss. Test whether that gives a useful breather.

### Frame pacing reference

On 2026-12-16 at `5aeeee5ae`, two consecutive benchmark passes on this machine
covered all eight boss and style combinations. Run `node tools/dev/boss3d.mjs bench`
with encoding and tests stopped. Godot 4.7.2 used D3D12 Forward+ on an NVIDIA RTX
Spark N1X at 1280×800 with a 60 fps cap. The window starts at the first 3D tell
and ends on victory. Each pass sampled 16,196 rendered intervals.

| Pass | Mean fps across pairings | 95th percentile across pairings | Intervals ≥25 ms | Longest |
| --- | --- | --- | --- | --- |
| First | 59.968–60.006 | 18.59–20.35 ms | 2 Kiln Night Dispatch, 2 Kiln Express Blue | 40.65 ms |
| Repeat | 60.000–60.011 | 18.40–20.26 ms | 1 Servo Night Dispatch | 25.19 ms |

Over all 32,392 intervals the median is close to the cap, the 95th percentile is
19.70 ms and the 99th is 21.04 ms. The same slow moments did not recur. Keep both
passes when comparing an effect change. Record the opening separately and check
other hardware before using these figures as a performance target.

## Design the next opponent

Before scaffolding, write down the following in the encounter brief.

| Question | Example for a proposed harbour tug |
| --- | --- |
| What did Rivet learn just before this encounter? | Route moving barges into marked berths |
| What does the machine want? | Keep the last ferry from reaching the slip |
| What new decision changes the arena? | Invite the tug to tow an empty pontoon, then detach it to create a bridge |
| What can a player read without the HUD? | Winch winds up, cable slack disappears, bollard leans, hull heels over |
| How can Rivet mislead it? | Move away after the cable goes taut. The chosen bollard stays fixed |
| What changes in phase two? | The ferry starts moving. Choose which mooring to save |
| What is the opening after a mistake? | A fouled drum turns the tug broadside for a boarding strike |

Block this out in [Express Blue](styles/express_blue.md). If a rename and a colour swap
can produce the whole encounter, revise the objective, the response or the spatial
rule. A new rig needs anticipation, contact, recovery, interruption and defeat poses.
Use [Servo's movement](../../project/dev/servo3d/delivery_motion.gd),
[its courier choreography](../../project/dev/servo3d/delivery_sort.gd)
and [Kiln's pressure poses](../../project/dev/boss3d/examples/kiln_pressure.gd) as
examples of sampling a common clock through different joints.

**Review with a player.** Try a blind run, one with the prompts covered and a third
after explaining the intended counter. Ask them to predict the next dangerous space,
name what caught them, then deliberately bait a miss. Check input reversal at lock,
a wall, a missed counter, a long string of strikes, both camera sides and a controller.
Record what was illegible before increasing damage. Compare all four styles and run the
[full pacing check](boss3d.md#check-frame-pacing). Keep a take where the player loses
as well as the pilot victory. Add a [focused test](../../project/tests/unit/test_duel_brain.gd)
for each new reaction and for the counterplay that must still work.
