# Kronk carries his weight

## How it plays now

The front foot stays under the load as the rear leg folds in. Five ticks into the release a matching walk drawing takes over. The chassis dips and returns over thirteen ticks, with the magnet following its existing cable motion. A hit, hop or change of facing can interrupt the transfer.

## Implementation and evidence

The change is confined to the view. `project/features/bosses/kronk/kronk_transfer.gd` measures contact against the painted 288 px cells in five views. It draws two joined panels for the passing pose and changes the displayed row without stepping the gait clock. Reduced motion keeps the earlier cut. It requires the n40 pose set.

Run `node tools/bosses/take.mjs --boss=kronk --bot=humanduel --seed=1 --ticks=1250 --ppm=32 --follow=boss --res=1280x720 --movie --out=build/kafter -- --n40=on --kronk-n41=on`. The control omits the last flag. Both runs completed with zero script errors. Both logged existing cleanup warnings about resources, a canvas RID and the allocator.

The two probe arrays matched exactly across 1,090 ticks, including both health tracks and every recorded state, attack, position and facing. The first jab entered active at 187, the slam at 357, and the next jab at 617 led to a break at 619. The last jab entered recovery at 877. The comparison clip shows its release. The silhouette sheet is an isolated reconstruction of that jab from probe positions and facings with an unlit dark tint. It is a visual aid, separate from the live recorded fight. The standard boss tool cannot track this polygon rig's sole directly. No human playtest.

GUT passed all 27 checks in test_kronk_transfer, test_kronk_leg_pose, test_kronk_gait, test_kronk_beats and test_kronk_sway. The new tests check mirrored profile contacts numerically, the return row and an immediate break and turn.

## Still weak

The transfer covers releases from lunge and wide feet. Entry to the locked slam still stamps immediately. The boot changes paint on the walk sheet and the offset is capped on large displacements. A quick turn can still cut directly between drawings. At full speed the difference is brief.

## Calls for the owner

- Keep the matching first walk step? I recommend keeping it and judging the rear view in the slowed pair before extending it to the other poses.
- Ease into the slam as well? I recommend retaining the approved stamp on the lock tick.
