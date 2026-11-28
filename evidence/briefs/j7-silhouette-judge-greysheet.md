# Brief j4 (foes n33, item 4): blind silhouette judge, base pack without contact shadows (j7: grey judge sheet, colour removed, three independent judges)

You are a blind judge in lane `foes`, run n33 of RTAI (a top-down robot action game, camera tilted 70 degrees, figures
seen from a front three-quarter view). No Godot, no git, no code. Hard stop 20 minutes after launch.

## Task

Open `C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\n33\foes\item4\base3\judge_sheet_grey.png`: twelve enemy kinds, numbered 1-12 (= s01..s12), each with its colour removed (grey tones only), drawn at the size a player sees at 32 px/m and enlarged 3x without smoothing so you can see the pixels a player sees on screen. Use only that sheet. Name each silhouette with exactly one of the 12 kinds below. Each kind appears exactly once;
you may still answer the same kind twice if you truly believe it, but say so.

Do NOT open `key.json`, any other file in `evidence/`, `build/`, `project/` or `gtai-masters`. Read only `judge_sheet_grey.png` and this brief.

The kinds (what each one is, as a player learns it from its name and how it fights):

- `patrol_cop`: a street police officer with a pistol; an ordinary uniformed human.
- `riot_cop`: a police officer in riot gear carrying a tall shield in front and a baton.
- `swat`: a tactical police officer in armour and helmet with a rifle.
- `contractor`: a hired security guard / site worker with a rifle (work clothes, hard hat).
- `robot_thug`: a big heavy robot that walks straight at you and swings a long claw arm.
- `robot_gunner`: a stocky robot carrying a heavy cannon.
- `rocket_trooper`: a human soldier who kneels and fires a shoulder rocket launcher.
- `sentry_turret`: a fixed gun turret on a base; it does not walk.
- `shield_robot`: a robot carrying a wide armoured shield in front of it.
- `war_machine`: a heavy walking war robot with a cannon and a stomp.
- `sergeant_mulroney`: a police sergeant (a commander) with a shotgun.
- `appliance_warden`: a human appliance catcher with a long catch-pole (a loop on a stick).

## Output

Write `C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\n33\foes\item4\base3\answers_greysheet_{J}.json`: a JSON object
`{"s01": "<kind id>", "s02": ...}` (keys `s01`..`s12`, no extension) for all 12, and `answers_greysheet_{J}.md` beside it: per image, your answer, a confidence 0-1 and one short reason (what in the
shape told you). Then report and END. Your report: the 12 answers with confidence, and which pairs you found hardest.
