# n39 rivet: journal

## Design note

Filmed on the base (kronk duel, seed 1, the `duel` bot, `--defence-pays=on`, 64 px/m, frame by frame,
ticks 96-160 for a perfect parry and its riposte, 205-260 for a perfect roll):

1. A perfect parry is invisible on Rivet. On the contact tick (t113) he is the same standing cell as
   one tick before; the whole reward is the boss lane's split-shield icon and the star burst. The
   riposte that follows (t117-128) is the ordinary claw swing, tick for tick.
2. The timed parry shows LESS than a held block: the guard pose lifts through LOW and MID over 7
   ticks, so a guard raised 2 ticks before contact (the skilled play) never reaches the cross-block.
3. In the boss pitch (p55) the guard pose is a robot 2/3 of Rivet's size: its sheet draws the helmet
   63 px wide, the strike and walk sheets 92 px. He visibly shrinks when he guards (t110 -> t111).
4. The armed walk grid is painted pinker and smoother than the base strip; he changes colour when he
   starts walking with a gun out. Sheet work, not fixed tonight (noted for the report).

Weighed: (a) new generated cells for parry / perfect / counter; (b) the four rows the guard sheet
already has (stand, crouch with claws forward, cross-block, arms flung) driven by what the sim did,
plus procedural lean, slide, pop and a collar glow. Chose (b): the cross-block and the crouch are
already the brace and the counter stance, they only never show at the right moment, and a generated
cell has to match two pitches and five facings by 01:30. One state object (`RivetBeats`) plays one
beat at a time; a view feeds it from the duel's own signals and counters, so squads and bosses get
the same body language and no boss file is touched.

## Cycle 1 (21:57 - 22:40): the defence loop on his body

- `RivetBeats` (state, events) and `RivetBeatPose` (the curves), features/characters: BLOCK, PARRY, PERFECT, READY, WIND, LUNGE, IMPACT, HURT. Pure
  state: lean about the boots (RivetLean's shear), slide, pop/squash, collar glow, guard sheet row.
- `RivetBeatsDraw`: applied by `RivetFrames.step` after the card is placed (fresh every pose, nothing
  accumulates) and by `PlayerGuardView.pose` on the guard pose. Collar glow = a twin sprite that adds
  only the cell's vermilion pixels plus a halo (`rivet_collar_glow.gdshader`).
- `RivetBeatsView` (features/player): `duel.parried` -> PARRY or PERFECT (first 4 ticks of the
  window, the bosses' parry_ticks), `stance.tally.broke` -> READY (through a roll: PERFECT pop on the
  ball, then READY), his swing out of READY -> WIND -> LUNGE, `tally.finished` -> IMPACT, guard
  counters -> BLOCK, hp lost -> HURT along `hurt_dir`.
- Guard pose under the flag: placed again last in the frame, and x1.5 in p55 (defect 3).
- Flag `--rivet-feel` (experiment, default off, sim true: reserved for the input change of a later
  cycle; everything so far is render only). On under `--n39=on`, `--rivet-feel=off` wins.
- Trap: a class `RivetFeel` already exists under dev/rivet_arsenal; mine is `RivetBeats`.
- Trap: the session scratchpad is shared by the ten builders (another lane overwrote my sheet.py);
  helpers and sheets now live under the worktree's ignored `build/n39/`.

Filmed after (same take, `--rivet-feel=on`): t111-112 the guard stands at his size; t113-116 the
cross-block snaps up at once, popped and leaning into the crane, collar white-hot; t117-122 the
swing pulls back and leans through; the collar stays lit through the answer. It reads without the
icon. Not seen yet: the READY crouch (the bot swings on the first free tick), HURT, BLOCK.
