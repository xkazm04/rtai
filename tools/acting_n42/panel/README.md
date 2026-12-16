# Read the street blind panel

Use the generated **review.html** by itself in an H.264-capable browser at 100% zoom.
It embeds 24 short clips. Each person sees a random one of two sets of 12, shuffled
again in their browser. One exposure per kind per format counts. Replaying a clip
does not add a judgment. A fresh reviewer can answer **Unsure** in any trial.
No connection, account, name or tracking service is needed. The reviewer saves one
anonymous JSON file when all 12 trials are complete.

Keep the private folder away from participants. Do not share earlier scores or
the key between reviews. Record the person count independently of the files.
A random session code detects duplicate files but cannot identify repeat visitors.

## What the clips mean

- The path is eight seconds of ordinary gauntlet movement. The existing dot renderer
  shows one second of trail and nearby partners. Paths are sampled every six ticks,
  played at 10 fps and projected at 32 px/m. The player and subject stay in view.
  Every subject moves at least one screen pixel away from its starting point. Long
  pauses remain eligible. The builder checks the roster of each wave against its result
  and excludes boss waves.
  It puts overlapping windows in different sets so no one sees the same moment twice.
- The silhouette is a reconstruction from post-draw pose, actual sheet cell, mirror,
  region, scale and actor movement. It uses alpha ≥128 at pixel centers. No outlines
  from shaders, shadows, props or effects are added. It stays at play scale.
- The color example is a native-size crop from the staged cast at 32 px/m. The stage
  supplies intent and marks. Appearance, hit timing, interruption and recovery use the
  game renderer. Daylight at 70° and a dark matte at 55° alternate by set. Neither
  staged example measures behavior in a crowded fight.

Paths and isolated clips are independent samples. Timing is normal in all three.
Screen fitting below native size is recorded in the response as a percentage.
The written report should distinguish desktop and reduced-size sessions.

## Rebuild

From the repository root, place four55.jsonl, four55.mp4, four70.jsonl and
four70.mp4 in one studio folder. Use the same feature flags in both runs. The
project's Node and Python toolchain, NumPy, Pillow and ffmpeg with ffprobe are needed.

```powershell
$studio = (New-Item -ItemType Directory -Force build/roles).FullName
$env:GTAI_ACTING_BUILD = git rev-parse --short HEAD
foreach ($pitch in 55, 70) {
    $matte = if ($pitch -eq 55) { "dark" } else { "day" }
    $env:GTAI_ACTING_TRACE = "$studio/four$pitch.jsonl"
    node tools/film/take.mjs acting_lab --out="$studio/four$pitch.mp4" --frames=720 --crf=13 -- --four --pitch=$pitch --matte=$matte --ticks=721 --acting-n42=on
}
Remove-Item Env:GTAI_ACTING_TRACE
node tools/gauntlet/kinds.mjs --out=build/paths --profiles=expert --seeds=5 --tracks-seeds=1-5 --waves=9 --game-flag=--acting-n42=on
$tracks = (Get-ChildItem build/paths/runs/*.tracks.json | Sort-Object Name).FullName
node tools/acting_n42/panel/assemble.mjs $studio build/panel $tracks
```

If two complete paths per role cannot be split into disjoint sets, add recordings and
rebuild the entire panel. Distinct trajectories are chosen before the answers arrive.
Never combine responses from different panels.

## Score privately

```powershell
$answers = (Get-ChildItem build/ballots/cast-*.json).FullName
node tools/acting_n42/panel/score.mjs build/panel/private/key.json $answers
```

Check for at least 20 independent people per kind and format. Keep each format
separate. Sixteen of 20 is 80%. Unsure counts against the identification rate.
Report the full confusion counts by kind and format. Each byScale row separates
native from reduced playback at the moment of the response. A short browser window
can reduce a clip even on a desktop. The pooled rate can obscure missed roles on
smaller displays. Keep the two rates and their sample counts visible.
Do not count automated probes, pilot judgments or repeated sessions as independent
human responses. A numeric result never changes the enemy register or its waivers.
