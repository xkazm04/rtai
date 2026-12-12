## Design note

00:55 Prague, 12 Dec. Base 4b54d4c75, floor tells off. The hardest part to see is the invitation
to hit back. In the Torque seed 1 take, his jab hits the guard at tick 183. At 190 the cream star
hides both hands. The recovery is over by 198. By 230 I see the same overlapping bodies and
blade arc as before. The perfect reader wins three of three in 61.6 s with 15.3 parries and three
finishers on average. These are different events. A player can miss what one buys towards the other.

Options I considered

- Increase the punish multiplier. It would also reward a held attack and do nothing to buy time.
- Give every parry a free hit. This would erase the decision to turn and press again, and a
  roll through a live blow could still be hit on the way out.
- Let a precise defence put the boss on a knee. Use his own break drawing and the existing
  finisher, with a little room to step back in after rolling. A short flash at contact hands off to
  a sign above the boss that stays until the opportunity closes. Keep the attack input meaningful.

I chose the third. Couple it to a brace after repeated hits. He protects himself through a told
attack, which Rivet can turn against him. Ordinary pressure still wears stance slowly. Avoid
a second HP pool and avoid reading bot identity in the fight. Keep the existing ordinary parry
and block, and require an actual roll contact, excluding other sources of invulnerability.
Check both boss-down and player deaths because the arena respawns Rivet during a run.

## Cycle 1 — measure uninterrupted pressure

A fair comparison needs an attacker using the same blade cadence as the duellist, always moving
toward striking range, who never reacts to a tell. The current hugger shoots and dodges.

01:30. Added press and checked the same Torque jab, seed 1. At t183 the guard takes it on
duel, press loses 7 and keeps swinging. At 360 the bodies are almost touching while he winds
up. Pressure still wins 3/3 in 69.5 s, with 11 deaths. Human wins 3/3 in 81.1 s, five deaths.
Player deaths do not reset boss progress here. Score failure by boss still standing at cap.
180 changed tests and 37 changed scenarios passed. Fixed the blade's float boundary in the bot
and kept BossBot at 248 lines. Full lint then passed 22/22. Base film exits with the existing
resource warnings. Next, earn a knee and try the same press on the guard.

## Cycle 2 — earn the follow-up

02:07. King baseline, zones off, seeds 1–3. Press wins 3/3 in 62 s despite 7 deaths, duel in
58.8 s with none, human in 61.4 s with three. Give a clean defence a brief DOWN state and the
existing finisher, keep the roll answer close, and replace contact damage to stance with slow wear.
Moved both Torque evidence files under n38-x-defence names to avoid the hook's merge warning.

02:57. Torque seed 1 now wins in 31.6 s for duel, 95.5 s for human, boss standing at 80%
for press after 240 s. King 30.7 / 57.4 / still at 88% after 300 s. In the film a through-roll
catches the spin at 106, he slumps and Rivet has time to stand, turn and cut at 147. The jab
parry at 302 pays at 315. Reduced the old star. The new closed shield was covering his face
(t99), so I lifted the marker and offset the burst. Need to check again. The brace may still be
too sticky (903 deflections in each of the two pressure takes). Next, check its exit, especially
for someone holding off and waiting for the boss to miss. Changed tests 2426 green, scenarios
45 green, fixed formatting, order and returns after first lint. The commit hook runs full lint.

## Cycle 3 — let the brace go

03:36. The follow-up film has the marker off Torque's face but his HP stands at 377 from
tick 68 all the way through Rivet's death at tick 948. A guard surviving a whole retreat and
blocking the first hit on return looks permanent. Let a player break contact for 73 ticks, or
make the boss miss cleanly at arm's length, or hold a block. All three should simply let the
next hit in. Only a precise defence should open the full riposte.

04:24. Added the three exits and a small closing glint. Torque press seed 1 still dies under
the spin at tick 948 and that is clear on screen. The quiet gap on the way back now lets its
hits through (1252, 1261, 1273). That gap is long here because core's respawn edit isn't in this
branch. A fairer check is King across seeds 1–3. Press lost all three but King raised 14–15
braces instead of two on the original seed 1, ending at 69/69/81%. Human won 3/3 in 53.3 s,
duel 3/3 in 29.7. The challenge is still severe for anyone who can't read a body cue. Changed
unit 2428/2428, the split timing and table tests 11/11, full lint 22/22, changed scenarios
45/45. Verified Servo and Kronk baseline logs in this slot (all nine exits zero per boss).
Next check the big bodies, particularly whether a roll through the giant buys a reachable hit.

## Cycle 4 — count the blade that actually landed

04:45. In the Kronk film, seed 1, the magnet slam goes through a roll at t219. The split shield
then stays up through five real hits without a riposte. A temporary take probe (removed) gave
the first swing a facing dot of 0.19 at t249, just outside the finisher's 0.2 cone. It hits
for 1 at t250. The old check looked only at swing start. Let an actual blade hit on the opened
boss count after a new swing. Remember a well-aimed fresh press in the single parry recovery
tick too. Keep misses, old attacks and rounds out.

05:21. The same seed now gives the existing 20 HP finisher at t260. In the second take the
marker is gone by t266, so I can tell exactly when I have spent it. Both the contact fallback
and first recovery tick are covered by tests. Duel converted 45/45 openings and won 3/3 in
33.1 s, human 40/42 and 3/3 in 58.3 s. Press lost 3/3 with Kronk still at 61/58/66%.
No change to the damage or reach table. Focused 19, changed 2432, lint 22 and changed
scenarios 45 passed. Next look at Krump's suit and Servo to check what the guard hides.

## Cycle 5 — don't mistake a stuck bot for a failed defence

05:53. The Krump baseline is upside down. Duel takes 65.3 s, human 54.2 and press 57.4.
With defence the first two duel seeds win in under 30 s. The third spends the last 214.9 s
idle at 27% boss HP. The film at t1790 shows why. Rivet is running into the corner formed
by the ejected suit and a crate. He has been at (23.20, 14.99) since t1470. Both sides of the
bot's short wall probe are blocked, so it never switches. Give all three test styles a way
to try the other side after half a second pinned behind cover. No change to a human's fight.

06:48. The same t1790 frame now shows the blade meeting the general again. He goes down at
t1863. All three styles try the opposite side for up to one second if pinned behind cover for
30 ticks. Cleared sight hands back the walk immediately. No buttons changed. Krump duel 3/3
in 29.8 s, human 3/3 in 56.5 s, press 0/3 with 25 deaths. Repeated all nine Kronk runs and
the committed feel summary is unchanged. The bot tests passed 16/16, changed suite 2433/2433,
changed scenarios 45/45. First lint lost a series of unrelated Node test files at the session
boundary, no assertion output. Unchanged retry passed 22/22. Next check Servo, King and Torque
and whether the guard reads at the normal camera scale.

## Cycle 6 — keep the opening in view

07:05. Servo duel 35.1 s, human 64.7, press 0/3 with 39 deaths. At human seed 1 t98 I see
both shield halves. At t193 the van covers the right half and cuts through the star. The cue
is attached inside the actors band below vehicles. Draw it on the existing FX band, still
anchored to the boss and under the HUD. The cream circle is ServoKneel's recovery clock,
not a telegraph. Leave his own rig alone.

07:49. At t193 I can now see both halves against the van. Matched probes are byte identical.
The centre spark is small and the boss can still cover Rivet at point blank. Cleared a typing
error in the new test, then 12 focused, 2435 changed and full lint 22 passed. Render only.
Completed Torque and King. Duel beats human on all 15 seeds across five bosses and pressure
loses 15/15 after winning 15/15 on the control. Human still dies 14 times and earned no rolls
on Torque. Next watch the whole fight with audio, including the moment after a riposte.

## Cycle 7 — reserve the bright split for success

07:54. The 12-second take has audio, the roll at 106 and the parry at 302. Torque hides a
tucked Rivet briefly at 119 but I can see him stand to strike at 135. The bigger problem is
the opposite outcome. In the pressure take at 948 Rivet lies dead and the closed shield
has turned bright, as if he got through. Every deflection has five bright frames, and a
perfect guard starts with the same bright closed shape. Keep deflections dark with a short
recoil, split immediately on success and let the halves draw in as the opportunity expires.

08:19. The dark shield now compresses and springs back over six ticks. The earned split starts
half open, spreads for six ticks and draws together over the last 18. The spin at 948 now
shows a closed black shield over a fallen Rivet. At t310 the two bright halves leave the jab
and the counter visible. Kept it. Both updated takes have byte-identical probes to the prior
takes, the explicit off take matches the original base, and the full Kronk film reaches the
win at frame 3128 with 26.6 HP left. All five masters have audio. 14 focused, 2437 changed,
lint 22 passed. Render only. Next check a missed opportunity and the minimal flags.

## Cycle 8 — show when a strike can reach

08:43. Without either --stance or --duel-kit, just brain and defence, Torque duel still wins
3/3 in 39.7 s, human 3/3 in 92.7 s and pressure loses 3/3 with 42 deaths. In the main
measurements 19 perfect answers went unconverted. In the Kronk human seed 3 take Rivet
parries at 212, swings at air over seven metres out at 240 and takes a scrap hit by 270.
The centre spark is lit anyway. Keep the two pale halves while time remains. Light the spark
between them on facing and reach, or once the swing has actually committed.

08:55. At t240 the opening is hollow. At t383 the spark is there and the finisher lands a
tick later. The player has a reason to close and turn. It is still a small cue in the flying
scrap. The change is only in the view. Kept it after checking the probes for the missed
strike, full fight and comparison were each byte identical. Replaced the affected masters.
Added kronk-reach.mp4 to show this pair of parries at normal speed. Changed tests 2438,
lint 22 passed. Next check the exact off path and the hand-off to a player before close.

## Cycle 9 — make the input sequence reproducible

08:58. The explicit --stance=off recording with the duel kit and the defence flag has the
same SHA-256 as the final Torque MP4. Guard still works. But which button? The old player
README says Space or right click for melee, and the raw table includes right click in both
rows. Wheel controls reserve right click for guard. PlayerGuardInput masks the strike while
the guard is up. Give the owner a tested release-and-strike sequence beside the films.

09:06. Verified default wheel bindings from the action table and the installer. Added a
pilot-driven test of guard, a suppressed press, release and fresh melee, with global stance
off. Added PLAYTEST.md beside this journal. The arena runner accepts its flags in a dry run.
At t210 of the Torque brain-off take I see the ordinary brawl without a shield. Both the
470-frame MP4 and the probe have identical SHA-256 with defence on and off under brain off.
Focused 15, changed 2439, full lint 22 passed. No gameplay change. Next reconcile the
per-seed outcomes and delivered films before the closing gates.

09:08. Evidence pass for the hand-off. An average can hide a single seed that did not work.
Checked all 90 headless logs and their raw outcomes against the summary rows, flags and
tracked feel files. The ordering holds on all 15 paired seeds. All 90 are marked contended
and all 90 have the shader compiler message, including the controls. None have a script
error. Saved the paired outcomes with the event counts in SEEDS.md. Verified all 11 files
in the film index exist. No further sim changes.

## Close

09:43. The pressure control adds context to the earlier take. The first spin death was sooner
on base (t766 versus t948), but by then Torque had lost 75.5 HP instead of 3. Added that
control to the index. Verified the seven movies decode with sound and all 12 indexed files
are present. No raw film left. Headless player start with the ten arena flags exited 0.
Closing lint 22/22. Full unit runner 6541 passed, 3 known stale-native failures and 2 skipped.
The runner confirmed no diff for all three. Full scenarios 71/71, no digest changes. No
human controller trial or combined-lane playtest. Keep the experiment off by default.
