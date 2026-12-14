# Night n40: the owner's verdict (2026-12-14)

The owner approved **every recommended choice** on the n40 page (https://claude.ai/artifact/HEDSDzsLaLmLo9FeNJ11vi, built from `C:\Users\kazda\kiro\gtai-n40\page\lanes.json`), asked to ship n40 to main and to resolve the follow-ups during the day. "Approved" below means: do what the recommendation says. Where a recommendation says "play first" or "judge by hand", nothing changes until the owner plays; do not tune it.

## Calls for the whole night

1. Already on main: the n39 look (on by default since n39) more than doubles the worst frames in the boss arena. Measured on a quiet machine tonight: King duel p99 10.9 -> 24.9 ms, draw calls 645 -> 720. City and gauntlet are unchanged.
   **Approved:** Turn the look off in the arena now and give gfx one cycle to find the cause; the first suspect is the per-actor ContactHatch material breaking batching.
2. Not behind a flag: the King's four big bust sheets now import uncompressed (same pixels; +55 MB in the pack). This cut his opening stutter from 66 to 31 ms together with a flagged warm-up.
   **Approved:** Keep it; the pack size can be won back later with a smaller sheet.
3. Main's one-frame hitches, night on or off: a robot wave arriving (now 32-51 ms with n40, was 58-96), the King's opening (now 31 ms), the ground effects redraw (26-48 ms).
   **Approved:** Give the rest to one lane on a night with no new features: build each rig a few frames ahead or reuse it from a pool.
4. More parked cars per street segment. Souls (Dent's throws) and squad (cover at cars) both say the street, not their logic, is now the limit.
   **Approved:** Yes, as a vehicles-lane row change next night.

## Bossart (`n40-bossart`)

1. A braced boss goes dark iron for as long as the brace is up (often several seconds). It says "stop streaming" on the body, but a boss that is dark for long stretches loses some of his paint.
   **Approved:** Keep; if it reads as gloomy in the hand, take the iron from 0.85 to 0.6 and keep the glance flashes.
2. Torque drawn over Rivet while he tells in a clinch. It shows his tell and hides Rivet's head for those ticks (a depth cheat).
   **Approved:** Keep; the tell is the information the player needs at that moment.
3. Kronk stamps both feet into his slam stance on the hitch (a step cue and a footfall kick). One more beat on the "move now".
   **Approved:** Keep.

## Duel (`n40-duel`)

1. Should Torque's shove punish a gun-hugger harder? Today it costs the frame-perfect hugger about one life a fight, and Torque still loses 65-70 % of his hp in 150 s. Every other boss kills that bot 3-8 times.
   **Approved:** Keep it mild, as the n37 call said ("keep guns weak and the hugger result"). Play him once, standing at arm's length firing; if the shove is readable and still feels too cheap, shorten its cooldown (3 s), not its damage.
2. Is the shove's tell readable by hand? The tell is 0.25 s from the guard: sparks off his forearms, a half-step rock back, the tuck. That is short on purpose: a longer tell lets the bot's 18-tick read roll it, and the exploit stays free.
   **Approved:** Play it. If you cannot learn it, give it its own pose (bossart) before you lengthen it.
3. Servo under `--n40=on` beats the person-like bot in both string arms (0/2 won in 150 s, 6-7 deaths).
   **Approved:** Keep 3/3/4 (your n37 call) and judge Servo by hand. If he is too hard, answer it through his breath or the sustained spin, not hp.

## Foes (`n40-foes`)

1. Do the drawn slumps and wrecks read as 'open' and 'dead' at your play zoom?
   **Approved:** Keep them; if a slumped kind hides behind Rivet, scale its down card up, not a floor mark.
2. Do the eight new sounds read as their kinds? Nobody could listen.
   **Approved:** Play waves 2-6 with sound; a wrong one is one row's pitch in audio_cues.json.
3. A new attack per kind?
   **Approved:** Not before you have played the four once.

## Gfx (`n40-gfx`)

1. Rain from wave 8 to the end of the run (day, then dusk, then rain).
   **Approved:** Keep it.
2. Shop fans for the n39 dusk too (they exist only under --look-n40).
   **Approved:** Ship them with it: the fog discs were the worst frame of that place.
3. A rain place in the city (a chase or a free-roam night).
   **Approved:** After you have played the gauntlet one.

## Impact (`n40-impact`)

1. Warm the kills in the game's own fights (quest 1, prologue, roam) by default?
   **Approved:** Yes, with the rest of n40; it only changes when files load.
2. The boss perfect beat without white rings, the answer as the one star.
   **Approved:** Keep it; play the King and Kronk once and say if the parry feels too quiet.

## Roam (`n40-roam`)

1. Souls in free roam keep quest 1's story locks? With every soul free, one press wipes a fight.
   **Approved:** Keep the locks.
2. A wanted-3 street fight has no end while he stands his ground (16-31 officers a minute); he must run to get out.
   **Approved:** Keep it and play one: fight or flee is the point of wanted 3.
3. No repair while hunted: he heals only with no fight open and no cop seeing him (the gauntlet's wave rule, no value changed).
   **Approved:** Keep it.

## Souls (`n40-souls`)

1. Dent throws a parked car from up to 12 m, with teal brackets on the car he will take.
   **Approved:** Yes as is.
2. Tonnage's answer reaches the attacker (one paid dodge hit four cops on film).
   **Approved:** Yes: defence must pay; if too strong, a stagger at range instead of damage.

## Squad (`n40-squad`)

1. The ring measured lower under n40 (both-sides at 9 m 0.18 -> 0.13, likely scatter). Does the street still feel surrounding?
   **Approved:** Play the umbrella; if not, compare with --squad-n40=off.
2. The turtle answer is a split, not a circle (two runners at a time).
   **Approved:** Keep it if standing behind the guard feels punished at play speed.

## Vehicles (`n40-vehicles`)

1. The chase presses harder now, through the police's own driving.
   **Approved:** Play three chases at wanted 2-3; if too much, one cruiser at wanted 2 (MAX_CARS), not damage.
2. The box never happens: the flank cannot outpace a sedan.
   **Approved:** Bring a cruiser in from a side street ahead of him rather than making cruisers faster.
3. Dusk falls mid-play in every city mode during a chase, quest 1 included.
   **Approved:** Keep it; a quest beat that must stay in daylight can name --sky-n39=day.

## Day follow-ups (2026-12-14)

What the approvals ask for that needs no hand play, done on main during the day:

1. The n39 look off in the boss arena; gfx finds why it doubles the arena p99 (first suspect: the per-actor ContactHatch material breaking batching).
2. Shop light fans ship with the n39 dusk (out from under `--look-n40`).
3. Kill warm-ups in quest 1, the prologue and free roam by default.
4. The box: a cruiser enters from a side street ahead of Rivet (cruisers stay as fast as they are).
5. More parked cars per street segment (a vehicles row change).
6. Main's one-frame hitches: the robot wave arrival and the ground effects redraw (build each rig a few frames ahead or reuse it from a pool).

Waiting for the owner's hand: Torque's shove (mild; a 3 s cooldown only if it feels cheap), Servo's strings, the slumps and the eight sounds, the quiet boss parry, the wanted-3 fight, the ring, the chase pressure, the iron brace. A rain place in the city waits until the owner has played the gauntlet one; a new attack per foe kind waits until the four have been played.
