# n45 neck-stand: the stripes are painted on his neck in every pose

The third task of 30 December. The two before it, the stand and the preparation, are in `REPORT-stand.md`.

## Now and before

- Before: only his stand could show the painted neck. At the first step the striped band was back, lying round his neck like a scarf.
- Now: running, walking, striking, guarding, cutting with the katana, rolling, knocked down and holding, he has the short paint the owner
  chose (option a). At both cameras, bare-handed and with pistol, Gloria and machine pistol.
- `--n45=on` turns it on. The switch is still an experiment and off by default; the owner sees it move first.

**Does the neck stay the same from standing to running to striking? Yes in kind, colour and place; no in how much of it one sees.** Running from the
front and at the end of a strike the stripes are a shorter patch than when he stands. `strip12.png`: 12 frames in a row, a tenth of a second apart.

**Not everywhere yet: with rifle, katana, chainsaw, baton or launcher in hand he still has the old band.** So with those his neck changes back.

## Expected, and did it hold

- Expected: 17 pictures and 4 retries. It took 17 and 2: **19 images used of 22**.
- Expected: the painter keeps 36 small figures in place. It held; no pose had to be painted again for that.
- Expected: the script lays every picture back without more work. It did not hold: six faults, all at the edge of what was cut out (below).

## Mended on the way

| Seen in | Fault | Mended by |
|---|---|---|
| street walk to the left | the mask cut out his eye | the script |
| street run | a hose hung loose behind his back | second image, with a line on hoses |
| boss run, front | pale mauve metal; a long chin over the stripes | tone measured only where painting and cell agree; the stand's chin |
| strikes and others | bare metal under the stripes pinker than his chest | a second image did not help; the script brings it to the chest's tone |
| several | rust on ear, knee and elbow taken for the band | hand-set boxes in `rivet_paint_neck.py` |
| several | edges without ink, two limbs cut off, nibbled ears and hoses | the script; all bare sheets laid again afterwards |

**The nozzle (seen by feet-grip).** Walking to the right at the boss camera, step 1: it was missing with all three guns, not only the pistol.
One cell in each sheet is laid again; every other cell is byte for byte as before. The street sheets do not have the fault.

## Seen in the running game

- `street_off.mp4`, `street_on.mp4`: run, guard, claw strikes and walk on the street.
  `street_on.mp4` was taken before the pictures were compressed like his others; the second take did not get the graphics card in time.
- `boss_off.mp4`, `boss_on.mp4`: Torque, seed 1: run and dodge with the gun, at the boss camera, with `--boss-cam --duel-zoom=on`, because the usual view
  is too far off to judge a neck.
- **Seen only as sheets, not in play:** the katana's cut, knock-down, hold, and the claw strikes and guard at the boss camera.

## Readers who were told nothing

Two `Explore` agents, one picture each, neutral file names. Asked what is orange and black below the head, whether it is a separate object or
part of the body, and whether it is the same in every frame.

- The 12 frames: "It reads as paint on the body, not a separate object: it has no outline of its own ... It is present in all twelve frames
  with the same colours and pattern, but its visible size and shape change with the pose." Smallest in frame 12: "only a sliver under the helmet".
- Sixteen moments of the Torque fight: "It reads as part of the body ... present in all sixteen, with the same colours, stripe pattern and
  position, and I see no clear odd one out." But also "like a collar", and "I can't rule out a close-fitting neckerchief" from the side.

## Measured

Mean colour of the orange, stand against the other poses: red 212 to 219, green 91 to 109 on the street; 211 to 226 and 89 to 105 at the boss
camera. No pose jumps out. The orange he loses is the stand's price again: the paint is shorter than the band. Most is lost in the
katana's cut, least in the guard.

## Earlier work used

`rivet_paint_poses.py` and `rivet_paint_armed.py` from the second task; the mask, seats and tables of `n45-armed-body` and `n45-armed-walk`.

## Landed, and taken back

- Landed: 69 painted sheets (19 bare ones from images, 50 with a gun made by script), `tools/art/rivet_paint_neck.py`, the switch out of
  `HELD`, three gun sheets with the nozzle.
- Taken back: the first pictures of the street run and of the street strikes.

## See it

`node tools/dev/run.mjs claw_yard --windowed --yard=play --bot-style=duel --n45=on`, and with `--painted-neck-n45=off` for the before.

## Checks

- Lint: all 23 checks pass (the commit's own run, 16:58).
- Unit, the four files that hold this work: 37 passed, 0 failed (16:46), and 18 of them again with the last import settings (16:55).
- **Unit, `--changed=int-n45` (it chose the full suite): cut off by its own limit of 600 s, so there is no valid result.** The log shows about
  8840 tests begun before that and one red: `test_night_umbrella_n45.gd` still wanted the painted neck held back. Mended; the test now asks for
  it to be on under `--n45=on`. That file and the two beside it: 21 passed, 0 failed (17:30).
- **Scenarios, `--changed=int-n45`: 12 of 55 ran, all ok, then my time limit ended the run.** The rest is not proven.
- Both have to run whole before the merge. I expect no digest to move, because only pictures, the list of held switches and a note changed.

The first commit was refused by lint: Godot had imported the new pictures uncompressed. They now have the settings of his other sheets.

## Written outside my own folders

`project/boot/night_umbrella.gd`, `project/data/tables/launch_flags.json` (the note of my row), `project/tests/unit/test_rivet_paint.gd`, `test_night_umbrella_n45.gd`,
`tools/art/rivet_armed_walk.json`, the three `rivet_walk_eq_*_body.png` of armed-walk at the boss camera, `docs/decisions.md`,
`steam/ai-provenance/2026-12.jsonl`. My first picture was started without the shared image lock; nobody else was painting then.

## Found, not mine

- The cracks and the ear on his helmet glow orange when he stands or guards and are dull when he runs. Now that the neck keeps still, this is
  the next thing that changes with the pose. It is in the shipped sheets.

## For the owner

1. **Shall this be how he looks?** I recommend yes, after the two film pairs.
2. **The other weapons.** I recommend dressing them too before this becomes the default; else his neck changes with the weapon. They hold an older
   drawing of his body, so the gun script does not fit them, and I have not measured how many images they need.
3. **Size.** Both sets together mean 53 MB more pictures. After a yes the painted ones can replace the old ones and that is gone.

## Still weak

- Street roll, one cell upside down: the stripes are missing.
- Boss camera: slightly ragged shoulder in two front strikes; a few bits of old orange in the katana's cut from behind; a scrap behind the
  ear in two roll cells.
- The stripes are small at the boss camera's usual distance.
- The slide (`--slide-n44`, off) has the old band.
