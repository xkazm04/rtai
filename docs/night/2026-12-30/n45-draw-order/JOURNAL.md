# n45 draw-order: journal

- 21:20 Read first: the ambulance at 995.6,1031.1 has a mend already. free-spot gave `VehicleFront` the roam fight's foes
  (`VehicleWorld.fighters`) and yes-live turned it on, after dead-stay wrote its line. So the brief's case may be gone.
- What the code says can still go wrong: (a) the front box is 3.2 x 2.6 m round the car's MIDDLE, a van end-on is 2.8 m long
  from there, so a man at its bumper may be out of the box; (b) the street's bystanders are not in the list, and are drawn in
  the shadows' band, under every car whatever the list says; (c) the dead are not in the list; (d) one man in front drops the
  whole car under everybody, so a man behind it is drawn over it.
- How one can tell: count, each second, who is covered by a third or more of the car's own drawn pixels though his feet are
  nearer the camera, and the other way round; by car, by drawing. Then look at the five worst.
- 21:35 The control: with `--free-spot-n45=off`, chase seed 1, the probe finds 8 of 9 wrong, and the still shows it. In today's
  launch it finds none in front. So the probe can see the fault, and the fault is mended.
- 21:57 Ten runs on foot and ten by car, 2380 looks: 0 of 652 in front, 28 of 71 behind (Rivet once, one dead passer-by).
- 22:04 With `--n45=on`, drive seed 9, tick 555: an ambulance over an officer 3.25 m from its middle. (a) was right: the box ends
  at 3.2 m. It lies in `project/features/vehicles/`, which is not mine today, so I stop at the exact rule.
- 22:08 Three rules in the sweep: the car's bounding box (misses nobody, drops cars needlessly more often than today), its edge
  under the man (misses at the corners), its edge under the man's whole width (kept).
- (b) and (c) of 21:20 did not show: no bystander and no dead man in front was covered in any run.
