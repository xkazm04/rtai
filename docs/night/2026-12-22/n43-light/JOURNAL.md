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
