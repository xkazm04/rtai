## Design note

**00:19–00:54 CET, 12 Dec.** On 4b54d4c75 I can see Torque attack. I can't see whether
to parry him. Look at humanduel seed 1 at movie frames 847 and 905. Same profile, right arm
drawn behind him in both. The first is a cross that defeats a parry, the second is a jab a
parry turns. Facing down at frames 648 and 709 Rivet hides the centre of both bodies. The
outside edges of the silhouette and especially the high hand are what survive.

Three choices I considered.

* Cue by sparks alone. Cheap but the player already has a bright blade arc to ignore, and
  the owner's test is whether the body does the work.
* Cut the hand out of each facing and move it. The near forearm overlaps the chest in
  the tucked cell. Moving it would leave either a second arm or a hole.
* **Pose from the sole up.** Use the four existing attack drawings, the turn between
  facings, and load the weight onto a different leg or shoulder early. Pull in for a jab,
  throw the rear shoulder out for a cross, twist before a whirl. Keep the outside contour
  readable even on a hit. Spend the rest of the tell on tension, then show the release
  at the actual lock and a visible recovery. Try a small glint on the moving part once
  the black silhouettes alone separate. No more time on the clock.

First measure the body in isolation. For each of eight facings at the same ground point
compare all 36 attack pairs at tick 9 by the fraction of the union of their opaque pixels
belonging to just one silhouette. No colour, dust, gait, hit flash, camera translation or
glints. Track the worst pair too. Also check the film at play scale. Different masks don't
prove that anyone can name them. The bots read state, never pixels.

### Baseline

One governed job, seeds 1–3, duel kit, stance, brain on, auto zones off. All 15 runs clean
of script errors. Used the common command's 14,400 frames. Last night's 160 s cut differs.
All three huggers still lose at 160 s and win late at 169.3–182.3 s. Leave the ward alone for
now. The duel mean was 61.6 s, humanduel 81.1 s with five deaths. Evidence in
evidence/bosses/n38-base-torque.json. Film at 48 px/m with the ordinary boss camera,
humanduel 1, 6,000 frames. All nine rows appeared.

* 54/54 tells on attack row 0 at tick 9, so at fixed facing and gait every pair ties.
  1,613/1,690 adjacent wind-up steps (95.4%) kept the same sheet and row. That's cell
  reuse, not a measure of whole body motion. 124/1,744 wind-up and 50/113 held ticks
  show hit cells, including 19 of the 20 ticks in the first hold. The proxy keeps the
  previous hurt tick, which can still be live when a tell starts.
* IDLE, inside 3.4 m, position exactly unchanged from previous tick on 75/5,232 ticks
  before defeat (includes earned openings). Idle by itself is a bad proxy for feet.
* The half-time drawing change in TorqueCard is unrelated to lock. Brain and his own
  read opener both lock led rows immediately. The spin's travel starts then too.
  Check the real target contract separately before changing any aim. The hero already
  gets punished for missing a read. No hp, damage or tell-duration changes.

## C1 • 00:19–01:08 • Read the high hand

Set the pose by tick 7 around planted feet. A tucked, high jab and the wide, low cross make
different outside contours over Rivet's head. Loaded in the same gameplay card that the game
uses, all 288 tick-9 comparisons on the unmodified game gave 0.0000. Now the mean is 0.6836,
minimum 0.3323 (burst/wall-kick looking right). The brain-off control still gives 0.0000.
Masks use raw sheet alpha >= 0.5 inverse sampled through the card transform on a 32 px/m grid.
Threshold 0.25 for each pair. The two 6,000-frame base probes with zones off/on were identical.

In the 1,450-frame repeat, the hand reaching well out behind him at frames 648 and 847
reads against the lot while the jab at 709 and 905 is compact even in overlap. The spin
already winds backwards by frame 1051. Hit cells cover zero of 441 wind-up ticks. The cost
is visible too. The crouch keeps loading, but he stays in one drawing through every tell
in this excerpt. There is still no clear release beat. Next, put the load on the real
tracking clock and carry it through recovery. No sim edit in C1.

01:26. Changed units 60/60. The first lint flagged a six-line excess over the soft
cap. Moved the old attack-row selection to TorquePose and repeated both checks. 60/60
and all 22 lint checks green. Earlier test caught a reserved _set method name, now
_load_weight. Zone on/off films saved as before_on.mp4 and before_off.mp4.

## C2 • 01:35 • Plant, then let go

C1 at the 160 s cap, seeds 1–2, had 2/2 human wins and no hug or kite wins. Frames 847,
856 and 868 held the cross out behind him until suddenly it was over. BossSpec's global
aim_lock_at_windup also overrides aim_lock_s for rows without a lead. Use the authored
row timings on Torque's own duel instance, chase the runner only up to the plant,
then move the body without moving the target. Leave telegraph lengths intact.

01:57. C2a tried 12 ticks of lock for the hands, 18 for punch and spin, 15 for lunge
and burst, 28 for wall. 80 Torque tests passed. Human seeds 1–2 went from 2 wins in 84 s
and 4 deaths to only one in 123.6 s, 6 deaths. Seed 1 landed 25 parries yet still timed
out on 2% hp. In the film frames 491–542 the punch now follows the step (−2° to 18°)
and lands where it used to miss. Later it plays out over a respawn, clearly a whiff.
The hand compresses and releases but the charge spark sits BELOW his actual hand.
Rejected the late plant. C2b gives the two quick hands 17 ticks of fixed aim, giving the
player an extra five ticks to act. Unchanged tell lengths.

02:37. Kept C2b. Human 3/3, 89.5 s, 241 taken, five deaths, duel 3/3 in 70 s.
Hug and kite both 0/3 at 160 s. Tests 2,266/2,266 changed, lint 22/22, scenarios
44/44 changed. The seed 1 movie shows the rear hand at 845, a sharp dip at the plant
(848), extension at 864 and an open arm low on recovery. I can pick the cross out
earlier than at base. The timing cue is still quiet in hit flash.

Important finding in that 117 s seed. At frames 2274–4829 the boss's chest is hidden
behind the black pit wall. Rivet respawned on the other side. There are nine one-tick
reels, even on parries at under 3 m, and the middle stance break spends 119 ticks out of
reach. Check the fight at the wall before attributing this to the defence economy.
Shared edits only to BossMoves (default track_windup calls BossTurn.track) and BossFight
(one call to that method while unlocked). No edited digest. Next, fix this blind fight.

## C3 • 02:40 • Can he find daylight?

Verified the wall in the arena station. The pit wall runs from x=5 to 19 across y=7.
At y=6.1 Rivet is off the bot's inner floor and its last movement rule replaces the
detour with a run straight at the centre, x=15. Torque is clamped inside the pit.
His close picker still starts attacks, the cones can hit through the wall, and LOS
loss cuts a reel. This isn't a reason to lengthen the breath. Try his own feet first,
breaking wide for sight or a wall-kick. Keep the bot, respawn and arena untouched.

03:27. Resumed in C3 at b58b229b9 with the working changes, two before films and
the C3a/b evidence in this slot. C3a's forced skirt and kick put Torque along or
behind the north wall for 1,465 ticks of the 3,735 sampled. Dropped. C3b pulls a
blind or out-of-range cone or line on the last tracking step. No refund, no new
aim after the lock. Cover also stops contact. In humanduel 1 the split across the
north wall fell from 3,350 to 713 ticks (proxy x of Rivet 5–19, y < 6.8 and boss
y > 7.2). Eight pulls. C2b to C3b at 160 s, same seeds 1–3, human 3/3 in both,
89.5 to 80.5 s, deaths 5 to 4, hug and kite still 0/3.

The C3b film shows the black band still covering him. The C3c probe survived
without its movie. Repeated as stills at the same seed. At tick 2062 I see his
pack, knees and both forearms on the near side. At 2289 he looks like he is
standing on the wall as he goes over. A real problem remains when BOTH are
behind it and their legs are hidden. The new depth check only applies when
Rivet is on the other side. Left the shared arena and the bot alone.

03:46. Changed units 2,270 passed. Lint subprocesses exited with 3221225794 during
the interruption, then 22/22 passed on retry. Changed scenarios 44/44 green.
Next fix the heavy charge at his feet and find a crisp commit cue on the arm.

## C4 • 03:47 • Catch the light at the plant

C3 film, humanduel 1, 5,400 frames. At 848 and 906 I can see the shapes of the
two attacks, but not the instant the aim stops tracking. The heavy glow floats
at his elbow at 2445 and down in his knee at 2467. The landing still draws a
ring at 2476. TorqueStrikeFx adds 20 px of aim to an estimated shoulder height.
Instead, find the actual metal tip on the 20 drawings. Catch a thin steel spark
there when the aim fixes. Use a split vermilion spark for blows no parry turns.
Stop drawing ground shapes with the zones hidden.

04:36. Human seeds 1–2 at the 160 s cap 2/2 (78.2, 78.9 s), duel 2/2, hug,
orbit and kite all 0/2. Render-only work. The first test caught my assumed
384 px sockets. The real cells measure 380 × 256. All 20 now hit metal,
including the cuff in the tuck. C4a's parallel sparks looked like a hash and
his heated tool showed through Rivet's face. Replaced with tapered points,
a shorter glow and a flash from the exposed valve when he tucks. Only the
instant of commitment draws over Rivet.

C4b, human 1 at 48 px/m. At 848 I read the forked vermilion off the far
arm. At 909 the single glint stays by his elbow, away from Rivet. The same
glint at 86 on kite 1 reads even at 32 px/m, though its outline can be lost
against the gun flashes. The two 3,060-frame clips match each other and the
start of the before probe (2,802 sim samples). Off removes the zone, whirl,
landing shock, cracks and steam rings. Found one last thin circle of dust at
2476 and gated it too. Combat values unchanged. Changed units 2,274 passed,
lint 22/22. No sim or digest edits.

04:42. Re-shot 5,400 frames. At 2476 and 2480 only grit and contact shadow
remain at his feet. The hold before the next punch at 4456 still looks
like he is loading a jab. Next separate that pause from the wind-ups.

## C5 • 04:43 • The held breath

All 112 delayed ticks across five holds in C4 use the tuck. In the film he
hops for 37 of them, but the arm has the same outline as the quick parryable
hand. By frame 4456 I expect a jab. Instead he winds up a heavy. Keep his
feet, rolls and duration exactly as they are. Try an unmistakable low brace
and let him rise in the last six ticks before he may choose his next blow.

05:21. In seeds 4–5 human finished in 56.9 and 76.9 s, one death. Hug and
turtle both 0/2 at 160 s. No sim edit. Before touching the pose I added a
72-pair hold vs attack comparison, using the C1 sampler. C4 minimum was
0.2342 vs a jab facing right. Low brace 0.2939 vs lunge. At frames 4150–4160
he has already put out his arm and looks about to rush. Rejected. Held
high guard instead, minimum 0.2853 vs wall-kick. Four ticks up and six ticks
down. At 3374 and 4443 you can see his chest above Rivet even behind a wall,
then he folds into the actual attack. I prefer it despite the smaller number.
Changed units 2,277 passed, lint 22/22. All five holds still play.

Next investigate a suspicious 67.7 picks/min on turtle 4–5. There are 172
wind-ups against 24 completed phrases in seed 4, far too many for a boss
who fights in twos and threes. Check for repeated pulls before judging it.

## C6 • 05:21 • Stop rehearsing punches at a wall

Turtle 4, 6,000 frames. He gets the bot down, then at 3598, 3629, 3680,
3711 he starts four different blows in under two seconds and abandons
all four. A total of 50 pulls, 41 commits. This teaches the player not
to trust the body. Sight is checked at the plant but neither the opener,
chain nor reaction checks it at selection. Try holding the rows that
require sight for just the blind tick. Keep his existing walk and the
wall-kick that actually jumps cover. No change to the bot.

05:47. The first C6a batch printed results even though a Variant passed
to maxi had stopped the script compiling. Discarded and reran after fixing
the type. 18 focused tests green and no SCRIPT ERROR in those four reruns.
In turtle 4's first 6,000 frames, pulled tells 50 → 16, committed 41 → 51,
commits across the north wall 10 → 0. I see a chase and a fresh fight in
front of the car at frames 3456–3900. At frame 4140 both are outside again.
There are still 1,719 ticks behind the wall vs 36 before. Confirm the
human film and watch for long standoffs before keeping this.

06:07. C6a human 1 kept moving (32.8 m after the first death) but you lose
his arms behind the wall at 2554. 2,850 ticks at that edge. Three human
wins but kite 3 gets a 146.6 s idle stretch. Reject. C6b tries suppressing
only the stationary cones and lines that would be pulled if he stays blind.

06:34. C6b unblocked the kiter but turtle 4 made him spin 45 times
in 73 starts. Human 1 went from 78.2 to 131.7 s. C6c restricted the
selection rule to 6 m, leaving the wall-kick available and letting his
existing detour work on a close Rivet hidden by cover. 23 focused tests
passed. The kiter's longest idle fell to 2.4 s but turtle still produced
117.9 s. Rejected all three. Returned the five experiment paths to C5.
Keep checking at the plant. Chasing a bot that will not walk around
a respawn wall is the wrong problem for his animation. Revisit with
the core lane's spawn fix. No changes to the bot or arena.

06:54. Restored code, then changed units 2,277 passed, lint 22/22,
changed scenarios 44/44. The next visual problem is his recoveries.
In the C5 seed 1 fight the hit drawing hides most of a long parry opening.
Check how many ticks of follow-through actually survive contact.

## C7 • 06:54 • See the opening through the hit

The worst part of the zones-off read is now seeing when it is safe to
press. Frames 255, 276 and 783 of C5 seed 1 look like the start of
another strike. They are a parry opening. The cast's 0.20 s hurt pose
wins over the open arm on 526/972 recovery ticks and 348/576 reel ticks.
Keep the shove, skid, hit flash and the head stars. Try rocking him away
from the actual blow for six ticks without swapping the drawing. Let him
straighten before the opening closes. Leave all combat values alone.

07:24. C7a vs C5 seed 1 at 48 px/m. At 255 and 276 the weight rocks
under the pack and his head hangs. At 783 the blow still pushes him
sideways, but his lowered hand no longer points up into another hit.
Hit cells during recovery 526 → 7 (all seven in a feint, no opening)
and during the reel 348 → 0. All 4,959 probe rows agree outside the
card data. Focused units 19 passed. No change to damage or defence timers.

Ran the five-bot 14,400-frame comparison on the final combat code
before this visual change. All 15 runs clean. The human bot averaged
80.5 s with four deaths. All three of the huggers won eventually, from
170.8 to 173.9 s. The n37 cutoff result stands without a shove.

07:38. The complete 5,400-frame on/off pair has identical probe hashes.
Changed units 2,280 green and lint 22/22. Kept the recoil. Wrote the three
kick poses I would want next into ART-BRIEF.md. The spin makes a clear
turn now but his extended tool still does the work of a shin. Next check
the alternate camera and the rare burst, missed by the human film.

## C8 • 07:39 • Read the other camera

With final combat numbers and the two human cuts in hand, checked kite 3
and top-down human 1. The rare burst opens kite 3. I see the level barrel
by frame 84, a forked spark at 89 and live rivets at 109. Top-down frame
845 against 903 is much worse. He is a black triangle on both. The rig
has a single strike clip, even on a feint or pull. Pose its existing arm
joints by the fight clock and put the flash on the joint. Keep the 55°
card path and the brain-off rig untouched.

08:00. Top camera, human 1, same 1,100 frames. At 845 the cross
reaches back past the pack. At 903 the jab still has both hands in front.
The heavy loads both hands behind him at 495. I can lose the near hand
in the black of the pack, but the outer arm and flash survive. The
before and after probe hashes match. Both takes logged the same shutdown
warnings (one CanvasItem RID, 1,012 instances, 192 resources, allocator).
17 focused tests after using a tolerance on the interpolated points,
2,283 changed units and lint 22/22 green. No gameplay change.

Look next at the moment the spin stops. The drawing turns one and a
half times then resets to the movement heading in one tick.

## C9 • 08:02 • Stop the spin on the right foot

At frames 134–135 and 1102–1103 in human 1 the barrel jumps the
width of the body and seems to hit toward Rivet again. Reading the
eight facings on consecutive frames at the end of each spin gives
four 180° and four 135° reversals, plus twelve of twelve on kite 3.
TorqueCard draws 1.5 turns while live then snaps back to face forward.
Try braking through one full turn. Keep the first angular speed,
stop on the recovery heading and lower the arm. Don't keep whirling
through the opening, which would look like another live attack.

08:53. Kept the turn. At 134–135 and 1102–1103 the arm now drops on
the same side of his body. In the eight filmed spins, the drawing steps
forward one octant once, stays on heading seven times and never reverses.
The last few ticks are slower but his arm stays out until the low drawing
takes over. The zones-on sweep now follows the same clock. All 4,959 probe
rows agree with C7 apart from the card. The 5,400-frame on and off probes
match each other byte for byte. Saved both, the normal-speed comparison,
stills and frames.json to the x-tells masters.

Additional seeds 6–7, human 2/2 (one death), orbit, hug and kite all 0/2
at 160 s. 28 selected tests then 2,284 changed passed. Lint caught a
201-line test. Removed a redundant local and check. All 22 lint checks
passed. Retest the short hand distinction at ordinary play scale before
the close. The wall jump still looks like a hand strike on landing.

## C10 • 08:55 • What is left when Rivet covers him?

Human 1 at 32 px/m. At 903 Rivet covers almost all of the jab. The
outside edge of the pack and absence of the long arm still sell it vs
845. The 150 ms measure uses an unobstructed drawing. Stress it by
hiding a body-width strip down the centre at tick 7, when the shoulders
should already be set. Check the same eight headings and all nine moves.
Keep the actual footage beside the number. A straight strip can only
approximate overlap. Do not spend a flash to solve a problem the body
has already solved.

09:02. New check in test_torque_silhouette. Remove the centre 38 px
and compare the remaining edges. At tick 7 all 288 pairs cleared 0.25,
mean 0.7576, minimum 0.3573 (burst vs wall-kick facing right). The
legacy control stays at zero. Do not compare this score directly with
the full mask. Hiding the centre shrinks the denominator. The 32 px/m
film agrees for the hands. Compare 648/709 and 845/903 in scale.png.
No additional glint. The jab at 903 is easiest to read by the absence
of a long arm. Focused 14/14, changed 2,285 passed, lint 22/22. All
eleven entries in the keeper list opened with ffprobe. The side-by-side
is 1,050 frames at normal speed. Next check the time from the read to
the plant across the real film, especially the heavy and the pulls.

## C11 • 09:03 • Which beat do I act on?

Against the 32 px/m human 2 the white glint can look like the instant to
parry. It comes much too early. Check plant vs release in actual film
frames and give a player one exercise for separating them. Preserve the
earlier glint because it tells a player stepping out when to move.

09:12. Same humanduel 1 before and after, frames 174–196, 490–542
and the second cross. The base shows the draw-back on all three.
Now I see the jab and punch tuck at very different heights. In human
2, 3,000 frames at 32 px/m, the cream jab glint overlaps the blade
at 177 and the heavy catches through the same arc at 920. The forward
drive is clearer on the punch than on the jab seen from behind. Show
the two timings together in the boss notes. The step is safe to start
at lock, the close parry belongs to the last seven ticks.

Read each complete wind-up in sim samples, skipping hit stop, from
the authored plant to the last wind-up tick. Human 1 had 40 complete,
eight pulled to idle at the plant and two interrupted by a stance break.
27 complete in the second human clip and 33 in kite 3. No late change
of heading in those 100. No gameplay or rendering change this cycle.
2,285 changed units passed, lint 22/22. All twelve files including the
new timing.png opened with ffprobe. Next close with the full suites.

## Close • 09:15–09:43

All cycle work committed before the cutoff. The final film check found
37/40 completed tells in human 1 turning more than one degree by the
plant, up from 3/53 over the same initial part of each attack at base.
Still zero late turns in the three clips. A player needs to see this in
motion. The mask check alone cannot show where the aim stopped.

Full lint 22/22. Full units once with automatic rerun disabled, 6,550
passed, three failed and two skipped. All 99 Torque tests passed. The
three failures are the known old DLL cases in test_city_cop_fire and
test_city_police_run. No native changes. Full scenarios 71/71, no digest
edits. The governed runners all exited. Saved the final results, keeper
index and remaining issues in REPORT.md.
