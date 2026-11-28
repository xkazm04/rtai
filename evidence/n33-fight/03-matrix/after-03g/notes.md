# Patrol cop hit art

When shot, the blue-capped cop clutches his shoulder, keeps his boots planted and brings his pistol back up with the same broad silhouette.

- [2026-11-27] DECISION patrol hit art: match each facing to its living planted walk, keep the struck pose and register its soles to the shipped hit cell. The profile shoulder drawing gets a slight taper below the cap to keep the sleeve span in range.

## Seed 1, tilt70, 64 px/m

Each pair reads **before / after**. The +24 standing pose is the denominator for each weapon. Both weapons use the shoulder atlas at +0, +2 and +6, then the planted walk at +12 and +24. The worst hit-frame differences after the edit are 3.0% for head width, 8.0% for shoulder width and 2 screen pixels for the sole.

| Weapon | Tick | Head px | Shoulder px | Ink px | Sole y px | Head / stand | Shoulder / stand |
|---|---:|---:|---:|---:|---:|---:|---:|
| Pistol | +0 | 27.76 / 38.49 | 42.27 / 42.58 | 1.29 / 0.91 | 224 / 223 | 0.737 / 1.021 | 1.073 / 1.080 |
| Pistol | +2 | 26.28 / 37.60 | 40.61 / 41.43 | 1.30 / 0.91 | 224 / 224 | 0.697 / 0.998 | 1.030 / 1.051 |
| Pistol | +6 | 26.92 / 37.98 | 41.34 / 41.79 | 1.30 / 0.91 | 223 / 223 | 0.714 / 1.008 | 1.049 / 1.060 |
| Pistol | +12 | 38.85 / 38.85 | 39.44 / 39.44 | 1.06 / 1.06 | 224 / 224 | 1.031 / 1.031 | 1.001 / 1.001 |
| Pistol | +24 | 37.68 / 37.68 | 39.41 / 39.41 | 0.93 / 0.93 | 222 / 222 | 1.000 / 1.000 | 1.000 / 1.000 |
| Gloria | +0 | 27.71 / 38.46 | 42.22 / 42.52 | 1.29 / 0.91 | 223 / 223 | 0.742 / 1.030 | 1.069 / 1.076 |
| Gloria | +2 | 26.13 / 37.54 | 40.43 / 41.34 | 1.30 / 0.91 | 224 / 223 | 0.700 / 1.005 | 1.023 / 1.046 |
| Gloria | +6 | 26.71 / 37.84 | 41.11 / 41.68 | 1.30 / 0.91 | 222 / 222 | 0.715 / 1.013 | 1.040 / 1.055 |
| Gloria | +12 | 38.85 / 38.85 | 39.44 / 39.44 | 1.06 / 1.06 | 224 / 224 | 1.040 / 1.040 | 0.998 / 0.998 |
| Gloria | +24 | 37.35 / 37.35 | 39.51 / 39.51 | 0.93 / 0.93 | 221 / 221 | 1.000 / 1.000 | 1.000 / 1.000 |

Head width is the screen-x span of the peaked cap's crown. Shoulder width runs between the outer edges of the visible jacket sleeves around the deltoids, excluding the hands and forearms. Both use landmarks on the source drawing projected by the sprite's actual flip and per-frame canvas transform. Ink is the mean thickness of the crown's upper outline over 13 samples between the crown flanks, projected perpendicular to the local contour using the recorded canvas transform. The cap crown offers a continuous visible line in both drawings. [Landmarks on the rendered figure](landmarks_64.png)

The observer photographed the game viewport, then drew the same texture cell and transform to a transparent viewport. Sole y is the last nonzero alpha row in its 320 px crop. The +12 Gloria recovery uses a living walk cell and lies three pixels below the different planted cell at +24. Both recovery frames reproduced before and after. The matrix contact strips and live gauntlet strip retain native pixel density.

[Pistol at 64 px/m](pistol_64.png) · [Gloria at 64 px/m](gloria_64.png) · [Live gauntlet at 32 px/m](gauntlet_32.png)

The live gauntlet used the pick view, wheel controls and a single pistol shot against a spawned patrol cop. Contact occurred at tick 53. The five samples use offsets from that contact.

## Gut fold

A heavy-round stagger on the reaction board shows the patrol cop fold over his abdomen in profile. From behind, his back hides his hands. The rear generation exposed both hands at the belt, so the final cell uses the original folded back and rear equipment, simplified to the new ink palette, with the generated lower legs and boots. The two feet keep their original contact heights. [Heavy-round capture at 64 px/m](gut_64.png)

## Death recoil

The generic bullet death opens with the cop leaning back, arms open, one foot lifted. The 64 px/m reaction board shows that opening from the side and rear. In each of the five source cells, the planted sole and raised sole register at their original x and y pixels. The pistol and Gloria matrix deaths select their own signature animations, so the generic death evidence comes from the reaction board. [Generic death capture at 64 px/m](thrown_64.png)

Each of the three atlases contains five 344 by 256 RGBA cells. The 15 original generations, their input references, prompts and deterministic assembly script are in the specified art round, `gtai-art/fight-n33/03g/`. The provenance manifest records each master's SHA-256 and shipping atlas.

With all three atlases installed, a fresh capture reproduced both 64 px/m contact strips and all five 32 px/m gauntlet frames byte for byte. Damage, contact timing, stagger and the other recorded simulation fields matched the baseline in all four matrix takes.
