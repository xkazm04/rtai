# Latch, the turnstile

A ticket checker with one sprung gate for an arm. **Turn the first stroke aside and
the rest of the combination belongs to you.** Walk into the plate swinging and the
spring winds faster. His unguarded back is what you want to see.

This is a dev drill. It uses the arena's Rivet, guard, stance, finishers, camera and
bots. Only the spar scene installs the local boss table. There is no story encounter,
gauntlet slot or shipped boss ID. From the repo root, with the governor loaded, run

```sh
node tools/dev/run.mjs spar --windowed --timeout=300 --boss-brain=on --duel-kit=on --stance=on --tell-zones=off --ppm=64
```

Omit `--boss`. Add `--phase=2` to practise the return. The drill starts eight metres
apart on the cleared pit floor. Respawns use Rivet's starting mark. The prototype
has no floor tells even if debug zones are enabled.

## What to watch

The stand-in is the generated **shield_robot** set in
`project/features/characters/art/view/`. The striped lip, tank on the back and
full push give the same character three different silhouettes. Latch uses the
pitched cards at the carrier's normal scale. Only the drawn shoulder turns to load
the swing. His feet still track you. Read the shape first, then the plant.

| Stroke | Body tell | Commitment at 60 Hz | Answer |
|---|---|---|---|
| Knock | The broad face comes in tight to the chest. He rocks back. | 33 ticks, last 9 fixed. Short straight check, 82 degrees. | Parry at the snap or cross the shoulder after he plants. A block leaves him the next beat. |
| Hinge | A quarter turn shows the thin edge. He swings it across both shoulders. | 36 ticks, last 9 fixed. Broad sweep, 228 degrees. | Parry or roll through. A small sidestep stays in the sweep. If already clear, take his back. |
| Catch (`latch`) | He stands high and leans away. The door hangs there in violet before it drops. | 60 ticks, last 12 fixed. Heavy front, 108 degrees. | Wait through the extra beat, then roll across the drop. Neither block nor parry works. |
| Drive | Helmet down behind the slab. The whole body gets low and wide. | 36 ticks, last 9 fixed. The moving body has to reach you. | Cut across the locked line or parry on arrival. At range the plant is too early to parry. |

## Who owns the next beat

**Double** teaches pairs. Up close, a check opens into a sweep. Crowd him and he
can lead with the sweep and come back square. Drive buys entry and a short check
if you stay near him. He keeps walking through the recovery. Finish the pair and
he drops his guard for the recovery and a further 39 ticks of footwork. Two hits
within 36 ticks of each other since his pick can shorten that gap to 18. They
cannot remove the recovery or rewrite a link.

**Catch** starts at the 55% line. The first close phrase can start edge first,
hang high on the return and snap shut on three. Guarding through tells or rolling
repeatedly can bring the hold forward. The same tilt that looked like a quick
check is now a full lift. The height and colour change before the release.

On a successful answer the shield folds sideways, the phrase ends and the
ordinary stance finisher is available for up to 72 ticks. Face Latch, stay in
reach and start a fresh melee swing. The shared finisher can end the opening
early. Even if you miss the swing you already cancelled the next stroke.
Hitting the braced front buys little and cannot stun him. The back, the spent
breath and the fold give full purchase.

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
