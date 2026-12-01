# n35 judges J3: blind dot-path judge brief (the n33 j3 brief, flip kind lines, all 12 kinds)

You judge a blind test. Open ONLY the files in the pack folder named below and this brief. Do not open any
`key.json`, any other folder, or any other file. Do not run Godot or any tool except the image reader and
`ffmpeg`/`ffprobe` (scratch frames go OUTSIDE the pack folder, e.g. in your system temp dir). No writes in the pack.
Hard stop 20 minutes.

## The test

Directory: `<PACK>`. Each `clip_NN.png` is a contact sheet of an 8-second top-down clip at 32 px per metre:
16 panels in a 4x4 grid, 0.5 s apart, read left to right, top row then bottom row (a clip can be shorter if the
subject died: those sheets have 8 panels). `clip_NN.mp4` is the same clip at 10 fps. Watch the mp4 frames as well
as the sheet when it helps (for example `ffmpeg -i clip_NN.mp4 -vf fps=4 <temp dir>/f_%03d.png`) and judge from
the motion over the whole clip.

- **Yellow-green dot** = the subject: one enemy, whose kind you name. A thin trail shows its last second.
- **Small filled blue-grey dots** = other enemies of the same kind as the subject, alive within 12 m of it (its
  partners, rank-mates or squad). If there are none near, the subject is alone.
- **Small grey rings** = enemies of any other kind.
- **White dot** = Rivet, the player (a robot, the enemies' target).
- **Amber flash** at the subject = it fires (a ranged round, a melee strike or a pole jab landing).
- Grey blocks = props / cover boxes; grey bands = kerbs / walls.

Candidate kinds (pick one per clip; a kind may appear 0, 1 or 2 times):

- patrol_cop: Patrol cop: a pistol, keeps 8-10 m, strafes while waiting for a shooting slot, breaks and runs when the squad thins.
- riot_cop: Riot cop: riot cops line up side by side in one rank across Rivet's path, about 1 m apart, and walk forward together; swings a baton up close.
- swat: SWAT: work in pairs: one stands and fires while its partner sprints (fast) out to Rivet's side, then they swap.
- robot_thug: Robot thug: charges straight at Rivet when it sees him and stays on top of him; while waiting its turn it circles him at claw range. Never panics.
- robot_gunner: Robot gunner: stops dead, aims about a second, then fires a long stream of rounds that turns slowly; stays planted, then sidesteps.
- contractor: a rifleman street guard: fires a burst, then runs sideways round Rivet (about 40 degrees of a circle) to a new angle, then fires again.
- rocket_trooper: kneels, tracks Rivet until the aim locks, fires a rocket, changes firing site after a few shots.
- sentry_turret: fixed steel sentry, short bursts of small rounds.
- shield_robot: slow shield carrier with a wide armoured front.
- war_machine: heavy machine, slow traverse, a large explosive shell, a close-range stomp.
- sergeant_mulroney: a police squad commander: fires his shotgun from behind the shield line.
- appliance_warden: a human appliance catcher: his catch-pole holds Rivet off at its tip.

These are what the kinds are MEANT to do; the clips show what they actually do. Judge from the motion, the
distance kept, the firing rhythm, the stillness, and how the partners move with the subject, not from the text alone.

## Output

Your final message only: one JSON array in a ```json fence, `[{"clip": "clip_01", "kind": "<id>", "confidence": 0-1,
"why": "<one short line: what you saw>"}, ...]`, one entry per clip, every clip answered (a guess when unsure).
Then a 3-line summary: how many clips you felt sure about, which kinds looked alike, which cue helped most. END.
