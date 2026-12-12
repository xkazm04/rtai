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

## 01:36 ? cycle 1 ? Give the parry the rest of the phrase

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
At 3?8 s both keep sliding up the same line. Worst: the twist plays again
and again. The impact counter overrides the opener AND the chain. It also
erases the second phase against both duel bots.

Seeds 1?3, 160 s, zones off, 0 script errors. Torque reference ? first Spar
is a comparison across different fights. Human 81.1 ? 53.6 s, taken 213.1 ?
185.6, deaths 5 ? 4, entropy 2.42 ? 0.322 (111 hinges in 118 picks).
Perfect 61.6 ? 41.4 s, taken 26.8 ? 13.6, no deaths, 83 hinges in 86 picks.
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

## 01:55 ? cycle 2 ? The spring must rewind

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
237. The 4?6 s beat resolves with a distinct change in facing and a parry.
Across three runs human repeat 90.5% ? 0, entropy 0.322 ? 1.684, quiet buckets
118/0/0/0 ? 98/19/0/0, deaths 4 ? 4. Perfect wins three without dying, four
moves seen. Hug 12 ? 60 taken, still no deaths. Orbit now gets 100 drives per
seed and little else. Keep the improvement up close. All 24 runs script-clean,
49/49 changed GUT, lint 22/22, scenarios 37/37.

Worst thing left on film: the held door disappears behind Rivet. Counted a
proxy for this in the probes: within 3 m while both live, abs(dx) < 1.15 m
and abs(dy) < 2.2 m. This is potential overlap, not an occlusion test.
First ? second opening film 223/427 ? 198/426 close tell ticks overlapping.
The 15 s phase-two take, also seed 1, has 275/366. Look at t696 or the
last row of the sampled frames. Next: use the space alongside Rivet.
