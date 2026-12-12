# General Krump, the finale boss: moveset

Target: `pof/games/gtai/art-direction/targets-2026-11-05-bosses/img/boss_finale_krump.jpg`. The loud,
vain human general in a powered command suit with a glass cockpit and medal-shaped armour. Built
on the reactive-boss engine (`docs/bosses/brain.md`), designed with `--boss-brain=on --duel-kit=on
--stance=on`. Rows: `project/data/tables/bosses.json` `krump`; his own numbers:
`project/data/tables/krump.json`; code: `project/features/bosses/krump/`.

Play it: `node tools/dev/run.mjs arena --windowed --timeout=900 -- --rigs --boss=krump --boss-brain=on --duel-kit=on --stance=on --boss-cam`
(`--phase=3` starts at the last stand).

## The fight in one paragraph

Two parts. The SUIT is big, and distance from it is never safe: the medal shield on its front
turns Rivet's own rounds back at him, a kiter gets a jet dash, a shield charge down a lane locked
ahead of him and airstrikes, a turtle gets the megaphone, a hugger the backhand and the stomp.
The way in is the blade, the punish window after each of his blows (the shield drops) and his
back. At 20 % he EJECTS: the suit stays on the floor as cover and the general fights on foot, small,
faster than Rivet's walk, with sabre combos and a pistol. He is a coward: he hops out of the first
swing aimed at him and lunges at the whiff. Parry the lunge and he breaks.

## What answers what (no floor hazards: every answer is a blow or a move of his body)

| Rivet does | The suit answers | The general answers |
|---|---|---|
| kites, shoots from range | the shield returns the rounds; jet dash in; `shield_charge` led down his path; `airstrike` | `sidearm` down a led lane; dash in; `sabre_lunge` |
| circles | `backhand` (170 degree sweep, led), `megaphone` cone (wide), the strafe cuts him off | `sabre_back` (wide), the strafe |
| turtles behind the guard | `megaphone` and `stomp` break the guard | `sabre_lunge` breaks it |
| hides behind cover | `airstrike` comes over it; he walks round | he runs round (7.4 m/s) |
| hugs his back | `backhand` (two beats: the second catches a roll's end), `stomp` (a ring round him) | `sabre_back`; he turns at once |
| rolls through everything | `fist_jab` -> `fist_cross` -> `stomp`: the stomp's ring catches the roll's end; `stomp` punishes `roll_end` | `sabre_cut` -> `sabre_back` -> `sabre_lunge`; the lunge punishes `roll_end` |
| whiffs a swing | `fist_jab` at once | he dodged it: `sabre_lunge` or `sabre_cut` at once |
| reloads | - | `sabre_lunge` at once |

## The medal shield (`KrumpShield`, krump.json `shield`)

A round of Rivet's that would meet the shield (his radius + `reach_m`, inside `arc_deg` of his
facing) never reaches him. It flies back as a small enemy round toward where Rivet is heading
(`lead_k` of his velocity over the flight), for `damage`. It is a quick blow: a roll passes it,
the raised guard deflects it (and a round the guard sent back goes through the shield), a change
of direction dodges it. The shield is DOWN during every recovery (the punish window: the medal
drops to his side and turns dark), during a stance break, and for good once he ejects. His back is
always open. `KrumpHook` (station file `arena_stations/krump.json`) steps it after the boss hook.

## Airstrikes (`airstrike`, `KrumpStrikes`, krump.json `strikes`)

A heavy told ring placed where Rivet is heading (`lead_s`), not on the suit; fixed for the whole
tell, so a step out dodges it; it ignores cover. Its weight is close to nothing until Rivet kites
or hides. In phase 2 (`barrage`) each call walks `extra` more shells along his path, `every_s`
apart, each with its own `tell_s` ring. A shell lands once and is gone: nothing stays on the floor.

## The last stand (`KrumpMoves.phase_entered`, krump.json `general`)

He lands `eject_m` behind the suit; the wreck is a solid box (`wreck_m`). His body shrinks to
`radius_m`, his brain block is swapped for `general.brain`. The dodge (`general.dodge`): when Rivet
starts a swing within `reach_m` and the dodge is off its `cd_s`, he hops `m` metres back and to a
side over `s` seconds; no blow starts during the hop. The swing whiffs (the `whiff` opening), and
`sabre_lunge` / `sabre_cut` punish it. The second swing inside the cooldown connects.

## Stance

`stance` block on the row (designed with `--stance=on`): blades drain it 1.6x, guns 0.5x, a hit in
a punish window 1.5x, a parry takes a fixed 16. A break opens the finisher (`finish_hp` 18).
With `--stance=off` nothing breaks and the fight is the same blows without parries.

## Body

`KrumpBodyView`: the suit has its own generated sheets since n38 (`KrumpSuitSheet`, see the n38
section: walk, attack poses, stagger, wreck), the brass medal shield carried on his arm (it drops and
darkens when it is down, flashes cream when it turns a round or a blade), megaphone rings down the cone.
The general on foot has his own generated sheets since n37 (`KrumpGeneral`,
`krump/art/krump_general_walk.png` and `krump_general_fence.png`, provenance in
`steam/ai-provenance/2026-12.jsonl`): peaked cap, walrus moustache, epaulettes, medals and a
cavalry sabre, walking with the blade low; in the duel he is drawn en garde, in the cut, in the
lunge (held through its punish window) or in the parry, whichever `KrumpGeneral.row` reads from
the fight. Brass and olive are his own colours; every danger mark is
vermilion. The portrait crest already existed (`PortraitBook`).

## Measured (2026-12-06, commit 164eda0f4, 10 seeds each, bots only)

`node tools/bosses/numbers.mjs --boss=krump --seeds=1-10 --styles=duel,kite,orbit,turtle,hug --quit=10800 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on`
(180 s cap; "taken" counts the returned rounds too; a win = Krump down with no death of Rivet's).

| style | wins | Krump down | length | his hp taken | Rivet hp lost / min | deaths | beyond 12 m | longest idle |
|---|---|---|---|---|---|---|---|---|
| duel | 9 / 10 | 10 / 10 | 83 s | 100 % | 59 | 0.1 | 0.6 % | 1.9 s |
| duel, `--stance=off` | 6 / 10 | 10 / 10 | 113 s | 100 % | 55 | 0.4 | 1.1 % | 1.9 s |
| kite | 0 / 10 | 0 / 10 | 180 s (cap) | 40 % | 125 | 3.2 | 17 % | 2.1 s |
| orbit | 0 / 10 | 0 / 10 | 180 s (cap) | 41 % | 115 | 3.0 | 4.5 % | 2.2 s |
| turtle | 0 / 10 | 0 / 10 | 180 s (cap) | 6 % | 423 | 10.7 | 5 % | 3.0 s |
| hug | 10 / 10 | 10 / 10 | 130 s | 100 % | 18 | 0 | 0.3 % | 1.8 s |

Duel per fight: 34 blocks, 1.6 parries, 2.7 stance breaks, 2.7 finishers, 4.9 openings punished, 21
chains, 3.5 dodges by the general. Kite per fight: 185 rounds turned back, 112 of them hit (3 hp
each); picks by habit over 10 fights: kite 90, hide 77, orbit 97. No script error in any run.

## The backhand's second beat (`KrumpEcho`, krump.json `echo`), added after the table above

The first table's hug row was the missed target: the hug bot rolled through every blow at his back
and was safer than the duel. The backhand is now one told blow with two beats: `after_s` into its
active window the arm whips back through the same cone at `reach_k` times its range (the wide cone
is outlined from the tell's first frame). A roll through the first beat ends inside the second:
its i-frames are over and no new roll is ready. Quick tier: 14 hp, the raised guard takes it for
`guard_drain` and no hp, a parry of the first beat cancels it.

Re-measured, 10 seeds each, all flags on, 180 s cap:

| style | wins | Krump down | length | his hp taken | Rivet hp lost / min | deaths |
|---|---|---|---|---|---|---|
| hug | 0 / 10 | 3 / 10 | 175 s | 81 % | 125 | 2.9 |
| duel | 5 / 10 | 10 / 10 | 111 s | 100 % | 107 | 1.3 |

The second beat lands 15.9 times a hug fight and never on the duel bot (it blocks 7.0 of them).
The hug is no longer safer than the duel. But the duel bot fell from 9 / 10 to 5 / 10, and every
death is in the last stand: once it dies there (a lunge it stood to parry and missed breaks its
guard and lands in full) it respawns at the hub and dies again every 20-25 s. Five seeds end with
no death in about 85 s, five spiral. The suit phases read the same as before in both groups (same
backhands, stomps, breaks), so the cause is the last stand's lunge against this bot, not yet
proven. Tried and thrown away: the second beat with the shared chip and drain (4 / 10) and a
blockable lunge with a 60 guard drain (0 / 3: the bot then blocks it and its guard breaks on the
second). Open: the lunge's parry timing for a charge, and a respawn that does not feed the spiral.

## n37 (2026-12-10 night): what changed, and why

Everything below is under `--boss-brain`; with the flag off the sim is the base's.

### He stands on the floor (`KrumpGait`, `KrumpFloor`, `KrumpPose`, krump.json `gait`)

`KrumpGait` is a meter stepped in `KrumpMoves.tick` (never hashed, never writes the sim): the leg
cycle advances by the metres covered over the sheet's drawn stride (suit 1.3 m a frame at 8 m a
cell, general 0.68 m), a jet dash / shield charge / dodge hop / lunge is AIR (no leg cycle, the
body lifts and leans, the shadow stays down) and lands in a SKID, a stop brings the lifted foot
down. `KrumpFloor` draws the contact shadow, footfall dust and fading sole marks, take-off and
landing dust, skid streaks, and the suit's jets (amber). `KrumpPose` throws the body with each
blow: coil back through the tell, forward past the feet in the active window, home in the
recovery; the stomp rises and lands flat; a broken stance slumps him; a hit he takes knocks him
back. The grounding number is in the boss telemetry: `moves.gait` against `moves.gait_was` (the
old view over the same travel).

### Pressure and breath (`KrumpTempo`, krump.json `tempo`)

He presses for a burst of 2-4 blows (the general 2-3), then breathes for 1.3-2.0 s (1.0-1.6 s):
no blow starts, he gives ground to `back_m` and circles, steam off the suit's shoulders. Two hits
taken in a breath end it and he answers at once. A blow that takes 17 % of Rivet's health or
more, and a Rivet he has just destroyed, are followed by a gloat (2.6 s / 2.2 s, he stands and
crows; after a death it runs from the respawn), so one missed read is not followed by the next
blow in the same second and a Rivet back from the hub is not rushed.

### Fairness for a person (what the human bot died of at 22:00, and the answer)

| cause (measured, `boss_krump.hp_by` / `death_chains` in the telemetry) | answer |
|---|---|
| the lunge landed 58 % on the human bot and 0 % on the perfect one: it crossed up to 8 m at 20 m/s, 24 ticks of travel against a parry window of 8, so only a raise timed to the arrival worked | it is a fencer's lunge now: launched from 2.5-5 m at 30 m/s, at most 8 ticks of travel. The rule a person learns: parry the launch |
| the backhand's second beat struck a Rivet the first beat had already struck: 25 hp for one missed quick tell | the whip back is for whoever slipped the first beat (`KrumpEcho`: skipped when the first beat landed) |
| the stomp could only be walked out of (3 m in under a second from his feet): a roll's i-frames ended inside its 0.2 s window | its window is 0.05 s: a roll timed on the slam passes it (a roll at random is still caught: it punishes `roll_end`) |
| strings of 4-5 blows inside 6 s with no gap over 2 s | the breath above |
| on foot he answered with the SUIT's reactions: `fist_jab` on a wind-up, the megaphone on a reload, a shield charge on a sprint | `general.brain.reactions` (his own: the lunge on a reload) replace the row's at the eject |
| a suit with its back to the parade wall ejected him behind it; he lunged out through it and could not be reached (one fight in five never ended) | `KrumpLanding`: the spot behind the suit only when it is open floor, else round the suit |

### The last stand is a fencing bout (`KrumpFence`, krump.json `fence`)

On foot and inside `far_m` (4.5 m) he does not run at Rivet: he advances, retreats and steps
round him in single steps (0.9 m in 0.13 s, a plant of 0.12 s between them), holding 2.2 m.
Beyond it the shared mover runs and dashes him in. Rivet's swings get three answers in a fixed,
learnable order: the first is hopped out of (the dodge, cooldown 2.6 s) and his lunge or cut
answers the whiff; a swing begun while the dodge is on its cooldown meets his blade (the parry:
0.35 s in which nothing reaches his front, sparks, cooldown 3.5 s) and the riposte is the
picker's own cut, told like any blow; the swing after that lands. His back is never covered.
The lunge is on a 5 s cooldown and the last stand begins at 27 % of his health (was 20 %): the
duel is long enough to have turns.

The held beat (`KrumpBeat`, krump.json `beat`, one row per phase): a cut or back-cut is
sometimes held at the top of its tell (0.07 s before it falls, 0.2-0.35 s, the blade tip glints
cream), then thrown at the place it locked. A raised guard still blocks it and a player who
waits for the cut can parry it; a parry timed off the tell's usual length alone misses its
window. He learns: a held cut that cost Rivet hp comes back more often, one that did not comes
back less (chance 0.15-0.6). Only parryable, blockable quick blows may be held (a test holds
the table to it). Tried and dropped (n37): the same for the suit's jab and cross; it cost the
human bot more (+10 hp a fight, jab hp 182 -> 206 over 10 fights) than the perfect one (+4).

### Cover, the hub and the eject (`KrumpSight`, `KrumpLanding`)

The arena's boxes stop bodies and rounds but not a blow's zone, and the stage pushes a body out
of a box by its nearest side. Three things followed, all gone under `--boss-brain`:
- He cut, jabbed and lunged THROUGH the hub's wall at a Rivet who had just come back from a
  death, and followed him along it. Now no blow of his starts while Rivet is out of sight
  (`seen.los_blocked`) except the two that go over cover by design, the airstrike and the
  megaphone; and after a second out of sight he stops hunting along the cover and falls back
  to the middle of the floor, facing Rivet. A Rivet who is off the floor behind cover (the
  hub) is not shelled or shouted at either, and is waited for at once.
- His dash, charge, hop and lunge (0.28-0.5 m a tick) went through the 0.6 m parade wall into
  the strip behind it. `KrumpLanding.stopped`: a step over 0.2 m that crosses a box is undone
  (a walk still slides round cover; a body that starts inside a box is left to the stage).
- A suit by the wall ejected him behind it. `KrumpLanding.pick`: the spot behind the suit when
  it is open floor in sight of Rivet or of the floor's middle, else the first such spot round
  the suit, else 2.5 m past Rivet.
For the bots only: `BossBot` walks a respawned Rivet straight at the floor's middle, into the
hub's wall (x 5..19), and stays there; `KrumpMoves.threat_away` hands it `KrumpSight.route`
(the box end from which the middle is in sight) so the bot leaves the hub as a player does.
After the eject he takes 50 ticks to land and draw before his first blow on foot.

## n38 (2026-12-11 night): the suit answers Rivet, tells with its body, and pays perfect defence

Everything below is under `--boss-brain` (nothing in the sim moves with it off); the floor zones are off by default
there (`--tell-zones`), so the body is the tell.

### The suit's own body (`KrumpSuitSheet`, art round `gtai-art/krump-n38`, 3 generated images)

Three sheets replace the war machine placeholder: WALK (5 facings x 4 frames, 288 px cells, soles on row 259), MOVES
(stomp, punch, sweep, bellow; 576 px wide cells so a full blow fits) and HURT (stagger, coil, wreck). The general sits in
the dome and the megaphone is on it, so the code-drawn cockpit is gone; the medal shield is still drawn on his arm
(it drops and flashes). `KrumpSuitSheet.cell` picks the pose from the fight, and with the zones off the pose IS the tell:

| blow | tell (windup) | blow (active, held 10 ticks into the recovery) |
|---|---|---|
| jab, cross | the cocked fist (coil) | the punch |
| backhand | the shield arm flung out wide (sweep) | the sweep, then the arm whipping back (second beat) |
| stomp | the one-leg balance, the sole raised at Rivet, arms out | the slam (flat, dust ring) |
| megaphone | the general bellowing into the horn at the dome | the same, rings down the cone |
| shield charge | braced, weight back (coil) | the jets |
| airstrike | the bellow (he shouts the strike in) and the shell seen falling onto its spot | the burst |
| a stance break or a reel | the stagger, slumped | |

The wreck is the empty suit with its dome open. A Rivet more than the suit's radius north of it is drawn behind it.

On foot (`KrumpGeneral`, generated `krump_general_tells.png`): the cut and back-cut are told with the sabre raised over
his shoulder (the held beat holds it there, glinting), the lunge by the crouch with the point aimed, the sidearm by the
pistol aimed; before n38 every wind-up was drawn en garde.

### Zones off (`KrumpTells`)

Krump's own floor marks are zones and draw only when `BossTellView.zones_shown()`: the megaphone's rings marching
down the cone during its tell, the backhand's second-beat outline, the shells' rings. Without them the shells are seen
falling onto a darkening ink shadow (the airstrike's own first shell too), the second beat is the shield arm whipping
back, and the megaphone's rings show only in the blast itself.

### The suit walks with weight and answers (`KrumpSuit`: `KrumpStride`, `KrumpWindup`; krump.json `stride`)

- WEIGHT: the suit's velocity eases toward what it wants (`accel_mps2` 6 up, `brake_mps2` 10 down): a turn is a curve, a
  stop a plant. The breath (KrumpTempo) and the landing of a jet dash go through it too.
- CUT-OFF: it walks at where Rivet will be when it could get there (his velocity x the time, at most `lead_s` 0.8 s).
- GEARS: inside `stalk_m` 7 it stalks at 0.6x, sliding toward the side Rivet circles to; a Rivet moving away faster than
  1.5 m/s gets a surge (1.35x); otherwise it strides.
- ROOM: cover within `room_m` 2.5 of its skin pushes its walk and breath off it (it does not fight pinned to the wall).
- THROUGH A TELL: the jab and the cross name their own `aim_lock_s` in `duel_rows` (0.25 / 0.22 s), which KrumpDuelRows
  honours over the global `aim_lock_at_windup`; until that lock the aim tracks Rivet and the suit shuffles in at 2.4 m/s
  toward a Rivet beyond 0.8 of the blow's reach, and it DROPS the blow (back to its walk; the row is ready in 0.5 s) when
  Rivet gets beyond the blow's max_m + 1 m moving away. The led backhand and megaphone (`windup.led`) are unlocked on
  their first tick and turn with Rivet until their own locks (0.25 / 0.4 s before the blow), no step-in. After a lock
  nothing moves (d8). The stomp, charge and airstrike keep the freeze at their tell's start.

The suit is in a blow most of the time against a duellist (about 22 blows in 35-40 s), so most of what a player sees
of gap 2 is in the tells: the fist tracking and shuffling in, the horn and the arm following him round.

### Defence pays (`KrumpReel`, `KrumpMedal`; krump.json `stride.reel`, `stride.medal`)

- THE REEL, the suit's equivalent of the parried lunge: a parry of the cross or the backhand (the arm is batted wide), or
  a stomp whose window closed on Rivet's roll i-frames without landing, the roll begun 0.8 s or more after the one
  before (a read, not spam) and in front of him, knocks the suit down for 1.4 s (the stagger pose), once per 6 s. A free
  window, no damage factor.
- THE MEDAL turns a blade too: through each of the suit's blows (tell and active window) a Rivet within 2.5 m of its skin
  inside 140 degrees of its facing cannot hurt it; his swing clangs off the medal (it flashes). Trading into the tells
  does not pay; the openings are the gaps between blows, the recoveries (the medal drops), the breath (he vents), a reel,
  a stance break and his back.

### Defence buys time; a failed read throws Rivet clear (n38 c9)

- A parried suit blow leaves the suit's arm batted wide: no blow of his for 0.6 s (`stride.reel.parry_beat_s`); a reel
  is followed by 0.6 s more (`after_s`). On foot a parried sabre buys the same beat (c10). No damage factor.
- The suit's landed blows throw Rivet out of reach (`knock_m` in `duel_rows`, the shared BossKnock): jab 1.2 m, cross and
  backhand 2 m, megaphone 3 m, stomp 3.5 m. A parried or rolled blow throws nothing. A missed read costs time and
  spacing, so the defender who reads him wins fastest.
- THE HELD SLAM (`KrumpSlam`, `stride.slam`), the answer to the gun at his feet: when 0.07 s of a stomp's tell is left
  and a Rivet who has not swung a blade for 2 s is already rolling in front inside the ring, the raised foot stays up
  0.3 s more (told by the body: the sole stays up) and his roll's i-frames are spent when it falls. A roll on the slam,
  or a walk out of the ring, passes as before.

### The general bats a point-blank gun aside (`KrumpDeflect`, krump.json `fence.deflect`)

When Rivet fires from within 3 m of the general's front (the stage's shot count rising this tick: a player's gun and the
bots' alike), the blade bats the gun aside: Rivet's rounds still that close are knocked away, his gun cannot fire for
0.7 s, the blade covers the general's front for 0.3 s (the parry pose and sparks) and the riposte cut follows (it
punishes `whiff`); once per 3 s, never mid-blow or mid-hop. The first point-blank round lands: the stage makes, flies and
lands it inside one tick, before any hook runs.

### A Rivet wedged out of his sight (KrumpHook `HUNT_TICKS`)

A Rivet out of his sight for 3 s while on the floor (not at the hub) is hunted: KrumpSight's home becomes Rivet's spot
and he walks round the cover to him (a duel bot wedged between the wreck and a crate stalled a fight for 2 minutes while
he waited in the middle of the floor).

### Measured (night n38, bots only, all flags on, 180 s cap)

After c9 (six seeds, `evidence/bosses/n38-c9-krump.json`): human bot 61.8 s, 129 hp, 5 deaths in 6; perfect duel bot
55.7 s, 18 hp, 0; hug 0/4 downed, 4.75 deaths. Before c9 (the c7 build):

Ten seeds: human bot 55.3 s, 133 hp, 0.8 deaths a fight (base) -> 58.0 s, 136 hp, 1.0; perfect duel bot 63.7 s, 18.7 hp,
0 -> 58.3 s, 24 hp, 0 (`evidence/bosses/n38-final10-krump.json`). Two seeds: hug 156 s, 2.5 deaths -> 177 s, 3; kite
0/2 downed, 8 deaths -> 0/2, 10; orbit 0/2, 7 -> 0/2, 8 (`evidence/bosses/n38-final-krump.json`).
