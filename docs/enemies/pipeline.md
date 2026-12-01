# Enemy polish pipeline

Every enemy kind goes through the same stages before a wave may spawn it. The register holds the
state of each stage for each kind, and lint refuses a commit that lets a wave spawn a kind that has
not passed.

- **The register:** `project/data/tables/enemy_register.json` (schema `gtai.enemy_register/1`).
  It has one row per `enemies.json` kind, and every stage defined below.
- **The tool:** `node tools/enemy/register.mjs`. It computes every stage it can, merges the states a
  person recorded, and writes the generated page [`register.md`](register.md) and
  `build/enemy/register.json`.
- **Enforcement:**
  - Lint's `enemy-register` check runs on every commit and every gate.
  - `node tools/enemy/register.mjs --check` runs before a kind is deployed and at the merge gate.

## Statuses

| status | meaning | who may spawn it |
|---|---|---|
| `in_pipeline` | being built; stages may fail | no wave table |
| `deployed` | every stage passes or carries a waiver | any wave table |
| `retired` | kept for old saves and replays | no wave table |

The wave tables are the register's `spawners`:

| spawner | source | rule |
|---|---|---|
| gauntlet | `gauntlet.json` | Every `enemies.json` row except `roster_exclude`, with a tier from 1 to `tier_unlock_wave.size()`. This is `GauntletComposer`. |
| dev pit | `enemy_waves.json` | all curves |
| arena pit | `arena.json` | `squad_mix` and `squad_mix_full` |
| prologue | `prologue_stage.json` | waves |

A new wave table gets a spawner line in the register. If it does not, the register cannot see what
that table spawns.

Quest 1's Dock 9 guards and the city police do not go through the roster (`CombatArena.spawn_guard`,
CitySim), so no spawner covers them.

## Who judges each stage

| judge | who computes it | where |
|---|---|---|
| `table` | the tool, from code and data | lint on every commit, and `--check` |
| `evidence` | the tool, from the judged evidence the stage's `source` names | `register.mjs` and `--check` only |
| `hand` | a person records `pass` with an `evidence` path (`file:line` allowed) | checked for consistency, not recomputed |

Evidence stages stay out of lint on purpose. `evidence/**` and `docs/**` are inert for the evidence
kinds (`tools/evidence/scope.mjs`), and lint is one of them.

When a computed state contradicts the recorded one, `--check` fails. A computed table-stage
contradiction also fails lint. Run `node tools/enemy/register.mjs --sync` to record the computed
states. It never creates a waiver, so a new fail stays a fail.

## Stages, in order

Each stage below gives the exact command and what counts as a pass. Thresholds live in
`tools/enemy/stages.mjs` (`READ_MIN` 2, `JUDGE_SHARE` two thirds of the judges, at least `JUDGE_MIN` 3 judges, `TELL_MIN_PX` 300, `TTK_SPREAD` 2.5).

### 1. `data`: data row (table)

Add the row to `project/data/tables/enemies.json`. It needs `body`, `tier`, `hp`, a `weapon` that
names a row of that table's `weapons`, `doc` and `hit_fx`. Lint's `data-tables` check validates it
against `enemies.schema.json`.

While the kind is `in_pipeline`, add it to `gauntlet.json` `roster_exclude`. Otherwise the gauntlet
composer spawns it at once and lint fails. Then add the register row:

```
node tools/enemy/register.mjs --new=<id> --art=<sheet prefix>
```

This writes an `in_pipeline` row with every stage at `fail`. Read where the kind stands, with each
open stage's command and bar, with:

```
node tools/enemy/register.mjs --kind=<id>
```

A stage that passes ahead of its record is reported as a note for an `in_pipeline` kind (an error
once it is deployed). Run `--sync` to record it.

**Pass:** the fields are present and the weapon resolves.

### 2. `behaviour`: behaviour signature (table)

Give the row a `signature` (`FoeSigRow`). This is the movement a player learns to read: peek, wall,
pair, charge, plant, shift, still or screen. Measure it with:

```
node tools/gauntlet/kinds.mjs --out=<dir> --seeds=20
```

**Pass:** the row has a `signature`. The kinds table is the evidence that the signature shows.

### 3. `sheets`: sheets (table)

Check the equipped view at p70 and p55. The register follows the filenames in
cast_cards.json and the walk selected by each anchor class. For patrol, riot and SWAT it
checks the walks drawn in and out of the rig pool, plus the native fall or its selected
in-between grid.

| Role | Required when | Resource checked |
|---|---|---|
| Walk | The kind moves. | The walk selected at that pitch, including four/eight-row substitutions. |
| Run | A deployed controller has a distinct run gait. | The selected fast strip or TRAVEL sheet at each pitch. Squad split steering, patrol retreat and SWAT bounds qualify. |
| Attack | The equipped view draws action-specific outgoing rows. | The configured action at each pitch, including both cannon and stomp on the war machine. Patrol, riot and SWAT animate their weapons or rig during attacks. |
| Hit | Every kind. | The configured basic hit at each pitch. Both cop rig pitches select the same p70 wound. |
| Fall | Every kind. | The selected fall at each pitch. The three cop rigs use the p70 in-betweens and p55 long falls. |

**Pass** when every required selection resolves to an existing PNG in its selected pitch.
A missing selection fails even if the directory contains an older sheet for that role.
For a new controller or equipped view, extend the role resolution and its exact-state tests.
Use the [cast checklist](../art/cast-checklist.md) for grid, registration and in-play proof.

### 4. `facings`: facings (hand)

Draw five facings, mirrored to eight, or draw all eight, at both pitches. Check all eight ordinals
with `RigHeadCard`, as the cast checklist's Facings item describes.

**Pass:** record `pass` with the audit line as `evidence`.

### 5. `hit_react`: hit and reaction (evidence)

Run the react matrix:

```
node tools/fight_n33/react_matrix.mjs --label=<label> --ppm=64 --kinds=<kind>
```

Then score `scores_<label>.json` by eye from 0 to 3, following `tools/fight_n33/README.md`. Point the
stage `source` at the newest scores file.

**Pass:** every weapon's hit and reaction score is 2 or more.

### 6. `deaths_by_type`: a death per damage type (evidence)

Each damage type a matrix weapon deals (`DamageTypes`) needs both of these:

- A death route. Either a `signature_kills.json` row applies to the kind, or the register row's
  `death_routes` names one with its evidence. A human takes every row except the robot shutdowns. A
  robot takes only the rows that name it in `variants`.
- A matrix death score of 2 or more for a weapon of that type.

If a Rivet weapon deals a type that no matrix weapon measures, the stage fails. Film it with:

```
node tools/film/kill_reel.mjs --out=<dir> --weapons=<ids> --victims=<kind> --ppm=32,64
```

### 7. `fatality`: fatality (table)

**Pass:** a `signature_kills.json` row names the kind in its `variants`, meaning a kill drawn or tuned
for this kind.

### 8. `audio`: attack sound (table)

**Pass:** the kind's weapon has a hostile shot cue of its own in `StageAudio.shot_cue`
(`project/features/audio/stage_audio.gd`). Without one it plays the contractors' rifle or nothing.

### 9. `silhouette`: flat silhouette (evidence)

Build the pack from the lineup plates:

```
node tools/art/cast_lineup.mjs <dir>
python -I tools/art/silhouette_pack.py --sheet=<plate> --out=<pack>
```

Three fresh judges each write `answers_n<i>.json` (`{img: kind}`) from the flat-black sheet. Point
the stage `source` at the pack folder.

**Pass:** 2 of 3 judges name the kind.

### 10. `dots`: dot path (evidence)

```
node tools/gauntlet/kinds.mjs --out=<dir> --tracks-seeds=1-8
node tools/gauntlet/dot_clips.mjs --tracks=<dir>/runs --out=<pack>
```

The clips are 8 s with a 1 s trail and the same-kind partners marked. Three fresh judges each write
`answers_<i>.json`.

**Pass:** 2 of 3 judges name the kind on at least one of its two clips.

### 11. `tells`: attack tell (evidence)

Add the kind's attacks to `project/dev/foes_n33/tell_stills.gd` `KINDS`, then run:

```
node tools/dev/run.mjs tell_stills --windowed --out=<abs dir>
```

**Pass:** for every attack, the mid-tell still draws a different cell from idle, and 300 px or more
change at 32 px/m.

### 12. `ttk_band`: TTK band (evidence)

The source is lane types' TTK matrix, `evidence/n35/types/ttk.json` (`gtai.ttk/1`, rows
`{weapon, type, kind, face, median_s, n}`).

**Pass:** the kind has front rows. On a robot, the best type's median TTK is at most the worst
type's divided by 2.5, so switching weapons matters.

### 13. `react_matrix`: react matrix coverage (evidence)

**Pass:** hit, reaction and death are scored for every matrix weapon.

`react_matrix.mjs` takes its kinds from the gauntlet roster. That means an `in_pipeline` kind held
in `roster_exclude` is not in its catalog, and `--kinds=` refuses it until the tool learns to take
any `enemies.json` kind (open request to the director).

### 14. `feet_scale`: feet and scale (hand)

```
node tools/art/cast_feet.mjs <dir> 32 <kind>
python -I tools/art/cast_feet.py <dir> 32 <kind>
```

The planted sole stays within 2 px and the body jump within 12 px at 32 px/m, for walk and run,
right and down-right, at 70 and 55. Scale follows the cast checklist.

**Pass:** record `pass` with the audit line.

## Deploy

1. `node tools/enemy/register.mjs --check` exits 0 with the kind at `deployed`. If you are
   tempted to waive a stage, read the next section first.
2. Set `status: "deployed"`, take the kind out of `roster_exclude` (or add it to a wave table), and
   run `node tools/enemy/register.mjs`. The page is generated, so commit it with the change.
3. Lint now lets the wave spawn it.

## Waivers, and why they are rare

A waived stage is a `fail` that someone decided to ship. It needs a `reason`. The number of waivers
can only go down.

- `tools/enemy/waivers.json` lists every waived `kind/stage`.
- A waiver not on that list fails lint and `--check` until it is accepted with
  `node tools/enemy/register.mjs --accept-waiver="<why>"`. The reason is logged with the date.
- When a waived stage starts to pass, the tool prints `waiver no longer needed`. Record `pass` (or
  run `--sync`), then run `node tools/enemy/register.mjs --update` to tighten the baseline.

The 12 kinds shipped before the register started with 90 waivers. Each original waiver reads `n35 baseline: <gap>`.
They are the backlog, not a precedent.

A new kind should reach `deployed` with no waiver. Waive a stage only when the owner has accepted
the gap in play, such as the pile-driver's sliding soles in n30. Cite that decision in the reason.
