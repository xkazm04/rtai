# n38-core journal (Claude Opus 5.5), 2026-12-12 00:18 - 10:00

Lane: the shared follow-ups (respawn distance, one push-share mechanism, boss camera drawn height, the brain
seeing bot shots, feel-gauge numbers for the owner's gaps) and the cross-boss regression at 03:30, 06:30 and close.

## Design note

**The problem as I see it.** My lane is engine work the four boss lanes stand on, so the problem is less "one
bad fight" than "five fights measured and played on a floor that lies to them":
- After every death Rivet walks ~98 m back from the hub (King: ~10 s of walking per death, a third of the screen
  empty plaza). Every number with a death in it (ttk, dead time, far share, idle share) carries that walk.
- Two half-mechanisms for "a heavy body is not batted about by a blade": King's `Fighter.shove_k` (scales only the
  melee blow's initial shove) and Kronk's `FightShove.mass_k` (scales rounds, HitLink's knock and the melee
  slide). Neither covers the other's paths; Servo and the Krump suit slide under fists at full strength.
- BossCam keeps a fixed 4 m of a boss's top: Kronk (drawn ~8 m) loses his head and arms, which is where gap 1's
  body tells live.
- The brain's `seen.shooting` reads `arena.gun.shots_fired`; every shooting answer (Krump's gun knock, Torque's
  gun-hugger) never fired in bot numbers. Cause to be verified in code before the fix.
- The feel gauge has no number for gap 2 ("stands idle while Rivet is in reach", "loses a Rivet who runs") nor
  for gap 4's stun-lock ("being hit and cannot answer").

**Candidates.**
- Respawn: (a) move the arena's hub per fight (data per boss arena record); (b) a boss-brain hook that, on the
  tick of a death, moves Rivet to the first open spot 20-25 m from wherever the boss is now; (c) a fixed respawn
  point per arena record. (a)/(c) put him 20-25 m from where the boss *started*, not where he is; the King
  fights his way 60 m down the boulevard. Chose (b): it follows the boss, needs no data per arena and stays
  brain-only.
- Push share: (a) keep both and multiply (what the merge did); (b) keep `FightShove.mass_k` (dictionary by id);
  (c) one field on the body, `Fighter.shove_k`, read by all three push paths, set each tick from a new table
  `boss_body.json` (per boss, per phase override). Chose (c): one number on the body that every pusher reads, the
  data in one table I own, and no lane-local setters left.
- Camera: a drawn height per boss in the same table, read by BossCam in place of the 4 m constant; when it cannot
  fit the screen the top wins over the 3 m ground margin (the body tell is the point of gap 1).

## Cycles

### C1, 00:18-01:15: the four engine follow-ups in one green commit

Design idea: everything my lane owns is plumbing the boss lanes stand on; land it all together, test each piece
by its own number, then film.
- Measuring lesson first: my first baseline call ran in this worktree while I edited it; four of its six runs
  loaded half-written scripts (18 000 SCRIPT ERRORs). The base is now measured from a clean detached worktree
  of `int-n38` (`../n38-core-base`, removed at close) with only the telemetry files (BossGaps, BossFeel's shot
  count, `--quit-on-down`) copied in, so base and branch read the same gauges.
- `--quit-on-down=120` (dev, BossQuitBot): a won King fight is 3 650 ticks, not 18 000. Same defeat tick
  (3528) as the full-length run.
- Respawn (`BossRespawn`), push share (`BossBody`, `boss_body.json`), camera drawn height (`BossCam` +
  `drawn_h_m`), the brain seeing bot shots (`BossBrain._shot`), the gap gauges (`BossGaps`), the regression
  table (`tools/bosses/regress.mjs`). Decisions in docs/decisions.md.
- Premise checked for the shots: the dev arena's Rivet fires Gloria through `CombatArena.rivet_fire`'s legacy
  path (no `GunHand`; `StageGuns` is only made by quest 1), so `GunHand.shots_fired` stays 0 for every bot and
  `RivetRead.shooting` never fires. The brain now also reads the stage's own count.
- Servo 0.17 and the Krump suit 0.19: no n37 measurement exists for them; the share falls with the footprint
  (0.35 x (1.1 / r)^2 from King; the same rule gives Kronk 0.11 against his measured 0.12).
- Unit: 40/40 on the touched suites. Lint green after gdformat, JSON canonical, a debt line for dev/bosses.

### C1 measured and filmed, 02:05-02:25

Base (`n38-core-base`, int-n38 + the gauges, seeds 1-2, zones off) is in `evidence/bosses/n38-core-base-*.json`; the table
is `node tools/bosses/regress.mjs --labels=n38-core-base`. What the new gauges say about the base:
- **Torque against a kiter: lost target 92 %.** Out of his reach he does not follow (gap 2 in its purest form);
  his hugger keeps him in a 4 s lock ten times in two fights (gap 4). Kronk's kiter: 4.4 s locks; Servo's
  kiter 3.6 s (his long bands count the kiter as in reach).
- Idle in reach: King 7 %, Krump 11 %, Servo 15 %, Kronk 32 %, Torque 35 % (humanduel). Kronk and Torque
  stand most while they could strike.
- The King/Servo base lock figures came from the first lock definition (any hit stream; a King chasing a kiter
  read as 11 "locks"); the band rule was added at 01:30 and copied to the base worktree mid-Servo. Read the
  King/Servo base lock column as an upper bound.

Films (zones off, `gtai-masters/n38/core/`):
- Respawn, King, human bot, seed 1 (death at tick 1549 in both): before he respawns at the hub and 8 s later is
  still at the plaza's edge with the King alone on screen; after he is back 22 m off and trading blows in 5 s.
  Clearly better; it is the change a player would feel first.
- Kronk at 64 px/m: before his face and lights sit under the boss bar; after his whole trunk shows under it.
  Better; the crane mast's tip still touches the bar.
- Servo push share (probe rows, metres he travels away from Rivet in the 10 ticks after each hit): 0.31 m a hit
  -> 0.003 m a hit (34.8 m of 92.8 m travel was being pushed). Kronk unchanged (0.021 -> 0.017, same 0.12).
  In the film the rack no longer skids onto the dumpster under a string. `ground.mjs` cannot see this for
  Servo/Kronk/King (their cards report no walk sheet; it is Torque's tool), so the probe proxy is
  `recoil.py`-style arithmetic, written into this entry, not a tool.

Gauge fix: the lock now needs Rivet inside one of the boss's attack bands (rounds from out of reach are a chase).

### The `--tell-zones` audit (code read + stills of every tell in the c1 takes, zones off)

Shared drawing code is clean: `BossTellView` asks `zones_shown()`; `BossTellEdge` is only drawn through it and
through `servo_draw`; `BossView`'s fallback draws the body disc and facing line; `BossParryFlash` and the stance
bar are body/HUD marks. No shared fix was needed. The boss folders' own floor paint with the zones off (for the
boss lanes; not touched here):
- **Kronk** (`kronk_draw.gd`): the storm lurch's landing ring from the crouch's first tick (vermilion, a floor
  zone); the pull's rings running down the fan; the stuck magnet's "hit me" ring (cream, on the floor round the
  magnet: a state marker, seen in the 64 px/m take at 12 s).
- **Krump** (`krump_draw.gd`): the megaphone's rings marching down the cone; each told shell's filling ring (a
  shell from above has no body to tell, so this one may be the honest exception); the backhand's second-beat cone
  outline (`BossTellView.outline`, drawn outside the view's gate).
- **Servo** (`servo_draw.gd`): the mark ring and the lock ring of his own telegraphs (`tells()`), the saw ring
  of the bay hop, the carpet lane, the drones' dive line and blast ring. In the stills at 32 px/m none of them
  showed for his rotor rows; the pad slam / hop / carpet frames were not in this take.
- **King**: no floor paint during tells in the stills; `king_shock` is the landing's aftermath (after the blow),
  not a tell.
- **Torque**: none found in code (`torque_*_fx.gd` are strike and state FX on the body).
Seen in every still at 32 px/m: with the zones off the bodies are small (King ~60 px, Servo's rack ~170 px
wide but flat); the wind-up pose is what has to carry the tell, and only Kronk at 64 px/m reads from across
the screen.

### Cross-boss regression 1 (03:20, `n38-core-0330`, branch at 787e4290b; base = `n38-core-base`)

humanduel, hug, kite; seeds 1-2; zones off; `--quit-on-down=120`. `node tools/bosses/regress.mjs --labels=n38-core-base,n38-core-0330`.

### humanduel

| boss | label | downed | ttk s | taken | deaths | picks/min | entropy | react t | dead>=2s | idle in reach | lost (of free out-of-reach ticks) | lock s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| king | n38-core-base | 2/2 | 61.0 | 152 | 2 | 30.0 | 3.11 | 7.7 | 4% | 7% | 5% of ?t | 1.33 |
| king | n38-core-0330 | 2/2 | 54.2 | 145 | 2 | 31.6 | 3.10 | 7.7 | 0% | 6% | - | 1.53 |
| servo | n38-core-base | 2/2 | 81.9 | 225 | 3 | 33.6 | 2.98 | 14.9 | 0% | 15% | - | 1.82 |
| servo | n38-core-0330 | 2/2 | 60.4 | 183 | 2 | 33.3 | 2.91 | 10.9 | 1% | 22% | - | 2.00 |
| torque | n38-core-base | 2/2 | 84.0 | 251 | 4 | 37.3 | 2.51 | 13.4 | 5% | 35% | 15% of ?t | 2.87 |
| torque | n38-core-0330 | 2/2 | 66.9 | 182 | 2 | 37.8 | 2.33 | 10.5 | 3% | 25% | - | 2.87 |
| kronk | n38-core-base | 2/2 | 73.9 | 174 | 2 | 29.6 | 2.69 | 10.4 | 2% | 32% | 14% of ?t | 1.33 |
| kronk | n38-core-0330 | 2/2 | 64.0 | 179 | 2 | 31.4 | 2.52 | 12.6 | 0% | 30% | - | 1.15 |
| krump | n38-core-base | 2/2 | 55.5 | 169 | 2 | 32.5 | 2.81 | 6.9 | 0% | 11% | - | 1.68 |
| krump | n38-core-0330 | 2/2 | 60.6 | 174 | 3 | 30.5 | 2.81 | 8.6 | 2% | 37% | - | 2.00 |

### hug

| boss | label | downed | ttk s | taken | deaths | picks/min | entropy | react t | dead>=2s | idle in reach | lost (of free out-of-reach ticks) | lock s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| king | n38-core-base | 2/2 | 148.3 | 269 | 4 | 28.3 | 3.45 | 54.1 | 5% | 9% | 20% of ?t | 2.12 |
| king | n38-core-0330 | 2/2 | 172.3 | 356 | 4 | 25.5 | 3.53 | 63.0 | 1% | 5% | 44% of ?t | 2.07 |
| servo | n38-core-base | 2/2 | 203.1 | 408 | 6 | 31.8 | 3.01 | 58.0 | 1% | 16% | - | 2.00 |
| servo | n38-core-0330 | 2/2 | 181.9 | 327 | 5 | 31.6 | 2.86 | 66.0 | 0% | 11% | - | 2.00 |
| torque | n38-core-base | 2/2 | 180.2 | 30 | 0 | 34.5 | 2.37 | 42.8 | 4% | 12% | - | 4.00 |
| torque | n38-core-0330 | 2/2 | 174.0 | 60 | 0 | 35.9 | 2.40 | 39.9 | 3% | 15% | - | 3.53 |
| kronk | n38-core-base | 2/2 | 199.5 | 425 | 7 | 27.1 | 2.71 | 59.4 | 1% | 18% | 17% of ?t | 1.97 |
| kronk | n38-core-0330 | 2/2 | 172.5 | 367 | 5 | 29.1 | 2.45 | 55.8 | 0% | 13% | - | 1.20 |
| krump | n38-core-base | 2/2 | 156.0 | 239 | 5 | 28.3 | 2.82 | 60.9 | 9% | 8% | 100% of ?t | 2.37 |
| krump | n38-core-0330 | 2/2 | 154.3 | 261 | 5 | 29.2 | 2.79 | 60.9 | 7% | 11% | - | 2.00 |

### kite

| boss | label | downed | ttk s | taken | deaths | picks/min | entropy | react t | dead>=2s | idle in reach | lost (of free out-of-reach ticks) | lock s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| king | n38-core-base | 2/2 | 135.8 | 144 | 0 | 21.2 | 3.27 | 64.6 | 0% | 3% | - | 2.65 |
| king | n38-core-0330 | 2/2 | 135.8 | 144 | 0 | 21.2 | 3.27 | 64.6 | 0% | 3% | - | 2.65 |
| servo | n38-core-base | 1/2 | 237.1 | 263 | 4 | 28.4 | 3.14 | 58.6 | 1% | 14% | - | 3.57 |
| servo | n38-core-0330 | 2/2 | 222.4 | 264 | 4 | 28.6 | 3.08 | 62.8 | 0% | 10% | - | 2.38 |
| torque | n38-core-base | 2/2 | 207.4 | 65 | 0 | 34.6 | 2.71 | 49.1 | 2% | 26% | 92% of ?t | 2.40 |
| torque | n38-core-0330 | 2/2 | 196.0 | 89 | 0 | 35.2 | 2.65 | 49.7 | 2% | 25% | - | 2.42 |
| kronk | n38-core-base | 1/2 | 233.8 | 245 | 3 | 22.9 | 2.57 | 73.3 | 1% | 26% | 15% of ?t | 4.40 |
| kronk | n38-core-0330 | 2/2 | 221.8 | 264 | 4 | 24.2 | 2.62 | 72.0 | 0% | 26% | 100% of ?t | 1.92 |
| krump | n38-core-base | 0/2 | - | 381 | 12 | 18.8 | 2.23 | 85.1 | 7% | 25% | - | 1.58 |
| krump | n38-core-0330 | 0/2 | - | 386 | 13 | 21.1 | 2.40 | 77.4 | 1% | 8% | - | 1.75 |

Reading it:
- The respawn shortens every human-bot fight but Krump's (ttk King 61 -> 54 s, Servo 82 -> 60, Torque 84 -> 67,
  Kronk 74 -> 64; Krump 56 -> 61 with one more death). Fewer walks back, so the out-of-reach ticks almost
  vanish ("lost" is `-` = no free out-of-reach tick at all; base had 350-620 a fight, mostly the walk back).
- Torque against the kiter: base lost 92 % of his out-of-reach free time; now he has none. His instant layer
  answers the kiter's shots (instant n 0 -> 18; the hugger 0 -> 25): the brain seeing bot shots switched on
  answers that were dead in every n37 number. The hugger pays twice as much (taken 30 -> 60 hp) and his
  longest lock falls 4.0 -> 3.5 s.
- Idle in reach rises for Krump (11 -> 37 %) and Servo (15 -> 22 %). It is not that they stand more: before,
  Rivet's blade pushed them about and the gauge counted the slide as movement. The honest number is the new
  one, and it says the suit stands still a third of the time Rivet is in his reach.
- King's kite rows are identical to the base: no death, no shoot reaction row, and the legacy Gloria rounds do
  not shove (FightShove only moves `GunHand` rounds), so nothing of this branch reaches that fight.

### C2, 03:25-03:45: why a boss stands while Rivet is in his reach

Design idea: gap 2's "stands idle while Rivet is in reach" has three different causes that need three different
fixes; a number that names the cause tells each boss lane which lever to pull, and keeps me off their folders and
off x-react's tracking layer.
- `BossGaps.idle_why` / `feel.mjs` `idle_why`: each idle-in-reach tick is `gap` (the picker's gap after a blow),
  `cooldown` (every row for that distance cooling down) or `free` (a row was free, nothing started).
- humanduel, seeds 1-2, branch (`n38-core-c2`):

| boss | idle in reach | gap | cooldown | free | the lever |
|---|---|---|---|---|---|
| Krump | 37 % | 43 % | 56 % | 0 % | more rows or shorter cooldowns at close range, footwork in the gap |
| Kronk | 30 % | 95 % | 0 % | 5 % | footwork in the gap (his heavy_gap after a heavy blow) |
| Torque | 25 % | 21 % | 0 % | 78 % | his own script holds a free row: the pick is held, not missing |
| Servo | 22 % | 41 % | 58 % | 0 % | as Krump |
| King | 6 % | 100 % | 0 % | 0 % | fine |

  Torque's 78 % "free" is the surprise: with a row ready and Rivet in its band he starts nothing for 473 ticks
  over two fights. For the x-tells lane: look at what holds his pick (`holds_pick`, the turn gate) while
  Rivet stands in reach.
- Unit 10/10 on test_boss_gaps.

### C3, 03:45-04:30: the game's own gun locked every boss but Kronk

Design idea: item 4 asked that a bot's shot read exactly like a player's. The premise behind it is wider than the
brain's read: the dev arena's Rivet fires the legacy `combat.json` Gloria (no `GunHand`), but quest 1 and the
gauntlet fire the table Gloria (`GunHand`, FightShove, HitLink). So I measured the duels with the game's gun
(`--weapon=gloria`, the gunplay station's existing switch) instead of trusting the arena's.
- Found: every table-Gloria round's FightShove flinch puts a short stun on the boss body, and BossHook dazes the
  fight on every new stun. Hug bot, seeds 1-2, `--weapon=gloria`, base: King dazed 271 times and landed 1-2 blows
  a fight, 0 deaths; Servo 397 dazes, **0 blows**; Krump 290 dazes, **0 blows**; Torque 382 dazes, **0 blows**
  (kite 420, 0). Kronk alone shrugs (his own shrug_s 0.4). With the gun a player actually holds, holding the
  trigger stun-locks four of the five bosses: gap 4 at its worst, invisible in every arena number since n7.
- Candidates: (a) drop FightShove's hold on a boss body; (b) scale the hold by shove_k; (c) generalise Kronk's
  shrug: under the brain a stun shorter than `shrug_s` does not daze. Chose (c): one daze rule for every stun,
  Ohm's bolt and the electro gun still daze, Torque (Rivet's size, full shove) is protected too, and it is one
  data key per boss in `boss_body.json` plus one changed line in BossHook (still 299 lines).
- After (`n38-core-c3fix`, the same runs): dazes 0 on all four; blows landed King 22-23, Servo 33-40, Krump 20-25,
  Torque 1-6 (hug) and 10-14 (kite); the hug bot dies 2-4 times a fight instead of never. Torque's kite fight
  goes from 0 hp taken to 136.
- Film `c3_gun_lock_before_LEFT_after_RIGHT.mp4` (King, hug bot, table Gloria, zones off): left the King twitches
  in place through every wind-up and Rivet stays at full health (rivet hp min 100 over 25 s); right he swings,
  his actives run 279 ticks against 78, and Rivet goes down.
- Not changed: the arena still fires the legacy Gloria by default. Call for the owner: measure and play duels
  with `--weapon=gloria`, the gun the game hands Rivet.
- Unit (`--changed`, 3545 tests reached through BossHook): all pass. Scenarios (`--changed`, 50): all pass, digests unchanged (brain-only).

### 04:40-04:50 checks after C3
- Other table guns against Torque's hugger, seed 1: the hand cannon (heavy, 103 shots) puts no stun on him at all
  (its knockback is a knockdown, which FightShove leaves alone); the shotgun and the electro gun runs fired 0 shots
  in the dev arena (GunplayHook's telemetry then fails on a null gun at quit: not mine, noted for the gunplay owner).
- Blades: `--boss-blade=electro_baton` and `katana` (BossBladeBot, `--loadout=pistol`) gave the same fight to the
  tick and 0 stuns on the boss: the baton's long stuns (45/45/90 ticks on the duel chain) never reach a boss body
  here, so I could not reproduce a baton lock. Left for x-defence's poise work if a player finds one.
- Spawn kills: the shortest life after a near respawn in every 0330 run is 25 s (Krump kite, 1500 ticks); no
  death came within seconds of a respawn, so 22 m does not drop Rivet into a hazard.
- feel.md: how to measure with the game's gun.

### C4, 04:55-05:10: what zoom shows a body tell (a film for an owner call, no code)

Design idea: gap 1 asks the body to tell, but at the arena's 32 px/m a boss is 60-170 px tall; I filmed the same
Krump fight (humanduel, seed 1, zones off) at 32 and 48 px/m to show what a duel zoom would buy before anyone
builds one. `c4_krump_32_LEFT_48_RIGHT.mp4`: at 48 px/m the suit's gun arm, stance and stride read; at 32 they are
a silhouette. A dynamic duel zoom in BossCam was considered and not built: the arena's mouse aim reads the
dev view's own px/m (`session.live.px_per_m`), so a camera that zooms by itself would break a human's aim in the
play pass. It is a call for the owner.
- From the same stills: the Krump suit's drawing reaches ~4 m above his feet at 32 px/m, not the 7 m I first set
  (`SUIT_CELL_M` 8 x 0.9 counted empty cell). `boss_body.json` krump `drawn_h_m` 7 -> 4.5 (view only).

### C5, 05:00-05:10: every lane measures 4-5x faster after the merge
`tools/bosses/numbers.mjs` now passes `--quit-on-down=120` by default (`--full-length` plays on to `--quit`). A won
King run was 18 000 ticks of which ~3 600 were the fight; every number the tool prints stops at the defeat already
(the brain's ticks, the feel gauge), so only the post-defeat empty floor is cut. The regress table also shows the
idle-in-reach causes.

### C6, 05:00-05:45: `--duel-zoom`, a camera that closes in on the duel (experiment, default off)

Design idea: C4's film showed the body tells read at 48 px/m and not at 32; the reason not to build a zoom was the
dev arena's mouse aim. Its own `set_zoom` keeps the HUD and the aim on the screen's px/m, so a camera that zooms
through it is safe. `DuelZoom` (new) eases the zoom to 48 px/m while Rivet is within 14 m of the boss and back to
the player's zoom past 28 m (BossCam's own lean band), 0.5 px/m a frame, never out from a closer zoom the player
chose; a zoom set by hand becomes the base. View only, flag `--duel-zoom` (off by default).
- Film `c6_duel_zoom_off_LEFT_on_RIGHT.mp4` (Krump, humanduel, seed 1, the same sim both sides): with it on the
  suit's arm, stance and stride are readable through the whole exchange. Seen as well: with the boss at the floor's
  top edge the floor clamp keeps him at the top of a zoomed screen and two thirds of it are empty floor below
  (the clamp is BossCam's n9 rule, not changed); and Krump's backhand cone outline is drawn with the zones off
  (`krump_draw`, listed in the audit).
- Unit: test_duel_zoom 4/4, the BossCam suites green.
- The base with the game's gun is in (`n38-core-basegun`, all five, three bots): the humanduel numbers match the
  legacy base within noise; the hug and kite rows are the stun-locked fights (picks/min 56-68, the tells cut short).

### Cross-boss regression 2 (06:30, with the game's gun: `--weapon=gloria`; base = int-n38 + gauges with the same gun)

The legacy-gun regression is not re-run at 06:30: nothing since 03:30 changes a legacy-gun sim (the shrug acts only on stuns, which the legacy Gloria never makes; the rest is view, telemetry and tools). The close run checks that. `node tools/bosses/regress.mjs --labels=n38-core-basegun,n38-core-0630gun`

### humanduel

| boss | label | downed | ttk s | taken | deaths | picks/min | entropy | react t | dead>=2s | idle in reach | lost (of free out-of-reach ticks) | lock s | idle why % gap/cd/held/free |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| king | n38-core-basegun | 2/2 | 61.9 | 150 | 2 | 30.0 | 3.06 | 8.1 | 3% | 6% | 9% of ?t | 1.33 | - |
| king | n38-core-0630gun | 2/2 | 54.4 | 131 | 2 | 32.0 | 3.08 | 7.0 | 0% | 6% | - | 1.48 | 100/0/0/0 |
| servo | n38-core-basegun | 2/2 | 118.3 | 368 | 5 | 34.5 | 3.10 | 18.4 | 0% | 20% | - | 1.98 | - |
| servo | n38-core-0630gun | 2/2 | 62.7 | 153 | 2 | 34.0 | 2.83 | 13.6 | 0% | 20% | - | 2.00 | 35/65/0/0 |
| torque | n38-core-basegun | 2/2 | 93.4 | 274 | 4 | 37.1 | 2.54 | 14.6 | 5% | 35% | 15% of ?t | 2.87 | - |
| torque | n38-core-0630gun | 2/2 | 66.9 | 182 | 2 | 37.8 | 2.33 | 10.5 | 3% | 25% | - | 2.87 | 21/0/24/55 |
| kronk | n38-core-basegun | 2/2 | 70.5 | 170 | 2 | 30.6 | 2.63 | 12.1 | 1% | 32% | 15% of ?t | 1.18 | - |
| kronk | n38-core-0630gun | 2/2 | 59.8 | 159 | 2 | 34.2 | 2.38 | 11.9 | 0% | 26% | - | 1.12 | 94/0/6/0 |
| krump | n38-core-basegun | 2/2 | 59.0 | 180 | 3 | 33.4 | 3.02 | 9.7 | 0% | 16% | - | 1.68 | - |
| krump | n38-core-0630gun | 2/2 | 60.6 | 174 | 3 | 30.5 | 2.81 | 8.6 | 2% | 37% | - | 2.00 | 44/56/0/0 |

### hug

| boss | label | downed | ttk s | taken | deaths | picks/min | entropy | react t | dead>=2s | idle in reach | lost (of free out-of-reach ticks) | lock s | idle why % gap/cd/held/free |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| king | n38-core-basegun | 2/2 | 134.1 | 15 | 0 | 68.2 | 3.45 | 64.4 | 0% | 52% | - | 1.07 | - |
| king | n38-core-0630gun | 2/2 | 146.3 | 338 | 6 | 29.5 | 3.39 | 52.6 | 1% | 6% | 44% of 119t | 2.43 | 100/0/0/0 |
| servo | n38-core-basegun | 2/2 | 169.0 | 0 | 0 | 68.3 | 2.79 | 22.0 | 0% | 60% | - | 1.00 | - |
| servo | n38-core-0630gun | 2/2 | 189.4 | 345 | 6 | 30.7 | 2.89 | 68.0 | 0% | 12% | - | 2.22 | 41/59/0/0 |
| torque | n38-core-basegun | 2/2 | 159.8 | 0 | 0 | 109.8 | 2.33 | 72.0 | 0% | 66% | - | 1.60 | - |
| torque | n38-core-0630gun | 2/2 | 175.7 | 42 | 0 | 36.0 | 2.38 | 42.9 | 2% | 13% | - | 3.15 | 44/0/13/44 |
| kronk | n38-core-basegun | 2/2 | 205.3 | 395 | 7 | 27.5 | 2.75 | 57.3 | 1% | 19% | 23% of ?t | 2.80 | - |
| kronk | n38-core-0630gun | 2/2 | 170.6 | 332 | 5 | 28.9 | 2.46 | 60.9 | 0% | 9% | - | 1.97 | 91/0/9/0 |
| krump | n38-core-basegun | 2/2 | 129.6 | 0 | 0 | 44.9 | 2.53 | 22.0 | 1% | 57% | - | 1.95 | - |
| krump | n38-core-0630gun | 2/2 | 150.8 | 258 | 5 | 29.1 | 2.73 | 58.2 | 7% | 14% | - | 2.38 | 25/75/0/0 |

### kite

| boss | label | downed | ttk s | taken | deaths | picks/min | entropy | react t | dead>=2s | idle in reach | lost (of free out-of-reach ticks) | lock s | idle why % gap/cd/held/free |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| king | n38-core-basegun | 2/2 | 134.1 | 5 | 0 | 55.7 | 3.57 | 76.0 | 1% | 60% | - | 4.73 | - |
| king | n38-core-0630gun | 2/2 | 134.1 | 145 | 0 | 22.4 | 3.49 | 63.7 | 1% | 4% | - | 2.70 | 100/0/0/0 |
| servo | n38-core-basegun | 2/2 | 172.4 | 4 | 0 | 66.1 | 2.93 | 67.2 | 0% | 68% | - | 2.02 | - |
| servo | n38-core-0630gun | 1/2 | 208.2 | 264 | 4 | 28.6 | 3.20 | 62.6 | 1% | 11% | - | 2.55 | 47/49/4/0 |
| torque | n38-core-basegun | 2/2 | 198.3 | 0 | 0 | 87.0 | 2.83 | 59.9 | 1% | 60% | - | 2.93 | - |
| torque | n38-core-0630gun | 2/2 | 196.5 | 136 | 1 | 35.0 | 2.69 | 47.9 | 4% | 26% | 58% of 182t | 2.50 | 31/5/11/54 |
| kronk | n38-core-basegun | 2/2 | 210.4 | 188 | 2 | 24.2 | 2.76 | 69.5 | 0% | 26% | 21% of ?t | 1.95 | - |
| kronk | n38-core-0630gun | 2/2 | 202.9 | 203 | 3 | 23.8 | 2.73 | 71.8 | 0% | 24% | 100% of 1t | 1.62 | 29/7/64/0 |
| krump | n38-core-basegun | 0/2 | - | 387 | 13 | 21.2 | 2.26 | 86.6 | 1% | 17% | - | 1.73 | - |
| krump | n38-core-0630gun | 0/2 | - | 366 | 13 | 20.0 | 2.13 | 84.3 | 2% | 12% | - | 1.73 | 50/48/2/0 |

Dazes and blows landed by the boss, two fights each (base | 06:30):

| boss | hug: dazes / blows | kite: dazes / blows |
|---|---|---|
| King | 539 / 3 -> 0 / 45 | 529 / 1 -> 0 / 22 |
| Servo | 794 / 0 -> 0 / 73 | 791 / 1 -> 0 / 49 |
| Torque | 764 / 0 -> 0 / 7 | 850 / 0 -> 0 / 24 |
| Kronk | 0 / 78 -> 0 / 67 | 0 / 49 -> 0 / 50 |
| Krump | 580 / 0 -> 0 / 45 | 47 / 39 -> 0 / 34 |

Reading it: with the gun the game hands Rivet, a player who holds the trigger point blank took 0-15 hp from King,
Servo, Torque and Krump in a whole fight on the base; now he takes 42-345 hp and dies 5-6 times against all but
Torque. That is gap 4's "constant offence wins" in its purest form, and it was invisible in the arena's numbers.
Torque's hugger still pays little (42 hp, 0 deaths): his own hold (`held`/`free` 13 %/44 % of his idle-in-reach)
is the next lever, for the x-tells lane.

### C7, 06:30-06:50: the zoomed duel is framed, not pinned to the floor's edge
With `--duel-zoom` on, BossCam lets the view run `DuelZoom.OFF_FLOOR_M` (4 m) past the fight's floor. Before, the
floor clamp kept a duel at the floor's top edge at the very top of a zoomed screen with two thirds of it empty floor
(C6's film); after, the pair sits in the upper third with the wall and the yard beyond in view
(`c6_duel_zoom_11s.png`; the c6 film is re-cut from this build). Off by default, view only. Unit 14/14 (BossCam
suites, DuelZoom).

### C8, 06:50-07:00: the push number as a tool (`tools/bosses/recoil.mjs`)
ground.mjs reads drawn feet and sees only Torque; `recoil.mjs <take dir>` reads the body from any take's probe rows:
per hit, the metres the boss travels away from Rivet in the next 10 ticks (moves toward him count 0, overlapping
windows once). Re-measured with it: Servo 0.351 m a hit, 43 % of his travel being pushed -> 0.068 m a hit, 18 %
(0.19 of before, his 0.17 share); Kronk 0.044 -> 0.037 m (unchanged share). **Correction:** my C1 figure
"0.003 m a hit" summed signed motion, so his own steps toward Rivet cancelled the slide; 0.068 is the honest one.
- Krump suit with `recoil.mjs` (humanduel, seed 1, 1200 ticks): 0.36 m a hit, 44 % of his travel pushed -> 0.043 m,
  8.5 % (his 0.19 share). King (the respawn takes): identical to the tick before the death (0.052 m a hit, the
  throne-car phases); after the respawn the branch reads 0.338 m a hit against 0.159 on the base. The profile is a
  decaying shove in both, larger on the branch; the code path for a blade's shove on King is unchanged (0.35 in
  `_strike`, no other scale on the arena's legacy gun), and the branch's fight after the respawn is a different
  fight (more downs: 40 DOWN ticks after hits against 26; more close exchanges). Not explained tonight; listed as
  an open point, not claimed as a regression or a gain.

### Cross-boss regression 3 (close, 07:20, `n38-core-close`, legacy gun, as 03:30)
Every number of all 15 bot x boss rows is identical to `n38-core-0330` (downed, ttk, taken, deaths, the feel
gauge): nothing after 03:30 changes a fight with the arena's legacy gun, as predicted. The idle-why column is new
(it was added after 03:30). `node tools/bosses/regress.mjs --labels=n38-core-base,n38-core-0330,n38-core-close`.
The report could not be written to REPORT.md (the harness refuses report files from a sub-agent); it is the
lane's final message.

### Close, 07:20-08:00
- Full unit suite: 6547 passed, 3 failed, 2 skipped. The 3 are the known DLL ones (`test_city_cop_fire`
  bit-exact native, `test_city_police_run` x2), not mine.
- Full scenarios: 71/71 ran ok; `rig_stress`'s time budget was not judged (the machine never went quiet in 5 min:
  9 builders), digests unchanged.
- Full lint: all 22 checks pass over 3235 GDScript files.
- The base worktree `../n38-core-base` is removed. `evidence/bosses/n38-core-c4-*-torque.json` are the C3/C4 weapon
  checks (hand cannon, shotgun, electro gun, electro baton, katana), committed for the record.
- Final take: Servo, human bot, seed 2, the whole fight at 32 px/m, zones off, with the near respawn at 40 s.
