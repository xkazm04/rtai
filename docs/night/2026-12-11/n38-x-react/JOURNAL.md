## Design note

00:19–00:51 Prague, 12 December. Zones off, base 4b54d4c75. King seeds 1–3 took
7.7 / 65.5 / 66.8 ticks from action to pick against humanduel / kite / orbit. The
existing meter calls 41 / 33 / 40 percent of those fights idle even if he walks.
In the Kronk kite film (seed 1) the worst moment was the opening. He threw the
scrap looking away, then kept the same pose as Rivet ran across him. The probe
holds his facing at −125 degrees from tick 49 to 199. His centre stays at
(102, −15) through the hurl, pull and sweep, even as the sweep loses Rivet.

The picker runs every free tick. Led attacks freeze at pick, often while the
body is still turning. Special placements also write their own locks. IDLE is
usually mobile already. RECOVER can cost another second standing still.

I considered shortening gaps, snapping straight onto Rivet, and separating
commitment from attention. Short gaps eat punish time. Snapping hides the turn
and makes a flank cheap to defeat. I chose the third. Keep the attack clock and
the reward window. Turn at a bounded speed during preparation, show a definite
plant, and keep the hit geometry fixed after it. If the blow cannot reach even
at that plant, let the body check the swing and step after Rivet. On cooldown
use a slow closing or lateral step with an extra reaction to a hand or foot
start. Preserve each boss's own locomotion and any forced vulnerability.

### Cycle 1 — measure and turn

Build a read-only meter that sees the difference between a missed commitment
and a late dodge. First test the turn and plant on the hurl above.

01:46. The root cause was stronger than the lead rule. BossSpec sets lock equal
to windup for every row when aim_lock_at_windup is true, as it is here. On the
three-seed Kronk baseline every observed lock occurred by tick 1. He stood still
for 81.7 / 72.9 / 85.6 percent of live in-band waits (humanduel / kite / orbit).
At 18 ticks to impact the zone already missed on 17.9 / 35.0 / 41.0 percent of
direct activations. Bot measurements use the real ArenaSession without the
renderer, stopping at defeat. Checked all nine King runs against numbers.mjs.
The only summary discrepancy is an expired instant reaction after defeat.

Kept the turn. On the same seed the hurl starts at 49, turns through −164 by
60 and plants at +178 rather than freezing at −125. At 120 the junk crosses
Rivet's lane and you see the side of the crane and its lit face. He still
stands for the next recovery. Keep the 0.30 s commitment as a starting point.
The test caught a timing assumption in the test itself (Kronk applies his
duel timings in step one). Corrected it to check the live countdown.

2,250 changed tests and 44 changed scenarios passed. The two Node meter tests
passed. Initial lint flagged the new dev folder. Renamed it boss_attention
and recorded the 168-line standalone probe in the debt ledger. No baseline edit.
Full lint rerun passed all 22 checks. Next, stop a tell if the plant cannot
cover Rivet and measure the cost in cancelled attacks.

### Cycle 2 — check a lost swing

02:01. King with the turn alone (seeds 1–2) still loses 11 of 101 kite and 12 of
108 orbit activations before the plant. In the phase 2 kite film he winds up
royal_charge at 21.9 m, locks at 18 m, spends 54 ticks driving a 13 m attack
and slides to a stop looking at Rivet across the street. Check the actual
swept reach, then pull the blow before it can fire if the target has escaped.
No follow, hit, parry or magnet stuck in the ground for the aborted swing.

02:52. Kept CHECK (15–27 ticks, by boss). Its first third pulls the foot across,
then the body steps in. King's first charge stops at tick 103 and he offers a
coin toss at 157 instead. The visible scuff and change of direction are there
but starting a charge this far out is still wasteful. Keep the deliberate
Servo vault over a reachable player. Unit 2,254, scenarios 44, lint 22 green.

King (same two seeds) pre-plant losses that whiffed fell to zero in all three
styles. The kite still avoided 48/93 active blows. 14 checks against kite and
8 against orbit. Torque's two orbit runs checked 60 with 195 activations.
No observed post-plant drift on King, Torque or Krump. A bad result on Krump
humanduel seed 1 was more urgent. HP stuck at .27 after ejection, 11,903 ticks
of calm through the cap. Investigate with a take before writing the movement.
No assumption yet that this is a regression.

### Cycle 3 — make pursuit spend the distance

03:04. Reproduced the Krump freeze on film. At 2610 and 2850 the pilot stands
at (13.7,18.4), Rivet at (5.5,13.9) on the far side of the empty suit. The
script falls back to the middle after 60 blind ticks and then waits. With
tracking off both seed 1 and 2 finished (longest calm 113 and 111 ticks).
New movement must be able to escape an on-floor standoff. Let authored steps
run first, route around a blocker after a sustained loss of sight, cut across a
moving runner, and refuse a direct pick that cannot even reach his current band.

03:54. Kept the cut and pick filter. In the new seed 1 take both are already
on the same side of the wreck at 2490. The sabre is back in play by 2515.
Earlier movement changed the ejection site. The blocked path itself is covered
by a separate static-target unit test. Seed 1 now finishes at 3344 with a longest
calm of 114. Across the two Krump seeds, orbit / kite returns inside six metres
within three seconds rose 32 / 41 → 42 / 61 percent. Still a cost. Empty kite
activations rose 4.9 → 11.2 percent even with zero misses at the plant.
Changed unit 2260, lint 22, scenarios 44 passed. Next tackle the dead feet
in recovery (Krump kite 96.6 percent still) while leaving punish time intact.

### Cycle 4 — keep the feet alive

04:02. Kronk kite seed 1 still holds the exact same spot through three attacks,
ticks 49–456. Orbit (two seeds) shows 98.97 percent still in recovery. At 150
and 450 the feet seem posed for motion while the floor says he is bolted down.
Try spending the recovery on a slower intercept at range, and a short circular
step close in. Keep the player at the same distance when he earns a punish.
Aim the moving throne's nose and cannon via its own steering limits.

04:47. Kept the step. The hurl, pull and sweep still begin at 49, 203 and
324. Instead of standing at (102,−15) until 456 he steps to (97.9,−13.1).
At 180 the boot is down and the crane turned into Rivet's path. The sweep
catches this runner. The film encoder took the following shell line as input
and timed out. Ran it separately with stdin disabled. The repeat's probe is
byte identical, H.264 820 frames. No raw kept.

Kronk, seeds 1–2. In-band still 72 / 60 / 74 → 9 / 22 / 19 percent for
human / kite / orbit. Answered departures take 7 / 33 / 31 ticks, down from
40 / 59 / 59. Three-second return rates moved 90 / 23 / 47 → 100 / 42 / 39.
Less consistent versus orbit. Human wins both with four deaths total, orbit
neither, 13 deaths. No drift. King and Servo now spend 16–21 percent still
in these styles. Two-seed Servo human has 1 apparent lost whiff in 73 blows.
Count vaults separately to check whether the move went over or wide.
Unit 2264, lint 22, scenarios 44 green. Next make a hand or foot start
earn an immediate and visible answer even before the next pick.

### Cycle 5 — a visible answer on the action tick

04:51. In Servo's first human recovery (89–143) Rivet is swinging into him
at 120. There is ordinary movement but I cannot see an answer to that hand.
The existing instant layer queues choices for the picker. It cannot change
what we see now. Count the read edges and abrupt changes of step on free
ticks, then try a quick slip or intercept and a brief glint on the body.
Keep commitment absolute, even when the action is a roll behind the boss.

05:28. Kept the short response. Servo seeds 1–2 human, quick changes in
velocity (≥1.5 m/s on the action tick while between blows) went from 22/179
for hands and rolls to 138/173 including accepted shots. Eighty percent still
includes natural shoves. Of 324 observed hands, 168 started an actual step
then and there. Saw 428/428 kite shots on the tick, 203 steps, and 68/68
rolls (already committed, glint only). The original read missed intent shots,
so take the union with stage shots locally. No change to other consumers.
The two-seed kite went from one win to none and human still won twice,
deaths 4 → 5. All 8 previous kite pre-plant whiffs were vaults. Now 1.

Replaced the first glint. I failed to account for the actor scale (48 local px
per metre vs 32 world). At 114 it is now on the forward rotor and on the shot
at 60 two inked flecks answer from the casing. Harder to read in a parry star.
Kept small. The body itself changes direction sharply at 93 and 112 while the
next pick still waits to 144. The film runner reports resource leaks on exit
both before and after, no script error. New read-only probe counters took
dev_loc 168 → 205 in the ledger. Unit 2280, lint 22, scenarios 44 green.
Next, 4620 of Servo's 5557 in-band still kite ticks had blocked sight.

### Cycle 6 — spend a blind recovery looking for a way round

05:40. Servo kite seed 1 at 132–186, backed up to the crates under bay one.
The nose turns from −170 to −43 but the body stays at (3,15) the whole time.
Rechecked both seeds with a split. Of 4620 blind still ticks, 3183 are on
the floor, 1437 outside. The route code only runs during IDLE. Recovery
explicitly stands when blind. Keep the floor guard, take the recovery step
towards an available corner and give the player space to return otherwise.
Clamp the correction when a previous committed move ended against cover.

06:24. Kept the turn around cover. Same 132–186, Servo now walks 2.5 m
along the face of the crates and still starts the swipe at 187. In-band still
time in the three styles (two seeds) 24 / 38 / 20 → 3 / 8 / 9 percent. Kite
returns 86 → 93 percent. Human wins twice with 6 deaths total, return ticks
45 → 75 and prompt 27 → 6 percent in only 16 departures. There is still a
price to chasing a player off the floor. The distinction between hand and
machine matters here. Neither ranged bot won this pair.
Moved routing and its tests out of walk to keep file sizes down. Identical
960-frame probe before and after the split. Corrected an exact float comparison
on a crate edge. All 27 focused, 2283 changed tests, 22 lint checks and 44
scenarios passed. Next look for the worst remaining wait and whether the
human still gets a real chance to change the outcome after seeing a turn.

### Cycle 7 — keep the chase on wheels

06:35. Three King seeds with tracking. The car accounts for 722 of 855 still
ticks against human and 1842 of 2441 against orbit. Kite seed 1 at 435–483,
King watches from the same lane stripe while the gap opens 10.6 → 13.3 m.
The drive bleeds all speed through a tell, then keeps braking through recovery.
Let the existing tyres take the same slow intercept as the feet, after the skid
and only with room ahead. No brake release during a tell or an active blow.

07:04. Kept the creep. At tick 256 after the first skid the gap is 9.5 m
instead of 11. The new coin sequence starts from closer in. The volley now
recovers at 491–539 and he follows the runner about 2 m down the stripe while
the cannon turns. Three seeds still 20 / 33 / 19 → 19 / 8 / 13 percent.
Kite now finishes all three, orbit suffers nine deaths against seven.
Human wins all three, same five deaths. Still a pause with Rivet under the
bumper, so he can punish the ram. Fixed a skid test that equated wheel speed
with actual motion even while traction limited it. Unit 29 focused, 2285
changed, lint 22 and 44 changed scenarios passed. Next look across the other
four fights, in particular punish chances against the crane.

### Cycle 8 — give the heavy machine a heavier commitment

07:20. Watching the kite run, at 120 the scrap hides Rivet completely and by
360 the crane is stepping down on his lane. A better chase. But across three
orbit seeds he used to kill twice and now kills 19 times. Human still wins
three, with six deaths instead of three. Heavy attacks track until as late
as Torque's. Try a 24-tick plant on Kronk, preserving his measured turn,
lead and windup. This gives another tenth of a second to react to commitment.
Continue to sample coverage at −18 on both sides, even if a dodge after the
earlier commitment now counts against the new build.

08:05. Reverted both trials. An earlier plant let kite down him once at
238 s and orbit died 16 times. But human died the same six times and his
first response slowed in all three styles, e.g. human 5.7 → 12.5 ticks.
In the kite film Rivet took the same first hurl and then a sweep, at 63 hp
by tick 402. Tried a shorter prediction (0.12 s) with the normal commitment.
It looked much the same in the take and cost human two more deaths. Stayed
with 18 ticks and 0.23 s. This remains a hard fight for runners.

Kept the original base and the rolling build's three-seed summaries (King,
Servo and Kronk), plus the matching kite film, full King fight and Servo
example in the lane folder. Zero snapshot changes after plant. The 16 losses
on Servo all belonged to rotor_vault. Changed unit 2285, lint 22, scenarios
44 green. Next exercise the early hand reads and the other two bosses at
the same revision. Check the baseline still plays identically.

### Cycle 9 — read a runner before the kick

08:39. Torque orbit at 300, Rivet rolls away as the lunge finishes by the
yellow car. At 390 his spin is short again. Rivet travelled 2.73 m between
the plant at 356 and activation at 374. Orbit steps outside 120 of 208 direct
attacks by activation with none already outside at commitment. The spin
already subtracts its authored spacing from the leap and the shared lead is
only 0.12 s. Test 0.20 s just for Torque. Keep the same plant and spacing.
Reject if he checks more often without enough improvement, or if it hurts
human play.

08:52. Keeping 0.20 s. On the second take Torque is already past the
first lunge at 270 and steps in above the left car. His plant at 300
leaves him short again by the time the spin starts. Rivet escapes every
one of the opening attacks on both takes. The longer runs show a gain.
In orbit he opens empty 120 → 99 times out of 208, checks 48 → 41,
answers in 17.86 → 12.13 ticks and closes back to 6 m in 32.64 → 24.06.
Kite checks worsen 33 → 46 but whiffs drop 155 → 128. Human still wins
both, 5 deaths, 325 → 286 taken, with 10 whiffs instead of 6. No human
departures in the new pair. Added a moving lunge test for the 1.2 m
lead at 6 m/s and the locked aim after a reversal.

Krump also finishes both human duels (55.5 s mean and two deaths both
off and on). His empty openings rise from 1.75 to 5.36 percent against
human but fall from 74 / 77 to 8 / 9 against kite / orbit. Neither
ranged style wins on either version. Tracking costs them 24 / 26 deaths
against 12 / 11. No pre-plant losses or drift on either tracked boss.

08:56. Ten focused cases in test_boss_track, 2286 changed unit tests, all
22 lint checks and 44 changed scenarios passed. Next check the off path
against the original runs and see how much of the remaining miss rate a
runner already earned against Torque on the base.

### Cycle 10 — check the visible answer against the off path

09:07. The least convincing moment left in the new film is the opening spin.
On orbit seed 1 Torque lands the first spin at 106 and the next at 324 with
tracking off. With tracking on, Rivet escapes both and has 100 hp through
the first twelve seconds. At 270 the old Torque faces down the lane past
the rolling player. The new one is close by the left car. The two-seed
comparison puts this in context. Orbit attacks opening empty 68 → 47.6%,
reacquisition 40 → 24 ticks, 0 → 1 death. Keep the escapes after commitment.
Moving the plant to force the first hit would erase the roll.

Check that the other, smaller responses actually change the step on the
action tick. Repeated the off runs with the extended meter. Verified the
game telemetry and shared measures before comparing. The glint counter
alone could be perfect with the boss still standing there. Among free
kite cue ticks a ≥1.5 m/s change of velocity on that tick rises 1 → 47%
for King, 5 → 89% for Servo and 4 → 71% for Kronk. This counts shoves too.
Kept the comparison as evidence. No simulation edits in this pass.

09:11. Repeated all 39 off duels. Deep equality for all original game
telemetry after removing only the probe block. Also matched all eight
shared measures (still, lost whiff, empty, prompt, answer time, return
share and time, early lock). My first count assumed 23 fields for all.
Krump has 24 including boss_krump. Matched that too. Torque's off sample
was taken on the final revision. The other four came from the earlier
measurements. All 30 focused tests plus both tool tests passed.

09:14. Also matched every field including the meter on 13 tracked repeats
(the King human film seed and all three styles, seed one, for each of the
other four bosses). Ending the experiment here. Next the full checks.

## Close

09:43 Prague. Full lint green, 22 checks. One full unit pass with automatic
reruns off, 6,550 passed, 3 known native failures (city cop fire and both
police run cases), 2 ghost-card skips. No changed dependency in triage.
Full scenarios 71/71 green. No golden edits. The off control in the move
replay deliberately diverges at tick 180. No further tuning. Keep opt-in
for the owner's read of the plant and the cost to human defence.
