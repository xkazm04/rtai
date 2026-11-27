# Brief j1 (foes n33, item 1): blind judge of enemy behaviour clips

You judge a blind test. Do NOT open `key.json`, any `kinds.md` / `kinds.json`, any `*.tracks.json`, any file
under `evidence/n33/foes/item1/`, or any other file except those named here. Do not run Godot or any tool
except the image reader (and `ffprobe`/`ffmpeg` to pull frames from an mp4 if you want more than the sheet).

## The test

Directory: `C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\n33\foes\blind\<pack>` (the pack the director
names). Each `clip_NN.png` is a contact sheet of a 4-second top-down clip at 32 px per metre: 8 panels, 0.5 s
apart, read left to right, top row then bottom row. `clip_NN.mp4` is the same 4 s clip at 10 fps.

- **Yellow-green dot** = the subject: one enemy, whose kind you name.
- **White dot** = Rivet, the player (a robot, the enemies' target).
- **Small grey rings** = other enemies around.
- **Amber flash** at the subject = it fires (a ranged round or a melee strike release).
- Grey blocks = props / cover boxes; grey bands = kerbs / walls.

Candidate kinds (pick one per clip; a kind may appear 0, 1 or 2 times):

- patrol_cop: Patrol cop: a pistol, keeps 8-10 m, strafes while waiting for a shooting slot, breaks and runs when the squad thins.
- riot_cop: Riot cop: shield in front, closes in and swings a baton after a raised-arm windup.
- swat: SWAT: a rifle in short bursts, takes cover between bursts, flanks when another squad member holds the shooting slot.
- robot_thug: Robot thug: heavy, slow to turn, walks straight at Rivet and swings a long claw after a deep windup. Never panics.
- robot_gunner: Robot gunner: stops to plant and charge a slow heavy bolt (long tell), then repositions sideways. Never panics.
- contractor: a rifleman street guard (ranged).
- rocket_trooper: kneels, tracks Rivet until the aim locks, fires a rocket, changes firing site after a few shots.
- sentry_turret: fixed steel sentry, short bursts of small rounds.
- shield_robot: slow shield carrier with a wide armoured front.
- war_machine: heavy machine, slow traverse, a large explosive shell, a close-range stomp.

These are what the kinds are MEANT to do; the clips show what they actually do. Judge from the motion, the
distance kept, the firing rhythm and the stillness you see, not from the text alone.

## Output

Write `answers.json` in the pack directory: `[{"clip": "clip_01", "kind": "<id>", "confidence": 0-1,
"why": "<one short line: what you saw>"}, ...]`, one entry per clip, every clip answered (a guess when unsure).
Then a 3-line summary in your final reply: how many clips you felt sure about, which kinds looked alike, and
which behaviour cue helped most. END.
