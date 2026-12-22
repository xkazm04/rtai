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
