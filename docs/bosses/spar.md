# Latch, the turnstile

A ticket checker with one sprung gate for an arm. **Turn the first stroke aside and
the rest of the combination belongs to you.** Walk into the plate swinging and the
spring winds faster. His unguarded back is what you want to see.

This is a dev drill. It uses the arena's Rivet, guard, stance, finishers, camera and
bots. Only the spar scene installs the local boss table. There is no story encounter,
gauntlet slot or shipped boss ID. From the repo root, with the governor loaded, run

```sh
node tools/dev/run.mjs spar --timeout=300 --boss-brain=on --duel-kit=on --stance=on --tell-zones=off --ppm=64 --fixed-fps=60 --quit-after=4800 --bot=boss --bot-style=duel --bot-human --seed=1
```

For manual practice add `--windowed` and omit the flags from `--fixed-fps` onward.
Omit `--boss`. Add `--phase=2` to practise the return. The drill starts eight metres
apart on the cleared pit floor. Respawns use Rivet's starting mark. The prototype
has no floor tells even if debug zones are enabled.

## What to watch

The stand-in is the generated **shield_robot** set in
`project/features/characters/art/view/`. The striped lip, tank on the back and
full push give the same character three different silhouettes. Latch uses the
pitched cards with the walk scaled to 2.45 m so his bent stance comes near
Rivet's shoulder. Only the drawn shoulder turns to load
the swing. His feet still track you. Read the shape first, then the plant.

| Stroke | Body tell | Commitment at 60 Hz | Answer |
|---|---|---|---|
| Knock | The broad face comes in tight to the chest. He rocks back. | 33 ticks, last 9 fixed. Short straight check, 82 degrees. | Parry at the snap or cross the shoulder after he plants. A block leaves him the next beat. |
| Hinge | A quarter turn shows the thin edge. He swings it across both shoulders. | 36 ticks, last 9 fixed. Broad sweep, 228 degrees. | Parry or roll through. A small sidestep stays in the sweep. If already clear, take his back. |
| Catch (`latch`) | Same crouch as Knock, then the corner rises on ticks 10–28. It hangs in violet until 48 and pitches forward at the plant. | 60 ticks, last 12 fixed. Heavy front, 108 degrees. | Wait through the extra beat, then roll across the drop. Neither block nor parry works. |
| Drive | Helmet down behind the slab. The whole body gets low and wide. | 36 ticks, last 9 fixed. The moving body has to reach you. | Cut across the locked line or parry on arrival. At range the plant is too early to parry. |

## Who owns the next beat

**Double** teaches pairs. Up close, a check opens into a sweep. Crowd him and he
can lead with the sweep and come back square. Drive buys entry and a short check
if you stay near him. He keeps walking through the recovery. Finish the pair and
he drops his guard for the recovery and a further 39 ticks of footwork. Two hits
within 36 ticks of each other since his pick can shorten that gap to 18. They
cannot remove the recovery or rewrite a link.

After a Drive connects, the shove can leave Rivet just beyond the 2.6 m
check. If he is still within the 2.9 m sweep and moving away no faster than
4.5 m/s, Latch steps back in to finish the pair or takes his breath. He
used to chase the knockback itself. In the 20 s hug film he opened with
ten Drives in a row. Now the second pick is a check at tick 57.

**Catch** starts at the 55% line. The first close phrase can start edge first,
hang high on the return and snap shut on three. Guarding through tells or rolling
repeatedly can bring the hold forward. The same tilt that looked like a quick
check is now a full lift. The height and colour change before the release.

On a successful answer the shield folds sideways and the phrase ends.
You get up to 72 ticks of exposure. **Come back before the door rises.**
Face Latch within 3.55 m of his centre and start a fresh melee swing.
The finisher takes 12 ticks to land. When the door starts turning upright
there are only 12 ticks left. Ordinary damage still works, but a fresh
finisher can miss the window. Landing one can shorten the opening.
The defence cancels the next stroke even if you miss the follow-up.
Hitting the braced front buys little and cannot stun him. The back, the spent
breath and the fold give full purchase.

## What if I keep doing one thing?

| Habit | Latch's answer | Where the player can still win |
|---|---|---|
| Kite | Lead the chase by 0.18 s. Drive at the runner. Budget the distance gained while planted, then stop one shove past that mark, at most 8 m. A hit spends the charge immediately. | A late cross wins the line. Run the same way twice and the second Drive can catch you. |
| Orbit | Cut across the arc between attacks. Enter with the broad Hinge against a fast circle, then turn again for the return. | Reversing after lock can still make him miss. He does not steer through it. |
| Hug | Step round the near shoulder while gathering. Hinge can open from behind and the rear stays vulnerable. | Keep reaching the back with well-timed rolls. The hug bot does that often, but never uses its melee finisher. |
| Turtle | A block leaves the link intact. Guard fatigue accumulates. In Catch a guard habit invites the high unguardable return. | A fresh guard timed to parry takes the whole phrase. The turtle bot never brings him to phase two in these runs. |
| Roll on cooldown | The two rhythms diverge. In Catch he can hold early when he sees repeated rolls. | A roll that actually meets the stroke still earns the window. |
| Buffer every swing | The braced plate shrugs off stun and scales frontal damage and shove to 15%. A stream buys him an earlier reply. | Stop, answer the first beat and take the finisher. Attack his exposed side during the ordinary breath. |

Neither the runner nor Latch is confined to the pit. In a straight four-second
sprint (`--bot=sparrun`), Rivet crossed the practice boundary at tick 95. Latch
previously stayed behind for 414 consecutive idle ticks. He now connects on
tick 120. Other training stations still have solid props. The prototype does
not plan a route around them.

## Lessons for the five

* **Stage the two bodies together.** A perfectly good wind-up behind Rivet's head
  is a missing tell. Step toward the visible shoulder during the gather, never
  after the plant. In seed 1's first 18 seconds this changed potential overlap
  during close tells from 198/426 ticks to 0/426 with identical pick times.
  The proxy is a centre gap below 1.15 m horizontally and 2.2 m vertically,
  both alive within 3 m. The paired films matter more than the proxy.
* **Let defence change the sentence.** A player who parries the first beat can
  see the second one disappear and the back open. Test that before increasing
  finisher damage. A spent recovery and an earned opening need different poses.
* **Reserve the return.** The first prototype let hits veto every link. A human
  bot saw 111 sweeps in 118 picks. Letting pressure buy *time* on the next entry
  kept a dangerous reply and gave back the pattern. Count links that survive
  under fire as well as which attacks the picker knows.

## Fight record

Left is the first playable Latch. Right is the final return after a shove.
Each side ran seeds 1-3 for up to 9,600 ticks with the duel kit,
stance and boss brain on and the floor zones off. Down counts runs where
Rivet defeated Latch. Mean time to win is in seconds. Taken is mean damage
across retries. Deaths are summed. A dash means no win or no reaction sample.
Dead time counts quiet stretches under 0.5 s, then 0.5-1 s, 1-2 s and at
least 2 s. A quiet stretch can include walking and the opening Rivet earned.

| Style | Down /3 | Time | Taken | Deaths | Picks/min | Bits | React ticks | Dead time | Repeat % |
|---|---|---|---|---|---|---|---|---|---|
| duel | 3 → 3 | 41.4 → 44.6 | 13.6 → 13.2 | 0 → 0 | 41.5 → 42.2 | 0.219 → 1.833 | 5.3 → 8 | 86/0/0/0 → 93/1/0/0 | 96.4 → 2.2 |
| humanduel | 3 → 3 | 53.6 → 59.6 | 185.6 → 182.8 | 4 → 4 | 45.1 → 42.5 | 0.322 → 1.827 | 4.1 → 7.5 | 118/0/0/0 → 105/19/0/0 | 90.5 → 0 |
| orbit | 0 → 0 | - → - | 180 → 228 | 3 → 6 | 32.1 → 40.6 | 1.321 → 1.506 | 78.9 → 55.6 | 138/114/0/3 → 288/33/0/0 | 75 → 11.3 |
| hug | 0 → 0 | - → - | 12 → 12 | 0 → 0 | 24.8 → 24.8 | 0.551 → 1.497 | 116.7 → 117 | 9/189/0/0 → 9/189/0/0 | 80 → 0 |
| kite | 0 → 0 | - → - | 252 → 204 | 3 → 3 | 44.1 → 39.2 | 0.66 → 1.54 | 45 → 55.4 | 351/3/0/0 → 261/48/3/0 | 74.1 → 20.4 |
| turtle | 0 → 0 | - → - | 745.8 → 707.4 | 21 → 18 | 49.8 → 52.6 | 0.899 → 1.473 | - → - | 336/39/6/0 → 309/78/21/0 | 58.7 → 35.1 |
| sparpress | 0 → 0 | - → - | 1416 → 1290 | 39 → 36 | 56.1 → 54.1 | 0.523 → 1.713 | 6.7 → 6.9 | 357/0/0/0 → 195/156/0/0 | 77.1 → 0 |
| sparroll | 3 → 0 | 146.9 → - | 867 → 960 | 21 → 27 | 37.3 → 39.1 | 1.796 → 1.805 | 14.2 → 12.7 | 90/159/12/0 → 102/150/24/0 | 15.1 → 0 |

Each count below sums all three runs. A parry or roll here actually opened the
shield. Finishes count follow-up blows. Replies count picks with a pending
counter, including links whose timing that counter cannot change. Still counts
stationary ticks in reach over ticks in reach while idle or recovering. This
includes the tick a stationary strike becomes a recovery. Breaks count heavy
blows through a facing guard.

| Style | Parry | Roll | Finishes | Replies | Links | Still | Breaks |
|---|---|---|---|---|---|---|---|
| duel | 69 → 69 | 0 → 8 | 69 → 69 | 83 → 71 | 16 → 16 | 2/1859 → 4/1531 | 0 → 0 |
| humanduel | 66 → 57 | 0 → 12 | 66 → 64 | 115 → 111 | 40 → 44 | 32/2443 → 26/2383 | 0 → 0 |
| orbit | 0 → 0 | 144 → 150 | 0 → 0 | 201 → 168 | 63 → 141 | 432/4386 → 9/1518 | 0 → 0 |
| hug | 0 → 0 | 192 → 195 | 0 → 0 | 195 → 195 | 3 → 3 | 186/7098 → 189/7179 | 0 → 0 |
| kite | 0 → 0 | 75 → 138 | 0 → 0 | 204 → 177 | 159 → 132 | 3/264 → 9/1692 | 0 → 0 |
| turtle | 9 → 21 | 0 → 0 | 0 → 0 | 0 → 0 | 186 → 192 | 81/2907 → 108/7740 | 0 → 0 |
| sparpress | 0 → 0 | 0 → 0 | 0 → 0 | 354 → 345 | 177 → 195 | 138/6327 → 147/7710 | 0 → 0 |
| sparroll | 0 → 0 | 78 → 66 | 78 → 63 | 21 → 12 | 135 → 144 | 165/7662 → 153/8202 | 0 → 0 |

The human-like bot cashed 64 of 69 openings. The hug bot earned 195 and
cashed none. It shoots through an opening. It also reads the simulation
and rolls 65 of 66 attacks each run. It survives and leaves Latch at 41%
health after 160 s. Sustained perfect evasion with a gun remains a weakness.
Blind rolling with constant swings earned 66 openings and still lost
all three runs. That difference
matters more than the win time. A player can make a real decision after
defending. A perfect read matters more than a fixed roll cadence.

Watch the human-like bot after its three Catch rolls in seed 1. Twice
it runs sideways and gets back in range with only 10 or 11 ticks left.
On the third roll it runs straight back, gets there with 38 ticks of
the recorded opening left and lands the finisher. The return route
matters even when you get the timing right.

These controls are deterministic. Only the two duel bots varied across these
seeds. Reaction time measures the interval from a recent action to a pick.
For a continuous shooter that mostly describes the attack cycle. None of the
bots reads pixels. The stock Torque reference gave the human bot three wins,
81.1 s mean time, 213.1 taken and five deaths. Its move set and arena differ.

Run the comparison from the repository root with the machine governor active.

```sh
node tools/bosses/numbers.mjs --jobs=1 --timeout=900 --boss=spar --bots=duel,humanduel,orbit,hug,kite,turtle,sparpress,sparroll --seeds=1-3 --quit=9600 --game-flag=--tell-zones=off --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --out=build/spar --feel-out=build/spar/feel.json --label=spar
```

The feel summaries are in `evidence/bosses/n38-first-spar.json` and
`evidence/bosses/n38-return-spar.json`. The counters for the second table
come from each run's `boss_fight`, including `moves` and `brain`.

### Practising the high return

The zero breaks above hide a risk. Turtle never reaches the second phase.
Start there with `--phase=2` and watch the corner of the shield. Keep
guard up through the opening Drive and in seed 1 you lose 2.4 health.
The next stroke looks like Knock until the stripe lifts. Keep holding
and Catch takes 18. Wait through the lift, roll across the drop and
come straight back to swing. In the comparison film the human-like bot
on the right eats two of these before getting the third at 14.25 s.

Try the same third exchange in both phases. Human-like seed 1 starts
both gathers at tick 185. The held plate changes drawing at 205 while
Knock stays low. Knock hits at 219 and Catch at 246. Learn the low
timing first, then wait when you see the stripe rise. Counting from
the drawing change alone gives you just 14 ticks to answer Knock.

**Low plate, guard just after the plant. High plate, roll as it drops.**
The first flash of the low plant at 209 is early. A fresh guard parries
for eight ticks. Face him and raise it from 212 through 219, holding
until contact. A failed raise needs 18 ticks down to rearm. On the high
side the plant is at 233. Roll across as the plate tips, before it lands.
The first two ticks of a roll are exposed. A free roll started at 244
is just in time for the contact at 246. These are simulation ticks for
this close exchange. Drive has travel time, so read its approach.

These are separate 40 s trials. Damage is a mean. Breaks, deaths,
openings and finishes are totals across seeds 1-3.

| Style | Down /3 | Taken | Deaths | Guard breaks | Parry | Roll | Finishes |
|---|---|---|---|---|---|---|---|
| turtle | 0 | 290.4 | 6 | 24 | 0 | 0 | 0 |
| humanduel | 1 | 133.2 | 2 | 0 | 20 | 11 | 31 |

For `evidence/bosses/n38-guard-spar.json` use the batch command above
with `--bots=turtle,humanduel`, `--quit=2400`, `--label=n38-guard`,
separate output paths and `--game-flag=--phase=2`. Count guard breaks
from each run's `boss_fight.brain.guard_breaks`.
