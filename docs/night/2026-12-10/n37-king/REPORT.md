# n37 lane KING: report

Branch `n37-king` on base `df26dcc87` (`int-n37`), slot `gtai-wt/n37-king`. Two builder sessions: Claude Fable 5.2
from 21:59 to about 02:40 (it died on a rate limit with its work committed), then Claude Opus 5.5 from 06:30 to the
close. Everything below is under `--boss-brain` (the duel). With the flag off the King's sim and his look are the
base's: the scenario digests hold, and the render layer is gated on the duel being armed.

## How the fight plays now, against 22:00

**Grounding.** At 22:00 his card (one drawing per facing) stood bolt upright and slid. That held through the 16 m/s
dash, the 15 m/s charge and the slam's 6 m leap. The walk cycle ran under him while Rivet's blade shoved him. The
throne-car slid straight at Rivet whichever way its nose pointed, and snapped its nose round at every tell.

Now on foot he has mass. He gets up to speed, brakes, slows as he arrives, plants into a tell and stumbles out of
the charge. His figure leans into his travel on a spring that rocks back when he stops. The dash and the charge are
a bounding run with dust at each footfall, the slam is a hop with a landing, and a shove is a braced skid. Rivet's
blade moves him a third as far as it did, and the car not at all. He jumps down from the throne in 0.7 s; it was a
1.4 s float.

The car now has a heading and a speed of its own. It goes where its nose points, steers, slows for a corner,
reverses off a Rivet under its bumper, and slides when it turns hard at speed. It squats, dives and rolls over its
painted wheels and leaves tyre dust and marks; the spin draws a circle on the street.

Still weak: the wheels cannot turn (they are painted walls), and his pose itself never changes.

**Agility.** At 22:00 he walked in, strafed and dashed in a straight line. Now he also:
- sidesteps across a swing Rivet winds up in his face (once per 5 s);
- runs a cut-off at where a circling or backing Rivet will be;
- hops round a guard held up in his face;
- backs off in each breath, and the charge comes back in from there.

Session 2 found that he had no way round his own stalled car. After Rivet died and respawned 98 m down the
boulevard, the King stood pressed against the wreck for 14 s, dashing in place, until Rivet had walked all the way
back. Now he walks round the car and meets Rivet halfway.

**Intelligence.** At 22:00 the human bot met `press_jab`, `press_jab_b` and `duel_slam` in 79 of 89 picks on foot:
one string on repeat. Now:
- he fights in bursts of three (four at the end) and breathes between them;
- the string has two endings: the slam says "leave the ring", the crush says "parry or step out", and it breaks the
  guard;
- he remembers how each blow was met and re-weights it, and a parried jab turns his answer to the next wind-up into
  the slam;
- each phase owns its reactions: the car answers with the car's rows; on foot a reload in his face gets the slam,
  a whiff the crush, a sprint the charge;
- the car shunts whoever stands on its bumper;
- against a Rivet who circles him, his tells on foot are aimed where Rivet will be when the blow lands (session 2).

**Interactivity.** At 22:00 a hit on him showed as a small rig shove, and a boss blow only took Rivet's health. Now:
- every hit rocks him and knocks coins off his chains;
- a stance break spills a purse, sags him and circles coins over his crown; on the car it stalls the car under smoke;
- a parried plate is knocked off its line and he reels;
- the worn car sheds its running-board riders;
- his landed blows throw Rivet: 0.6 m for a jab, up to 4 m for the ram.

The fight has an arc: the hunt on the car, the court's bursts, and a last stand with a second slam, a roar and steam.
His defeat is a beat (he reels, sinks and topples) instead of a one-frame pop to a heap.

**Visual design.** At 22:00 his blows were zones on the street; his body showed none of them. Now his press plates
are thrown on pistons:
- the jab punches one out;
- the crush draws both back and drives them through;
- the slam raises both over his crown and brings them down;
- the charge holds one out in front.

In the sweep HE turns: his card runs once round its facings with the plates whipping round him. No new art was
generated.

## Numbers

Duel flags on (`--boss-brain --duel-kit --stance`), seeds 1-3, every bot run fresh on the final build. Baseline
`n37-base` (22:05, `evidence/bosses/n37-base-king.json`) -> final (`evidence/bosses/n37-final-king.json`).

| bot | downed | ttk s | taken | deaths | picks/min | entropy bits | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |
|---|---|---|---|---|---|---|---|
| humanduel | 3/3 -> 3/3 | 67.1 -> 61.4 | 152.1 -> 143.2 | 3 -> 3 | 32.1 -> 28.8 | 2.593 -> 3.134 | 71/22/29/4 -> 66/13/30/4 |
| duel | 3/3 -> 3/3 | 54.1 -> 58.8 | 17.2 -> 25.1 | 0 -> 0 | 36.6 -> 31.6 | 2.582 -> 3.245 | 68/24/24/0 -> 65/19/29/2 |
| orbit | 3/3 -> 3/3 | 148.7 -> 144.3 | 54 -> 90 | 0 -> 1 | 24.6 -> 22.9 | 3.429 -> 3.532 | 95/39/97/0 -> 73/46/85/3 |
| hug | 3/3 -> 3/3 | 172.8 -> 146.8 | 273.3 -> 252.7 | 6 -> 5 | 28.4 -> 27.6 | 3.305 -> 3.504 | 126/46/97/8 -> 103/35/82/10 |
| kite | 3/3 -> 3/3 | 153.9 -> 140.5 | 133.3 -> 150 | 2 -> 1 | 21.7 -> 20.7 | 3.262 -> 3.409 | 106/30/88/7 -> 83/33/76/3 |

"downed" is the King downed (Rivet wins). Rivet has 100 hp; "taken" counts across his deaths.

How the night moved them, in short:
- Session 1 lifted the entropy (2.6 -> 3.1) and gave the human bot a little less to take (152 -> 133). It also left
  the perfect parrier taking less than at the base (17.2 -> 13.6).
- Session 2's walk round the car brought the human bot back to 143 and the perfect duel bot to 25.1. It also halved
  the human bot's dead stretches of 2 s or more (8 -> 4).
- Session 2's led aim lifted every exploit style: orbit 75 -> 90 with its first death, hug 233 -> 253, kite
  123 -> 150.
- Intermediate files, all in `evidence/bosses/`: `n37-c2`, `-c4`, `-c7`, `-c12`, `-c16`, `-c17`, `-c18`, `-c20`
  (duel rows only are measured; the exploit rows are copies of c18), `-c21`, `-c22` (the reverted sweep) and
  `-c23` (orbit only).

Grounding number (`docs/night/2026-12-10/n37-king/ground.mjs` over a `king_film` probe, seed 1, the first ~17 s on
foot, 32 px/m): the share of moving ticks whose drawn figure does not show the kind of travel the sim makes (a shove
as a braced skid, a leap off the street, a run as a bounding run with a lean, a walk as stepping legs). "pops" are
ticks whose speed changes by more than 4 m/s.

| take | ungrounded | shove (unexplained / moving) | run | leap | walk | pops a minute |
|---|---|---|---|---|---|---|
| base (`df26dcc87`) | 0.641 | 196 / 196 | 87 / 87 | 106 / 106 | 23 / 254 | 81.9 |
| after cycle 1 (23:01) | 0.093 | 29 / 191 | 8 / 99 | 6 / 148 | 16 / 197 | 69.8 |
| session 1 final (02:36) | 0.133 | 35 / 161 | 13 / 124 | 2 / 54 | 14 / 144 | 66.7 |
| final build (94f1fa206) | 0.144 | 32 / 125 | 13 / 110 | 2 / 54 | 14 / 134 | 65.9 |

The takes are not the same 17 s of fight (the sim moved under them), so the classes' sizes differ. The base's
upright glide (0 of 87 run ticks and 0 of 106 leap ticks shown as such) is gone. What is left unexplained is mostly
Rivet's shove in the first ticks of a kick, and walk ticks at a turn.

## What landed (oldest first; commit times)

Session 1 (Fable 5.2):
- `69e66d7a0` 23:01 on foot he pushes off the street (mass, lean, bounding run, hop, skid, dust)
- `df294ed6b` 23:17 the throne-car drives on its wheels (own heading, no nose snap, sway, tyre marks)
- `42004f79b` 23:26 the duel on foot has strings, breaths and a second ending; he remembers what worked
- `f9a9bc145` 23:35 he sidesteps a swing and cuts off a circling Rivet
- `11d4d849c` 23:44 his blows show on his body (thrown press plates), and hits knock coins off him
- `f9892d900` 23:50 the throne-car shunts whoever stands by it, stalls when its stance breaks, and he leaps down
- `597f890d9` 00:02 the last phase is a last stand (a second slam, a roar, steam)
- `446e14960` 00:09 no placard arm beside his bust; his footfalls, landings and tyres are heard
- `e235bd241` 00:13 a parried plate is knocked off its line and he reels
- `893ff68cf` 00:16 his defeat is a beat; the duel's look stays behind its flag
- `430bc0927` 00:23 the slam is told by both plates rising over his crown
- `8ebec53db` 00:29 the car spins from its own heading; no tyre mark crosses the street
- `c07f101ad` 00:35 he fights in bursts of three and breathes between them (the rhythm now shows)
- `bdff33e73` 00:39 the worn throne-car sheds its running-board riders
- `6487e8f7d` 00:48 he flips a coin while he breathes (`14f233024`: journal times corrected)
- `03895869f` 00:50 straight down, his figure is not leaned; went in with its own test red, fixed in `2f4cf9d8f`
- `d610c8603` 00:56 he turns in the sweep (his card runs round its facings)
- `089b1c8f7` 00:59 down, he sways on his feet
- `cafb2c2f1` 01:05 his blows throw Rivet (BossKnock, opt-in per row)
- `338866567` 01:07 a thrown plate is heard
- `ce642ee03` 01:12 he goes round a guard held up in his face
- `662bcf2da` 01:16 his landings shake the print
- `78aa239c0` 01:31 he flips his coin over a beaten Rivet
- `edb3c50fe` 01:50 a blade does not bat him or his car about; this commit does not compile alone: its two shared
  lines are in `ac5f95cfa` 01:51 (`2ac1e23c0`: journal)
- `ca0e68463` 02:02 he jumps down from the throne in 0.7 s (it was a 1.4 s float)
- `ac893eb9c` 02:29 a parried jab turns his answer to a wind-up into the slam

Session 2 (Opus 5.5):
- `0ca6c9ff3` 06:31 journal, owner calls, and the dead session's numbers kept under their true name (`n37-c20`)
- `12a3d90fa` 06:55 he walks round his own car (no more 14 s pinned to the wreck after Rivet respawns)
- `14acb0b75` 07:30 the numbers of the walk round the car; a sweep against a circler tried and reverted
- `94f1fa206` 08:09 he aims where a circling Rivet will be (the orbit bot dies for the first time)
- the close-out commit: this report and the journal

Tried and reverted or dropped:
- A hit flash on his card through the rig's own tint: filmed at 64 px/m, nothing visible on the court's raw card.
  Removed.
- Pressing (no breath) after a broken guard: both string endings break the guard, so he breathed 0-3 times a fight.
  Removed; now only Rivet under 35 % health makes him press.
- A burst counted by chained blows only (cycle 3): most chains break, so the rhythm did not show. Replaced by a count
  of every blow between two breaths (cycle 12).
- `orbit` among the turning sweep's answers (session 2, cycle 22). Measured worse on the orbit bot (75.3 -> 66.7
  hp): the circler rolls out of the 4.2 m ring, and the sweep took the place of blows that land. Reverted
  (`evidence/bosses/n37-c22-king.json`).
- Gang turn-taking (the bodyguards holding back during his bursts): not built. It needs a hook in `BossHook`, which
  sits at 299 of 300 lines, and the bodyguards have 6 hp each and are gone in seconds.

## Shared edits (rule c)

| File | Why | Opt-in |
|---|---|---|
| `project/features/bosses/brain/boss_brain_moves.gd` | `hold`: a boss script holds the pick this tick (he brakes before a tell; no blow mid-step). The same lines lane n37-kronk added, byte for byte | default false |
| `project/features/bosses/brain/boss_knock.gd` (new), `boss_brain.gd` (3 lines), `boss_brain_row.gd` (1 line), `project/features/bosses/boss_attack.gd` (`knock_m`), `project/data/schemas/bosses.schema.json` (`knock_m`), `project/tests/unit/test_boss_knock.gd` | a landed blow throws Rivet | a row without `knock_m` throws nobody and hashes as before; only King's rows carry it |
| `project/features/combat/fighter.gd` (`shove_k`), `project/features/player/player_melee.gd` (one multiply) | a heavy body takes a share of a blade's shove | default 1.0; only the armed King sets it |
| `tools/debt/accepted.jsonl` | the dev film entry `project/dev/n37_king` (2 ledger lines) | - |
| `docs/bosses/brain.md`, `docs/decisions.md` | the `knock_m` row key; 11 DECISION lines | - |

Session 2 touched no shared file. The walk round the car and the led aim live in `king_detour.gd` and
`king_lead.gd`; the led aim listens to the fight's existing `attack_windup` signal.

King's own data: in `bosses.json`, new rows `press_crush`, `bumper_shunt` and `frenzy_slam`, plus `follows` and
`knock_m` on his duel rows. In `king.json` + schema: `stride`, the `car` drive keys, `rhythm`, `memory`, `steps`,
per-phase `reactions`, and `aim` (session 2).

## Flags, digests, tests

No new launch flag. The flag-off digests are unchanged: the scenario suite passes with every shared edit in. The
flag-on sim state grew: his stride, the car's drive, rhythm, memory, steps, the detour's chosen end, and the knock
once it has thrown him.

- Lint (`node tools/lint/lint.mjs`): all 22 checks pass over 3141 GDScript files.
- Unit, the full suite (`node tools/tests/run_unit.mjs`): 6283 passed, 3 failed, 2 skipped. The 3 are the known
  native-path failures below, failing as they did at cycle 13.
- Scenarios, the full suite (`node tools/tests/run_scenarios.mjs`): 71 passed.

Known and not mine: `test_city_cop_fire` (1 test) and `test_city_police_run` (2 tests) fail on a `PackedInt32Array`
index in the city sim's native path, because the slot's DLLs are older than the last `native/` commit.
`tools/godot/check.mjs` fails on any single King file on the base too (a class-cycle load order), so `quick.mjs`
ran with `--no-godot` all night.

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n37\king\`, best first; `frames.json` has one line each)

1. `final/full_fight_humanbot_bosscam.mp4`: the final build (94f1fa206), one whole human-bot fight, seed 1, boss
   camera, 59 s, 1 death. The car hunt, the court on foot, the last stand. After the death he walks out to meet
   Rivet; the rest is fought at the boulevard's west end (call 7).
2. `s2-detour/respawn_before_LEFT_after_RIGHT.mp4`: the 14 s after Rivet respawns. Left, he stands pinned against
   his own car; right, he walks round it and is trading blows by second 8. Stills: `s2-detour/respawn_*_1s.png`.
3. `final/grounding_before_LEFT_after_RIGHT.mp4`: grounding, the base against the final build, the first 17 s on
   foot. The upright glide becomes a lean, a bounding run with dust, a hop and landing, and a braced skid.
4. `s2-orbit/led_coin_toss_every_6_ticks.png`: against the orbit bot, the coin cone is laid ahead of the circling
   Rivet from the tell's first tick. He runs into it, rolls, and the coins land as the roll ends.
5. `c16-spin/sweep_spin_64ppm_every_2_ticks.png`: the turning sweep at 64 px/m. HE turns, and both plates whip round.
6. `c9-parry/parried_jab_64ppm.png`: the jab plate punches out, Rivet parries, the plate is knocked wide and sags.
7. `c11-slam/slam_64ppm_every_5_ticks.png`: the slam told by both plates rising over his crown.
8. `final/car_kingcam_32ppm.mp4`: the car phase (session 1's build; nothing in it changed in session 2).

## What did not work, plainly

- **He is still one drawing.** If the fight is still mediocre, it is here. The plates and the lean carry every
  blow; a player who looks at his face and arms sees them never move. No art was generated (the lane file said
  polish, not new sheets).
- **The exploit styles still finish their fights.** Each now loses more than a third of its health (orbit 90,
  hug 253, kite 150), which was the target, and orbit and kite die once each. But:
  - the orbit bot still wins all three fights;
  - his melee rows almost never reach a circler who stays outside 3-4 m (slam 1 in 27, jab 0 in 18);
  - the led aim helps his coin toss, not his hands.
- **A perfect parrier pays little (25 hp in 59 s).** The perfect bot reads the exact tell length, so no fair feint
  or delay can cost it. Making it pay needs a doctrine change (call 3).
- **The human bot wins every fight** (3 of 3, one death each, about 61 s). The target was about 2 of 3 with 1-2
  deaths in 60-100 s.
- **The fight moves to the west end after a death.** The walk round the car has a visible cost: the fight that
  follows is fought at the boulevard's west end, and in the final full-fight take a third to half of the screen is
  plaza for the last ~30 s. Before, he waited 14 s and the fight went back to his court. I judged the statue worse;
  the cure is the respawn distance (call 7).
- **The grounding number slipped a little.** Session 1's final take read 0.133 ungrounded; the final build reads
  0.144. The base was 0.641 and cycle 1's take 0.093. The extra unexplained ticks are walking, not runs or leaps.
- **Not heard, not filmed.** Every sound added (footfalls, landings, tyres, the plate's clang) was checked only as
  a difference in a film's audio track. Not confirmed on film: the plate shock on his landings, the steam of the
  last phase, the flank round a held guard.
- **Painted wheels; Rivet slides.** The car's wheels are painted and do not turn. Rivet has no pose for being
  thrown; he slides.
- **Process failures.**
  - Session 1's cycles were 5-30 minutes, not 60-90.
  - One commit went in with its own test red, and one does not compile alone (each fixed in the next commit).
  - Session 1 began the close-out at 02:30. It left a numbers file named "final" whose orbit, hug and kite rows
    were copied from an older run. Session 2 renamed it `n37-c20` and ran the real final numbers.
  - The session died on a rate limit at about 02:40, so 02:40-06:30 was lost.

## Calls for the owner

Game-play questions only, each with my recommendation (also in `calls.md` beside this report).

1. **His blows throw Rivet now (`knock_m`, 0.6 m a jab to 4 m the ram). Keep it, and on the other four bosses?**
   Recommendation: keep on King; play it before spreading it. It gives his heavy blows weight, and it also throws
   Rivet out of the follow-up, which makes the fight a little easier for a good player.
2. **Rivet's blade now moves him a third as far (and the car not at all). Right weight?** Recommendation: keep
   0.35. If hits on him feel dead in the hand, 0.5 is the next value to try (`king.json` `stride.shove_k`).
3. **A perfect parrier still pays little (perfect duel bot: 25 hp lost in 59 s on the final build; 17 at the base,
   14 after session 1).** The human bot wins every fight in about 61 s with one death (the brief aimed at about two
   in three). The perfect bot reads the exact tell length, so no fair feint or delay costs it anything. A parrier is
   only made to pay by a blow that can be neither parried nor walked out of for free, and the doctrine says every
   blow stays told and answerable. Recommendation: accept it for act 1's boss (he is the teaching duel), or allow
   one two-beat blow like Krump's backhand. Your call: it is a doctrine line.
4. **Bursts of three and a 1 s breath in which he backs off and flips a coin.** Recommendation: keep. If the
   breath reads as him giving up pressure, 0.7 s is the next value (`king.json` `rhythm.breath_s`).
5. **He sidesteps one swing in five seconds.** Recommendation: keep; if a whiff you did not cause feels unfair, make
   it once per 8 s (`steps.side.cd_s`) rather than remove it: it is his only dodge.
6. **Attack poses for his card (generated art).** Not done: the lane file said polish, not new sheets. It is the
   one thing that would lift the look most now. Recommendation: yes, as the next art job (3 cells x 5 facings).
7. **After a death Rivet respawns about 98 m from the King, at the boulevard's west end.** The King now walks out to
   meet him (he used to stand pinned to his own car for 14 s), but it is still about 10 s of walking per death, and
   the rest of the fight is fought near that end: in the final full-fight take a third to half of the boss camera's
   screen is plaza for its last ~30 s.
   Recommendation: in a boss fight respawn Rivet 20-25 m from the boss (the arena's respawn, shared by all five
   bosses, so not changed tonight).
8. **He aims his tells on foot where a circling Rivet will be when the blow lands (`king.json` `aim.orbit_lead_k`
   1.0).** The zone is drawn there from the tell's first tick. Recommendation: keep. If a circling player feels it
   as unfair, 0.6 is the next value; 0 turns it off.

## What I would do next

1. Attack poses for his card (generated, directed as the standing rule says): a slam cell with the arms up, a jab
   lunge, a stagger. The motion layer is ready to switch cells by blow style.
2. A melee answer to a circler that reaches him, for example the cut-off run chained straight into the crush, or a
   short lunge at the cut-off's end. Measure it on the orbit bot and the human bot, as tonight's A/Bs were (one of
   two tries tonight made it worse).
3. Rivet's respawn 20-25 m from the boss in boss fights (call 7). That removes both the walk back and the plaza
   framing after a death.
4. A thrown pose for Rivet (the car-knock strip exists) on a boss blow with `knock_m` over about 2 m.
5. `knock_m` and `shove_k` for the other four bosses, if the owner likes them on King.
