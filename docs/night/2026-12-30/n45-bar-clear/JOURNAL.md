# n45 bar-clear: journal

- **Seen** (arena, bot, `tools/bosses/bar.mjs`): the paper band is 786 by 96 px with the crest beside it. When Kronk or King stands north of Rivet, his shoulders,
  crane and crown lie under it: Kronk seed 1, 790 of 3600 ticks covered by more than a tenth, 470 of them wind-ups.
- **The worst of it:** it goes on for many seconds on end, just while he fights Rivet from above.
- **What will be different:** whoever stands there is seen; the bar is a thin strip on the top edge meanwhile. One tells it by the count, off and on.
- **Which way** (judged from the same pictures, before building):
  1. Camera: no. The desktop's mouse aims from the middle of the screen (`LiveInput.origin_px`, all six hosts), where Rivet stands. A lifted camera
     would bend every shot of a mouse player: the sim would read the camera.
  2. Strip of 24 px on the top edge: 40 wind-up ticks left of 1160 (King and Kronk, two seeds).
  3. Bar at the foot: 70 left, and the ghost strip already stands there (x 12 to 324, y 648 to 788).
  So the strip.
- **First build, looked at:** a 26 px strip. The stance lay on the torn edge and could not be read, and the strip itself still took 11 % of King. Now 20 px, the torn
  edge drawn at 0.4 of its size.
- **First box, wrong for King:** his line in `boss_body.json` says 4 m; his card stands 7 m tall and on a roof of 1.45 m. The paper came up too late for him.
- **Flutter:** with 45 ticks of free place before coming down it dropped for 10 ticks and went up again. Now 90.
- **The meter was wrong about Servo:** his view also draws the depot's doors and conveyor, and they were counted as his body (530 and 470 ticks). Those numbers
  are thrown away; now only his rig counts, and both sides are shot again.
