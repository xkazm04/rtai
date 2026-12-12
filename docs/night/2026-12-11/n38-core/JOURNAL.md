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
