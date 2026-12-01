# Machine walks and warden facings

Branch `n36-feet` began at `28ab137b1` (`int-n36`). In this report M/ means C:/Users/kazda/kiro/gtai-masters/n36/feet/.

## F1 · Base measurement

Fixed-camera renders at 60 Hz and 32 px/m used the roster walks, 1.6 m/s for the shield robot and 1.8 m/s for the war machine. Neither has a run. The figures below are the greatest sole displacement within a complete support stance and the greatest body displacement between consecutive drawings or held frames, both in screen pixels. Limits are 2 and 12 respectively.

| Kind | Pitch | Profile sole / body | Down-right sole / body |
| --- | ---: | ---: | ---: |
| Shield robot | 70° | 4.06 / 6.05 | occluded / 11.79 |
| Shield robot | 55° | 5.24 / 7.13 | occluded / 7.16 |
| War machine | 70° | 18.15 / 15.45 | 27.94 / 14.06 |
| War machine | 55° | 20.60 / 14.58 | 24.23 / 11.09 |

Capture command was `node tools/art/cast_feet.mjs build/n36-feet/before 32 shield_robot,war_machine`. For the war machine the table uses the existing eight-drawing pad reader from `tools/art/cast_war_feet.py`. The stock analyzer dispatches this actor to its four-drawing reader even on the shipped eight-row strip. The shield's down-right detector declines the measurement because the old slab obscures the boot. Measurements are in `M/measurements/before.json`.

## F3 · Appliance warden

PASS. For each of the eight ordinals, a settled prologue patrol warden held the catch pole at the requested facing. A scratch scene derived from the game's cast lineup compared the displayed texture, column and flip on the actual head card with `RigHeadCard.frame_of`. All 32 combinations passed at 55° and 70°, at 32 and 64 px/m. The side views show the pole running continuously from the gloves to the loop. The mirrored profiles retain that grip and the loop clears the ground. The lowered loop in the frontal view stays attached. Both pitches keep the cap and waist chain. No warden art edit was needed. Review `M/warden_octants_64ppm.png` and `M/warden_octants_32ppm.png`.
