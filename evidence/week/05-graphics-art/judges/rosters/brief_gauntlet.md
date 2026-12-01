# wk05 GA-18: blind flat-silhouette judge brief, gauntlet roster (10 kinds; the n35 brief with the roster's kinds only)

You are a blind judge for RTAI (a top-down robot action game, camera tilted 70 degrees, figures seen from a front
three-quarter view). No Godot, no git, no code, no writes. Hard stop 15 minutes.

## Task

Open `<PACK>\judge_sheet.png` (and, if it helps, the single crops `s01_flat.png` .. `s10_flat.png` in the same
folder). Each is a flat black silhouette of one enemy kind, at the size a player sees it at 32 px/m (the sheet is
upscaled x3, numbered 1..10 = s01..s10). Name each silhouette with exactly one of the 10 kinds below. Each kind
appears exactly once; you may still answer the same kind twice if you truly believe it, but say so.

Read ONLY the judge sheet and the s*_flat.png crops in that folder and this brief. Open no other file or folder.

The kinds (what each one is, as a player learns it from its name and how it fights):

- `patrol_cop`: a street police officer with a pistol; an ordinary uniformed human.
- `riot_cop`: a police officer in riot gear carrying a tall shield in front and a baton.
- `swat`: a tactical police officer in armour and helmet with a rifle.
- `robot_thug`: a big heavy robot that walks straight at you and swings a long claw arm.
- `robot_gunner`: a stocky robot carrying a heavy cannon.
- `contractor`: a hired security guard / site worker with a rifle (work clothes, hard hat).
- `rocket_trooper`: a human soldier who kneels and fires a shoulder rocket launcher.
- `sentry_turret`: a fixed gun turret on a base; it does not walk.
- `shield_robot`: a robot carrying a wide armoured shield in front of it.
- `war_machine`: a heavy walking war robot with a cannon and a stomp.

## Output

Your final message only: one JSON object in a ```json fence,
`{"s01": {"kind": "<id>", "conf": 0.0-1.0, "why": "<what in the shape told you>"}, ..., "s10": {...}}`,
then one line naming the pairs you found hardest. END.
