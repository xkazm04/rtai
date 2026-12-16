# Review and recording workflow

Use the studio page to judge motion, play speed and legibility. The art tab
is an illustration. The stills and video are Godot output. The previous
image is a saved game frame, generally matched by situation or move. Input
and timing changed, so the two images need not be the same instant.

## Produce a snapshot

1. Run a review per job. Set `RTAI_FIELD_TICKS` to a comma-separated list
   of specific positive ticks for more stills. Run the same job with
   `node tools/dev/field.mjs bench 01` and `node tools/dev/field.mjs film 01`.
   Substitute each job id. The page requires matching route, outcomes, result
   details, duration and viewport size. If they differ, repeat those passes
   on one revision.
2. Run `node tools/dev/boss3d.mjs review` and `training`, then `bench`.
   Record `film servo express` and `film kiln express` with that CLI. The live
   boss benchmark reports intervals during combat. Its count of simulation
   steps to victory must match the review before the page shows the numbers.
3. Edit the marks and shot starts in `tools/dev/studio_notes.mjs`. For the
   first review check the additional shots in `tools/dev/studio_reel.mjs`.
   A mark chooses the nearest actual review frame. Movie in-points are seconds
   rounded to native ticks. Keep cuts inside the playable section.
4. Use `node tools/dev/studio.mjs preview` to check layout while work is in
   progress. For a finished review run `node tools/dev/studio.mjs 01`, then
   `node tools/dev/studio_reel.mjs 01 --refresh`. Use `02` for the whole
   collection. Rebuilding the same hour updates its own files. Keep the
   earlier hour when editing the later one.
5. Inspect `build/studio/index.html`. The two snapshots are `hour-01.html`
   and `hour-02.html`. The original game images come from
   `build/field/history/03`, if present. Concept art comes from
   `build/genres`. These local relative paths require no web service.
   For an edit, take the uninterrupted `select.mp4` or the whole recording
   inside `build/studio/cuts/<hour>/<id>`. The one-minute showreel keeps
   original game audio with short fades at the joins.

## Read the evidence

At 1280 × 800 and a 60 FPS cap, a good mean can hide bad frames. Compare
the 95th percentile, worst interval and count at or above 25 ms. Measure
with capture tools idle. Report contention and any OS device resets.
The full runs are automated, so they do not establish blind readability,
comfort, skill balance or a guaranteed frame rate on a different machine.

The cuts preserve the game's own HUD, language and stylized violence. They
are review masters. A public edit needs a separate content review and
an appropriate language setting. No Steam asset or public post is created.
