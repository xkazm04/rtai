## Design note

2026-12-12 00:54 CET · 4b54d4c75 · no Spar on the branch. I used Torque, the small
duellist, as a reference. Seeds 1–3, zones off, 160 s cap. Duel took 26.8 with
zero deaths, human 213.1 with five deaths. Hug took 23.3 and never died. The
first batch timed out waiting for machine capacity at 17/18. Resumed just turtle
s3 via the same numbers runner functions, then aggregated all eighteen.

Worst thing I can see in the first 15 s of human seed 1 is how often the two
silhouettes merge. On the first spin I can follow the shape of the turn, then
Rivet's white swing, oil and the hit flashes take over. At ticks 155–198 the
jab is parried. A second later the two are still practically lining up head over
head. There is a parry flash, but I want to see who owns the next beat even
with the FX muted. The shipped table also sets aim_lock_at_windup, overriding
each short lock. The engine already supports the late lock I need.

Three possibilities:

* A mirror who repeats Rivet's last input. Cute until the player stops pressing.
* A footwork teacher who switches stance on every near miss. With overlapping
  feet, that asks too much of these small sprites.
* **Latch**, a turnstile attendant with a sprung door. Learn what the slab does
  by watching the whole body. Square, twist, fold low. Every exchange has a
  pressure side and an open side. Turn his first blow aside and steal the rest
  of the combination. Without that read the plate keeps coming.

I chose Latch. The generated shield_robot sheet has an asymmetric slab with a
striped top edge, a clear rear tank and a full extension. A quarter turn should
read at play zoom. I want a double knock with a beat to answer, then the return
swing sometimes held high. A runner should bring the whole gate after them.
Use the real arena, defence and bot reads. No replacement player, floor mark,
car, hazard or change to the shipped table. Keep the first playable take as
the true same-fight baseline. Compare deaths as well as downs since the arena
allows retries. The bot reads sim geometry, so only a person can judge whether
the poses actually teach the timing.

## 01:36 / cycle 1 / Give the parry the rest of the phrase

Built the dev entry, stand-in card, local table and hook. The stance hook tells
me a parry actually landed. A roll has to meet the blow or leave a threatened
spot during the lock. Both open DOWN for the shared follow-up. The sheet turns
away and folds. The door braces through hits and answers two close contacts.
The sparpress and sparroll controls never read a tell. I kept Torque's rough
380 hp and 20 s repair delay throughout, with one initial set of strike values.
No shared sim change. On this branch the dev pit respawn returns to the local
start so we can see the next exchange.

Watched seed 1 at 64 px/m in frames from the 60 Hz takes. Torque at 3 s is
mostly covered in white effects. In v1 a white parry at the opening drive
leaves Latch sideways at Rivet's feet with the whole back exposed. The engine
logged a follow-up at tick 51. I can pick out the carrier's twist at 2 s
and the fall away at 10 s. Too small next to Rivet, especially in the crouch.
At 3-8 s both keep sliding up the same line. Worst: the twist plays again
and again. The impact counter overrides the opener AND the chain. It also
erases the second phase against both duel bots.

Seeds 1-3, 160 s, zones off, 0 script errors. Torque reference -> first Spar
is a comparison across different fights. Human 81.1 -> 53.6 s, taken 213.1 ->
185.6, deaths 5 -> 4, entropy 2.42 -> 0.322 (111 hinges in 118 picks).
Perfect 61.6 -> 41.4 s, taken 26.8 -> 13.6, no deaths, 83 hinges in 86 picks.
Hug survives (12 taken, 64 dodge openings per seed). Pressure never downs
Latch and dies 39 times. Blind rolls down him after 21 deaths. Gun styles
have identical seeds in this deterministic drill. The three seeds matter
for the duel bots. Keep this failed rhythm on film for the comparison.
Next: spend a counter on a specific beat, then let the pair breathe.

01:51. The entry passed 1,200 ticks through tools/dev/run.mjs, 0 script errors.
Changed GUT 47/47, changed scenarios 37/37, tool subset 9/9. Full lint passed
21 checks and identified the requested dev directory and 496 lines. Recorded
both via the acceptance ledger, checked the ratchet green. Heavy queue time
made this cycle 93 min. The worktree also selects the base tell-zones diff.

## 01:55 / cycle 2 / The spring must rewind

5ccc03cc3 passed all 22 hook checks. The hook warned about the n38-base-torque
filename also used by two lanes. Renamed that evidence to n38-spar-reference-torque
and left its n38-base run label intact. Watched the first take again against
its probe. Hinge at 345, 412, 479, 569, 636, 729, 796 and 863. No open breath
between 412 and 479. Verified why in choice() and settle(): a pair of hits
overrode a link, skipped the gap AND kept the shield up. Give the counter
the timing of a reply and keep the order of the strokes. A hinge has to
close before it can swing again. Retain a protected minimum breath.

02:50. Replaced the forced sweep with an 18-tick reply after the final
recovery. Pressure can bring the next pair forward, never spend the recovery.
Phase one alternates the face and edge. Phase two catches high after the edge.
Seed 1 at 64 px/m, same 18 s, now has a square check at 185 then a sweep at
237. The 4-6 s beat resolves with a distinct change in facing and a parry.
Across three runs human repeat 90.5% -> 0, entropy 0.322 -> 1.684, quiet buckets
118/0/0/0 -> 98/19/0/0, deaths 4 -> 4. Perfect wins three without dying, four
moves seen. Hug 12 -> 60 taken, still no deaths. Orbit now gets 100 drives per
seed and little else. Keep the improvement up close. All 24 runs script-clean,
49/49 changed GUT, lint 22/22, scenarios 37/37.

Worst thing left on film: the held door disappears behind Rivet. Counted a
proxy for this in the probes: within 3 m while both live, abs(dx) < 1.15 m
and abs(dy) < 2.2 m. This is potential overlap, not an occlusion test.
First -> second opening film 223/427 -> 198/426 close tell ticks overlapping.
The 15 s phase-two take, also seed 1, has 275/366. Look at t696 or the
last row of the sampled frames. Next: use the space alongside Rivet.

## 02:51 / cycle 3 / Keep two silhouettes in the exchange

Rechecked c4444f29f. On entering the heavy at t185 in the phase-two film
the horizontal gap is only 0.43 m. The hook's approach is axial throughout
a tell and the between-pick circle can carry him straight behind Rivet.
Try a short outside step while loading, giving priority to the closing
distance and giving up all course changes at the plant. Compare the same
two 64 px/m films and check whether he starts sliding or avoiding contact.

03:28 CET. Resumed in this slot with the step and the pit edit staged, 11/24
numbers rows saved, films v2, v3, catch2, catch3 and floor3 present. Rechecked
the films and ran the probe audit. In the first 18 s, potential overlap during
a close tell went from 198/426 to 0/426. The attacks begin on the same ticks.
In the 15 s catch take it went from 275/366 to 28/365 with the step, then
0/366 with the pit cleared as well. At 7-10 seconds Rivet now swings towards
a visible shield on the right. The white swing still cuts across the drawing,
particularly during the first held beat. The stock pit's crate stack looked
like something to hide behind and crowded a pass at the bottom of the screen.
The clean pit is worth keeping. Checked 51/51 changed GUT including wall
identity, fresh arena, tangent, spacing and frozen plant. Resuming the missing
rows under the governor using the same numbers runner functions.

03:59. Finished all 24 rows, zero script errors. Human taken remained 179.2,
four deaths, no repeats, win time 57.4 -> 57.6 s. Perfect 3/3 with zero deaths.
Without the crates, hug taken fell 60 -> 12. Kite now sees Drive on 345/357
picks. Orbit faces the same issue. Keep the outside step for the substantial
improvement on film. Checked 51/51 changed units, 22/22 lint and 37/37
changed scenarios. Accepted the local increase to 519 lines under the same
December expiry. Next, watch whether a committed drive takes him so far past
a runner that another drive becomes his only choice.

## 04:04 / cycle 4 / Brake on contact

08206c156. Kite in the clear pit repeats Drive 94% of the time. In the 15 s
seed 1 chase, he looks like a low sliding puck even after hitting. The first
miss does carry him past Rivet, but the next two hits are the bigger problem.
At t74 and 147 he commits from 1.8 m, hits after 0.8 m of travel, then waits
out 19 more active ticks facing the same way. Rivet is 4.4 m off by recovery.
Then the picker calls 3 m remote and charges again. Turn the spent active
tail into moving recovery. Require space to wind up another drive. Check the
same chase, human success, orbit and pursuit of anyone leaving the pit.

05:16. Tried a 4.8 m minimum and a variant with a running exception. Both
gave the kiter a spotless first 15 s. Reverted both. Braking on contact alone
made the first landed Drive end 2 m away instead of 4.4, but he repeatedly
skated 8 m on a miss, often more than 5 m past his mark. The kept version
locks the stop one shove past the mark at the plant, ends a spent Drive on
the following step and sprints after a runner while closing. Split out
SparFootwork. In the 15 s take Rivet slips the first five charges but has
to roll through five square checks. The useful change is the turn back in
and the face-to-face follow-up. Those rolls are good defence.

Seeds 1-3, all 24 clean. Kite repeats 94 -> 35%, 336 -> 300 taken, 6 deaths
both times. Orbit 79 -> 32%, 3 -> 6 deaths. Even hug now takes 216 and dies
6 times. Human taken 179.2 -> 181.8, 4 deaths each, zero repeats. 55/55
changed units before and after the split, 37/37 scenarios. Fixed the UID
staging and format issues after import. The paired shoulder film is in the
keeper folder. At 8.7 s both poses are visible side by side on the right.
Next concern is losing a runner at the edge of the pit. The sampled stands
in reach so far are single ticks entering recovery, not long pauses.
Final lint rerun passed all 22 checks.

## 05:22 / cycle 5 / Cross the line

abc81e0ae. The kite, orbit and human runs above miss an obvious way to
leave the fight. BossBot steers back from the edge. Ran a new control that
sprints straight down for 240 ticks and stops. Seed 1, same switches as
before, 48 px/m. Rivet crosses at tick 95. I watched Latch stand at the
lip alone for most of the take. His y stays at 31.45 for 488 of 600 ticks,
including 414 consecutive idle ticks with no movement. Final gap 24.2 m.
BossHook._keep_in clamps a boss to the pit even though Rivet is free to go.
Use actual solids for this drill. Leave the start and bot practice area
alone. Never give either fighter an invisible wall.

06:18. The first fix replaced the pit clamp with the stage's wall push-out.
In the next film Latch crossed, but spent four Drives chasing the last footfall
and only hit at t337 after the runner stopped at 240. Accounted for ground
gained during the nine planted ticks. No prediction of turns. Same take now
shows the shield catching up at the lip and coming down the pale floor beside
Rivet. Contact at t120, three Drives connect, ending gap 1.9 m, zero stationary
idle ticks. Kept the comparison as run.mp4. The straight sprint control is
--bot=sparrun. No route finding round props on the other training stations.

All 24 rows clean. Human 181.8 -> 182.8 taken, 4 deaths each, no repeats.
Kite 6 -> 12 deaths, repeats 35 -> 44%. Orbit and hug both 6 -> 9 deaths.
The runner sees more of one move again. Worth it for catching a straight
sprint. The runner test first used an empty action map and failed. Loaded
the shipped bindings as in the actual game. Changed GUT 58/58, lint 22/22,
scenarios 37/37. Worst visual issue at 6.5 s on the right is the stubby
body. At full stretch the gate barely reaches Rivet's chin. Look next at
the difference between the crouch and lift during a close exchange.

## 06:27 / cycle 6 / Let the plate catch high

e69744691. Same 24 fights as cycle 5. Watched two 18 s takes with human
seed 1, fresh and straight into Catch. The bodies are spaced now, zero
overlaps in 435 close tell ticks in Catch, but compare the stroke at t185
in each film. Rivet's white arc covers the door and I am relying on violet
to tell the two apart. The card inspection confirms every wind-up is on
the correct sheet. The scale uses the 2 m carrier's walk height and the
attack frames are shorter. The hold goes thin and still after 14 ticks.
Bring the shoulder near Rivet's height and make the spring change direction
twice. Gather like a check, rise, catch, then tip into the plant. No change
to the combat clock, stance, range or collision.

06:44. Resumed before the last montage with both movie files intact. The
2.45 m drawing scale brings the actual crouched carrier closer to Rivet.
The heavy now starts with the same low cell as Knock. It rises on ticks
10-28, holds through 48 and pitches forward as it locks. At 8.2-9.5 s
the yellow corner now rises above the white claw and the tank is visible
to the right of it. I can distinguish the ordinary check on the first film
from this one even when the colour is obscured. It still looks like a
tilted slab, not an overhead slam. Needs a drawing for that.

Checked the two 18 s pairs against their probes. All 948 regular and 957
Catch ticks are identical after excluding the drawing data. Reused the
cycle 5 numbers. 59/59 changed GUT, lint 22/22. No sim or combat edit.
The next thing I can see is sliding between strokes. At 64 px/m the sole
travel ratio worsened from 1.194 to 1.226 in Double and 1.389 to 1.469
in Catch. The gauge assumes eight drawings, this walk has four.

## 06:49 / cycle 7 / Give the outside step a supporting foot

8880d82df. In the 18 s opening from main6 the shield carrier steps up
screen facing left. At t70-92 the profile foot actually holds while the
body moves. The support changes at t76 and 80. The gauge assumes the same
boot throughout. Compared like boots using the half stride of the actual
sheet, including all moving ticks above 1.5 m/s with a known support.
Ratio 0.873 in Double and 0.938 in Catch, 0.15 and 0.10 in profile but over
one on both diagonals. StreetPatrolPose.glides explicitly enables full glide
there. First try letting the current marks plant. Compare the carrier's
existing eight-drawing walk. Reject either if it just trades slip for pop.

07:29. Four with glide disabled cut the support slip ratio to 0.218 in
Catch but landed hard at t171. Tried the carrier's existing eight and its
sole marks locally. The body jumped sideways about 97 px at t622, measuring
movement of the drawing origin minus camera and projected body travel.
Reverted the sheet swap and probe change. Kept the four and enabled the
existing diagonal plant, which chooses the lead at touchdown and can step
backwards. In the 3 s exchange he now leans into the grounded boot before
coming round. Still pops on the change of shoe. Largest such jumps in
Double and Catch are about 29 and 28 px.

Measured on the same boots as before, 0.873 -> 0.129 and 0.938 -> 0.130.
Stock gauge including some changes of support gives 1.226 -> 1.032 and
1.469 -> 1.071. No change to attack timing. 60/60 changed tests including
both pitches, lint 22/22. Repeated the entire 24-run pursuit batch and
compared the boss_fight objects and feel summaries. All identical. Added
the table, response notes and replication commands to spar.md. Next, look
at who owns the first second after the parry and how the opening ends.

## 07:37 / cycle 8 / Don't chase your own shove

a41df1d5e. Watched the t51 reward and the late roll from Catch at 14 s.
The open pose is stiff but I can see the back. The worse problem came
from filming the last 24-run build against hug. Ten Drives in succession,
including eight at 54-tick intervals that travel only 0.4 m. The aggregate
repeat figure of 31.7% hides an entire life spent taking one move.
After a shove the player is 2.6-2.7 m away, moving outward at about 3.2 m/s.
brain_step treats a gap past Knock range as a runner and skips the breath.
After contact, let the close exchange continue within sweep reach. Preserve
the full chase against someone really sprinting out.

08:33. Kept the contact rule. A successful Drive now treats up to 2.9 m
as close while outward speed is at most 4.5 m/s. At -4.51 closing, the
sprint can still draw Drive. At -4.5 he takes the extra step. Same 20 s
hug film has a check at t57, interrupted by a timed roll. Later the moving
bodies still cross, particularly during close rolls. All 24 rows finished,
0 script errors. Duel and human results identical, orbit repeat 41 -> 11%,
kite 44 -> 20%. Hug survived by rolling 65 of 66 attacks per run. No win,
41% boss hp left. I prefer letting near-perfect defence pay to killing
that bot by repeating the point-blank ram. The pressure control took 1290,
36 deaths, 0 wins. 61/61 changed tests, 22/22 lint and 37/37 scenarios.

Watched samples across the full 75 s take, two deaths, 21 finishers, final
hit at frame 4171. Potential close tell overlaps 3/1554, all in the locked
part of Catch. Looked closer at frames around 2358, 3417 and the last blow.
Those two locked moments show the roll crossing under the plate. The last
parry goes straight from flash to collapse. Earlier rolls leave a rigid
tilted drawing until he suddenly stands up. That is the next rough edge.

## 08:38 / cycle 9 / Show the window closing

05770e2b8. Full human seed 1 and hug seed 1 above, plus all three seeds in
the latest table. Looked at the first return in close frames and at the long
opening after the roll around 39 s. When the door is down the pose helpers
use a fixed height, angle and facing regardless of time left. Then it pops
upright in one drawing. Show the final 12 ticks as a rise. Read time left
from the actual down state so a successful finisher can bring the rise
forward. The whole window still pays.

08:48. Kept the rise. The plate comes round from the exposed back across
the last 12 ticks of DOWN, even if a finisher trims its tail. In the first
second after the parry I can see the edge rise, then the face of the gate
before he steps. The new comparison rise.mp4 shows it twice. It still
pivots through the five existing facings. The flash can hide the halfway
point. Watched samples over all 75 s with close checks on the two late
rolls and the end. Compared every probe row with cycle 8 excluding the
card data. All 4,029 identical. Replaced the full keeper. Split the pose
tests out, 62/62 changed GUT, 22/22 lint. No simulation edits. Next,
verify the drill through its public dev command and the held return against
a guard. Across the 24 runs the turtle never reached that phase.

## 08:51 / cycle 10 / Test the advice about holding guard

d24e0364a. The guide says Catch breaks a facing guard but none of the 24
standard fights has a heavy guard break. Turtle deals too little damage to
bring him to 55% health. The player who holds guard through the lift needs
a reliable answer about that risk. Check the real dev command and isolate
the second phase with the same bots, tells off. Look for an actual break,
compare the human-like response and put the result in the playing guide.

09:04. The guard logic counts a heavy through a facing guard separately
from a full hit on an exhausted player. In three 40 s phase-two starts
turtle ate 36 high returns, 24 through guard, and died six times. The
human-like bot earned 31 windows, took all 31 and died twice. No script
errors. In guard.mp4 at 2.1 s the left Rivet takes 18 after blocking a
Drive for 2.4. At 14.25 s on the right I see the roll clear the falling
gate and Rivet turn round and take the finisher. Looked through the
20 s samples and checked the turn and first break in close frames.

Matched the third pick of Double and Catch on the current build, human
seed 1 at 64 px/m. Both start at t185. The same white swing clears the
stripe as the right plate lifts in read.mp4. At t205 the drawings part,
14 ticks before Knock takes health, 41 before Catch does. The lean starts
earlier. That still asks a lot of a first-time player. Added the drill
and its separate feel gauge to the guide. No game change. The public
command finished 4,800 frames, exit 0, no script or argument errors.
Changed GUT 62/62, lint 22/22. Next, check timing advice against the
actual guard and dodge inputs, especially the last point to wait.

## 09:05 / cycle 11 / Don't parry the plant

3ca0a92a5. In read.mp4 the check changes colour at t209 and lands at
219. Telling someone to press guard on the colour would cost them the
parry. Compare the seed 1 pair with the 24-run table and the six guard
trials. Verify the input windows against the actual stance and motion
tables, then give a player one cue for the check and one for the hold.

09:10. Kept two tests with the guide. On a stationary target the quick
blow hits 34 ticks after the gather. Raising at 24 loses the parry,
27 still takes it. The heavy meets a real sideways roll started at
59 on its first protected tick at 61. In the 7.5 s read.mp4 I put
the two hits first, then matched two successful answers by the start
of their tells in the same full seed 1 take. The parry flashes while
the other plate is still up. The later roll buys enough time to run
back in and swing. Two earlier rolls in the same fight left the bot
too far away to cash in before Latch stood up. Worth testing with
people. Same game and same evidence, no sim edit. 64/64 changed GUT
and 22/22 lint. Closing with full gates from 09:15.

## 09:11 / cycle 12 / Come back before the door rises

d65974430. Two of seed 1's three Catch rolls got no finish. The guide
tells people the plate is open throughout the rise. True of damage,
but can the finisher still arrive? BossFinish checks a new swing within
3.55 m and a facing dot of at least 0.2. The blow itself checks DOWN
again 12 ticks later. Compare the three returns. Check the last start
against the step order before teaching it.

09:13. Watch back.mp4. Both rolls earn DOWN at the one-second mark.
The left Rivet runs across the bottom and swings as the plate turns.
On the right the player is already back on top of it. Measured from
the first tick back inside 3.55 m to the last DOWN tick inclusive.
Two failed returns had 10 and 11 ticks, the third had 38 and finished.
BossBrain.tick processes the blow before the boss steps. Start it
before the rise so the 12-tick delay can fit. I corrected the playing
advice, leaving damage, reward and inputs alone. Same films and game
as cycle 11. Changed GUT 64/64. Lint on this code was 22/22, running
it again for close. Checked the keeper manifest against all 14 files.
All nine films 60 fps. The first five recommended in the report run
120 s together.

## 09:14 / final audit

8fd63383d. Checked the film against both guide tables. Human-like seed 1
dies at frames 1,335 and 3,555. The defeat is at frame 4,171. All 43
plants in that film held the same facing throughout their locked and
active ticks, 571 ticks in total. I found two isolated stationary idle
ticks with both alive, both coming out of DOWN. Hug had eight of those,
also all leaving DOWN. No run of stationary idle ticks in either film.
The gap is the physical return after an otherwise good defence, and
whether a person sees the high corner in time. Keep that question for
a blind playtest. Rebuilt both tables from the batch and compared all
16 rows against both documents, no differences. The full gates and
their final results go in REPORT.md.

## 09:44 / close

Ran the governor-prefixed full gates in order from 09:15 to 09:43.
Lint 22/22. GUT 6,546 passed, 3 failed, 2 skipped. All 26 Spar tests
passed. The runner's retry confirmed the three stale-DLL cases in
test_city_cop_fire and test_city_police_run. No changed dependency
in any of their triage entries. No native change. Scenarios 71/71,
including city_chase after the runner rechecked its budget alone.
The full report and viewing order are beside this journal.
