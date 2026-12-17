# Lighting for a moving camera

The [selected missions](selected_missions.md) started with a painted target.
Three of them have a second review on December 17. Start a mission with
`node tools/dev/field.mjs play 01`, substituting the id below. The recordings
follow the playtest pilot through the same game as this launcher.

| Mission | Keep from the painting | Test in motion |
| --- | --- | --- |
| [01 · Shift Change](shift.md) · M09 | Brass diving lamps, pools of turquoise, aubergine smoke, the Don in ermine | Drop from a party view to a conversation. Keep Rivet, the person waiting on the Don and the offered hand readable above the dialogue box. Walk through the furniture and check that all three companions separate again on a turn. |
| [10 · Blackout Overpass](mail.md) · A02 | A dark flight corridor with hot exhausts, rain and a magenta wheel | Bank until a wing crosses the skyline. A red enemy, a missile and moving traffic below should have different outlines and velocities. Try a low roll with a structure overhead. |
| [04 · Last Exit](exit.md) · L05 | A battered coupe, festival masks, crowded balconies and lanterns reflected in the road | Watch the next bend through a collision. Check the rival’s brake lamps and the barrier against the wet surface. Follow one wheel through banking, a landing and a slide. |

Put depth into the shot before spending another pass on texture. Plan what
moves past the lens in the first second, what the player tracks and what will
still be recognisable ten seconds later. Save the strongest local contrast for
the actor or hazard. Light a location in a colour the player can recognise on a
return visit. Paint detail on surfaces that stay on screen. Give railings,
hulls, bodies, silhouettes and other sources of parallax their own geometry.

## Compare a change

Open `build/light/index.html` locally. Pick a scene and a moment. **Split**
compares the two cameras at the same tick. Drag the divider and select the
original run or hour one as the earlier version. **Play from here** starts
both gameplay recordings. Use the arrow keys to step while watching or switch
moments while examining stills. Use the PNGs for alignment. The **4K still** link opens the latest native
3840 × 2160 rendering of the selected moment with the interface hidden. The browser may
briefly show different frames while it seeks in two compressed movies.

**Clean HD** opens a 16:9 view with the overlay hidden. In-world effects
remain. Expect different framing from the 16:10 live window. The two
one-minute reels use the same cuts, twenty seconds of each mission at normal
speed. Each full recording includes the tail after the pilot finishes.

## Repeat the comparison

Run from the root with Godot, ffmpeg and ffprobe available. Each art pass
uses the same simulation and pilot. If a design change affects the route or
ending, capture a new baseline. Keep the existing review until the replacement
has passed its checks.

```powershell
$id = '01'
$env:RTAI_FIELD_TICKS = '1,30,53,188,343,482,540,780,1050,1450,1456,1800,1880,2160,2490,2580,2773,2940,3700,3920,4150,4353,4620,4777'
node tools/dev/field.mjs review $id
node tools/dev/field.mjs film $id
node tools/dev/field.mjs clean-review $id
node tools/dev/field.mjs clean-film $id
$env:RTAI_FIELD_TICKS += ',1278,1650,2320,3733,4103,4820'
node tools/dev/field.mjs clean-4k $id
Remove-Item Env:RTAI_FIELD_TICKS
node tools/dev/field.mjs bench $id
```

Repeat for `10` and `04`. Run each live benchmark on its own with recording
off. In `build/light/<pass>/<concept>/` preserve each set before running
another pass, using M09, A02 and L05 for the three directory names.

| Pass | Source inside build | Files to keep |
| --- | --- | --- |
| previous | `pick/takes/<concept>` | concept.png, numbered PNGs, review.json, film.json, play.mp4, bench.json |
| first | `field/<id>` | numbered PNGs, review.json, film.json, play.mp4 |
| final | `field/<id>` | same as first plus bench.json |
| clean | `field/clean/<id>` | numbered PNGs, review.json, film.json, play.mp4 |
| uhd | `field/uhd/<id>` | numbered PNGs and review.json for the optional 4K stills |

These files are local evidence. A fresh checkout contains the pilots and
tools. Historical captures stay with the review. Include all three UHD passes together or omit the entire `uhd` directory. To publish an intermediate
page run `node tools/dev/lighting.mjs --first` once first and previous exist.
For the complete set run `node tools/dev/lighting.mjs --final`, then
`node tools/dev/lighting.mjs --check`. The latter checks mission reports,
ticks, raster sizes, stream lengths, the manifest and the HTML.
`tools/dev/lighting.mjs` lists the precise stills and edit points.

## Rendering budget

`project/dev/field/lens.gd` supersamples only the 3D world. The linear factor
is at most two and tapers off at a target of 4,096,000 pixels. It never shrinks
a larger native window. Existing scaling, temporal AA and handheld settings
take precedence. The host restores scale and multisampling on exit. Run
`node tools/dev/field.mjs tour` and `node tools/dev/field.mjs walk` to exercise
the return path.

Compare the 99th percentile and the number of frames over 25 ms alongside
mean fps. A fixed-step recording always plays at its capture rate. When
there is a hitch, time the GPU and the scene updates separately. In Last Exit
the grandstand transforms were expensive to rebuild each time the visible
crowd advanced. Keep fixed poses cached and check the interpolation error
against the original road on tight bends. Physics and steering still use the
original road.

The dial in `project/dev/field/exit/dash.gd` shows how to draw a moving
instrument economically. Keep the printed dial in its own Control. The
needle follows the full speed value. The digits, countdown and boost bar each
invalidate their own drawing commands only when the visible value or colour
changes. Resize the layers together to retain the same transform as the HUD.
Check the edge where a colour changes without adding a segment, and advance
the needle by less than a single displayed unit. Both are covered by
`project/tests/unit/test_exit_dial.gd`.

## December 17, 2026 visual pass

The playable art is at `3abd1ac21`. Gallery support for the extra 4K
links is at `5f9f938b6`. The shots use Godot 4.7.2, Forward+ over D3D12 on a
Windows machine with an NVIDIA RTX Spark N1X. These are development builds
using the automated pilot. Neither capture resolution is a performance claim.

The first run started the mission directly. For the second, run
`node tools/dev/field.mjs bench-board 10` with each id. The host shows the
mission board for 270 frames before entering the game. Both runs use the
same resolution (1280 × 800) and a 60 fps cap with recording off. The table
excludes time on the board. Timing varies between runs.

| Game | Entry | Mean fps | 99th percentile | Frames over 25 ms | Slowest frame |
| --- | --- | ---: | ---: | ---: | ---: |
| Shift Change | Direct | 59.99 | 21.82 ms | 4 / 5314 | 63.82 ms |
| Shift Change | Via board | 60.02 | 21.94 ms | 3 / 5318 | 36.78 ms |
| Blackout Overpass | Direct | 60.01 | 21.74 ms | 7 / 3941 | 57.29 ms |
| Blackout Overpass | Via board | 60.03 | 21.76 ms | 4 / 3943 | 41.39 ms |
| Last Exit | Direct | 60.01 | 21.20 ms | 5 / 4250 | 46.92 ms |
| Last Exit | Via board | 60.01 | 21.01 ms | 4 / 4253 | 69.49 ms |

On the direct starts the longest intervals fell near simulation ticks 133 to
137. Inspect the first three seconds separately when comparing builds.
After a board start the largest in-game interval fell within the first
quarter second for all three missions. Each 269-interval board sample also
contained one frame over 25 ms. Menu peaks were 35.76 ms for Shift Change,
65.19 ms for Blackout Overpass and 61.61 ms for Last Exit. Launching from
the board alone does not eliminate the startup hitch.

Two practical lessons from the race came from timing individual drawing
and update routines. Rebuilding the spectator rows and redrawing every
gauge every frame both consumed CPU time. In spot checks on the route,
caching spectator positions brought the crowd update from 8.22 ms to 0.99 ms
at the 99th percentile. Retaining the dial artwork then produced identical
pixels on 50 before and after frames of the same art pass.

Use the full movies to check effects that accumulate as frames are drawn.
For example, one road stain visible at tick 780 in the Last Exit film is
missing in the accelerated still for that tick. A rolling vehicle can briefly
overlap a barrier or another car. The wet road uses approximate reflections.
The timings and route checks do not measure controller comfort or the
readability of alternate routes for a first-time player.
