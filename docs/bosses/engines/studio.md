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

## Add an alternate ending

A tape sends discrete press and release pairs through the game viewport. Use
it for menu choices, rhythm taps and turn windows. Continuous driving,
pointing and steering still need separate control tests.

- Start from `tools/dev/field_tapes/03.json` or `09.json`. Follow
  `tape.schema.json`. Number actions from tick 1. A tape contains a known
  job ID, one allowed action per marked tick, expected duration and outcome,
  a subset of mission facts and captions for selected frames. The captions
  need not occur on an input tick. End the last caption by the end of play.
- Run `node tools/dev/field_tape.mjs 03` headlessly. It compares all the
  named facts and the finish tick. Use `--stills` for screenshots or
  `--film` to capture both the screen and the continuous alternate movie.
  Repeat with `09`. Inspect the receipt in `build/studio/alternate/<id>`.
  For Rewire also run `node tools/dev/field.mjs study 09` to check the
  individual forecasts under other decisions.
- Add an `alternateStart` in seconds to the studio shot list. The six-second
  cut must contain a reviewed frame. Inspect it again after changing the
  route. A different choice can invalidate the edit even if the ending
  stays the same.

For the boss montage, first capture both opponents with the `express`,
`edition`, `carbon` and `night` art IDs. Run
`node tools/dev/studio_reel.mjs boss`. The edit matches the clock when
switching styles within a move. An inconsistent set of review timings
blocks it. The cut contains 30 seconds from each encounter.

Finish the second review in this order.

```sh
node tools/dev/studio.mjs 02
node tools/dev/studio_reel.mjs 02 --refresh
node tools/dev/studio_verify.mjs 02
node tools/dev/field.mjs page
```

The verifier is read-only. It checks the studio's stills, cut list, source
bounds, frame counts and audio duration against the recorded hour. It needs
ffprobe on PATH. It cannot detect a bad pose, a muted mix or a cut at the
wrong dramatic moment. Watch each edit at normal speed as well.

The last command updates the live field gallery, including the wind-up quiz.
Omit the hour argument to leave earlier playtests intact. Keep the surrounding
folders when moving a gallery. The two studio pages point to their own
recordings, the shared style studies and the original frame archive.
The gallery's shot list links to `build/studio/edits-02.csv`. File paths
are relative to that sheet. The source and edit intervals start at frame
zero and exclude the out frame. For example, 894 to 1254 yields 360 frames
at 60 FPS. This is a cut list for an editor. The original source includes
the game's own audio. The exported edits add short audio fades.
The second edit also uses fixed gain changes in `studio_reel.mjs` for
consistency between quiet ambience and close impacts. Recheck audio peaks
when changing an in-point. The full movies keep the original mix.
Generated captures and local control probes stay outside Git.

## Read the evidence

At 1280 × 800 and a 60 FPS cap, a good mean can hide bad frames. Compare
the 95th percentile, worst interval and count at or above 25 ms. Measure
with capture tools idle. Report contention and any OS device resets.
The full runs are automated, so they do not establish blind readability,
comfort, skill balance or a guaranteed frame rate on a different machine.

The cuts preserve the game's own HUD, language and stylized violence. They
are review masters. A public edit needs a separate content review and
an appropriate language setting. No Steam asset or public post is created.
