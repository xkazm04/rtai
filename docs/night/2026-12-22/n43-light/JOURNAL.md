# n43 light: JOURNAL

## Design note (00:45)

Looked at: the gauntlet at dusk (seed 7, average bot, `--sky-n39=dusk`) and the opening of all five boss fights.

What a player notices, worst first:
1. **All five boss rooms are the same overcast grey floor.** King's boulevard, the scrapyard, the lot, the parade ground
   and the depot differ by props only; nothing changes when a boss changes phase.
2. **Dusk has light, but nobody stands in it.** Pools are 3 m discs at the kerb. The road between them is almost as dark
   as ink, and a body's only shadow is the small daylight one to its lower right, whatever lamp it stands beside.
3. **A light washes the drawing out.** A pool mixes the ground toward paper, ink lines included: the kerb joints, the
   bench and the lamp post itself fade to grey inside their own light.

Prediction: by morning a player can tell which side the lamp is on by looking at a person's shadow alone, and can tell
the five boss rooms (and their phases) apart from a still with the boss cropped out. How to tell: shadow direction on
stills against the lamp position; a boss-by-phase sheet; attack poses must stand out from the floor at least as much as
on main.

## Cycle 1 (00:45-01:05): two ways to throw a shadow

- **A, the cut-out:** the ground shader leaves the light out behind each body (a tapered capsule with a head). Eight
  bodies, one light each, in the two passes that already draw the lights.
- **B, the silhouette:** the body's own drawn cell is laid on the ground away from the light (one textured strip each,
  hatched by `lamp_shadow.gdshader`).
- Same seed, tick and camera (seed 7, ticks 700 and 900): `gtai-masters/n43/light/rival_silhouette_vs_cutout.png`.
- **B kept.** You can see a gun arm and a stride in the shadow; A is the same peg behind everybody, it fades where two
  lights overlap (the other light fills it), and it costs a loop per screen pixel twice. B costs eight small quads.
- On the way: the first shadows were invisible because there was no light on the road to be cut out of. So under the
  flag lamps, shop fans, headlights and muzzle flashes carry further in faint bands (`n43_of` rows in `lights.json`),
  and a light lifts the ground's tone but leaves drawn ink lines ink (`ink_keep`). That second change is half the gain.

## Cycle 2 (01:05-02:00): a light for each boss room

- Worst thing: five rooms, one grey floor. Cause: the arena runs on the `day` grade and holds no light at all.
- `BossRoom` (one hook line in `BossView.attach`) reads `boss_rooms.json`: per phase a grade and up to twelve lights on
  the ordinary light layer, so the lamp shadows of cycle 1 work in there with no code of their own.
  - King: follow-spot on the procession, street lamps lit; court: lamps die, a second spot picks Rivet out; on foot: braziers.
  - Kronk: a work lamp on a cable swings over the fight, scrap heaps burn; storm: it is thrown about, wrecks' headlights.
  - Torque: two cars left with headlights on; running hot: the other two cars' alarms go off; fever: burning drums.
  - Krump: two searchlights sweep; barrage: they find Rivet and stay on him; last stand: they turn on the general.
  - Servo: cold light through four loading doors; rush hour: work lamps; overtime: dark, one lamp and the van's headlights.
- First take (king, krump): the light on the fight was too weak; dark bodies (Torque, Kronk, Rivet) sank into the floor.
  Fix: every phase keeps one wide lamp on the pair (`room_key`, tested), 0.34 -> 0.60 strong. Headlights of cars that face
  out of the lot lit the pavement: those two cars got hazard lights instead.
- Fires had no source: now an oil drum or the scrap heap burns (existing cards, the wreck fire's own sheet).
- On the gauntlet's street a boss has no room: the sky falls to his grade, only the lights that follow the fighters come
  with it, and three seconds after his fall the street gets its own sky back.
- Tooling: `dev/light/room_sheet.tscn` takes every phase of a fight in one run, each still with a twin at the same
  tick and camera with the room's light off, so contrast is measured on the same pose with the same mask.

## Cycle 3 (02:18-03:00): flashes, reduced motion, contrast (director's two limits)

- Flashes: no room light strobes; Torque's alarms blink in step, one flash every 1.2 s (tested: at most one alarm period
  a phase, never under 1 s). Muzzle light is unchanged: at most one a second, off under reduced motion. Kronk's lamp
  swings, it never switches.
- Reduced motion on: no blink, no sway, no sweep, flames hold a frame (tested).
- Contrast measured with `dev/light/room_sheet` (same tick, same mask, light off against on). First sheet, 29 wind-ups
  and strikes: the floor round a boss got lighter but his own body went darker, and 11 of 29 stood out less than main by
  the mean colour distance (King 43 -> 38). Cause: the dusk grade lifts inside a light on the ground, and a body taller
  than its pool sticks out of it. Fix: the grade is told where the two fighters stand (`figures`, two capsules) and lifts
  over their whole bodies.
- Kronk in the storm wound up at the edge of a lamp that hung between them: his lamp now follows him, Rivet has his own.
- A lamp between two fighters throws shadows apart from its own middle. Each room now has one high lamp to one side that
  prints nothing and throws them all one way; Torque's kick lies on the ground as a hatched silhouette.

## Cycle 4 (03:00-04:00): a fair measure

- Contrast is now read from exact mattes: `room_sheet` saves the flat page again without the boss and without Rivet, so the
  mask is his visible drawing and nothing else. The earlier Rivet rows measured crates and the King's car as often as him.
- Krump on foot: the old mask measured the empty suit he had climbed out of. On himself: 32 -> 43 to 46 (mean colour distance).
- The figure lift now also drops the grade's colour lean on the two bodies, so they keep main's own colours.
- The capture queue was broken until 03:53 (director's fix); one slot between 02:43 and 03:53.

## Cycle 5 (04:20-04:35): the headlight that never won

- Worst thing: a car drove past 60 people and no shadow moved. Cause: a street lamp and a headlight both had strength 1,
  and a body keeps its lamp until another is 1.35 times stronger, so beside any lamp a headlight, a shot or a blast could
  never take over. Fix: their gain in `lamp_shadows.json` is 1.5 to 1.6 (test: each takes a body from a lamp 2 m away).
- Also the film: people stood just outside the beam. The dev scene now walks them along the kerb and down the road.
- Exact mattes, play pitch, 37 poses, floor against body, light off -> on (median of the mean colour distance):
  bosses 31.6 -> 37.1, Rivet 29.5 -> 37.6. Kronk, Torque, Servo, Krump: no pose under main. King: 4 under, Rivet: 5 under.
- King: his pool (7 m) was smaller than he and his car, and on foot he shared one lamp with Rivet. He now has the 11 m
  light in every phase and Rivet his own; Rivet also has one in the depot at overtime. Re-measured next cycle.

## Cycle 6 (04:50-05:35): a blind reader, five unlabelled pairs

- He would rather play the lit version in 2 of 5 pairs (Torque, the car past the crowd), the flat one in 3 (Kronk, the King,
  the dusk street), each narrowly. His reasons, checked on the frames, all true:
  1. Pools near white swallow the pale swing arcs, which are part of a tell. Key light 0.6 -> 0.5, a fighter's own 0.7 -> 0.42.
  2. A leaping or rolling Rivet's shadow lay apart from him "like a second body". The silhouette now starts 9 px back under
     the body, and a roll or a lift fades it: the contact ellipse says where he is.
  3. The King on foot threw no shadow: that phase had no high side lamp. Added, and a test asks for one in every phase.
  4. A pale column stood on the floor behind Kronk: the figure lift also lifted the street. It now skips neutral mid greys.
  5. A parked car's beam began in front of its bumper: moved back 0.4 m.
- A boss on the street (`--gauntlet-boss=on`, seed 6, wave 5): the light follows Torque and Rivet, the road round them stays dark.
- The first dimming went too far: Kronk's storm wind-ups fell under main (28.9 -> 27.2, 28.9 -> 27.7), so did Rivet in three
  poses. Settled between: key 0.56, a fighter's own 0.5; a body's neutral parts keep half the lift; the King's light keeps up
  with his charge (22 m/s).
- 37 poses at 70 degrees, seed 1, light off -> on (median): bosses 31.6 -> 36.9, Rivet 29.5 -> 36.8. More than 3 % under main:
  the King's drawing 3 times, because his empty car goes dark behind him (his own body: 42.5 -> 43.8, one pose of five 4 %
  under); Rivet 3 times, each behind a magnet or behind Torque. He now has his own light in Torque's second phase.

## Cycle 7 (05:31-05:53, closed 07:15)

- A rolling Rivet still threw a detached oval on the street: the fade asked `c_tuck`, which is low at both ends of a roll,
  and my test asked the same thing. Both now ask `rig.clips.rolling()`. Seen on the retaken street clip: the ball has only
  its contact shadow.
- Final sheets, seed 1, 37 poses a pitch, light off -> on (median): 70 degrees bosses 31.6 -> 36.9, Rivet 29.5 -> 36.8;
  55 degrees bosses 31.5 -> 35.4, Rivet 29.7 -> 36.9.
- Rivet behind Torque in phase 2 is still 7 to 10 % under main at 70 degrees (16 to 21 % at 55): his own light did not
  help, because the ground round his legs is the thrown shadow. Thinner ink under the feet was the next step; not applied.
- A second blind read was prepared and did not run: the session hung from 05:53 to 07:12.
