# Reviewing the playable revisions · 17 December

This is a record of the December exercise. The [subengine library](README.md)
has the current play commands. The following instructions apply to a retained
copy of the local recordings and report.

Open `build/round/index.html` in that checkout. Everything on the page
runs offline. The films use scripted inputs in the playable Godot scenes.
To try the controls, use `Play board.cmd` or the matching `Play <badge>.cmd`
in that folder. Use `Play B1.cmd` for the boss workshop. The launchers depend on the repository, Node and the local
Godot installation. None of the scenes writes campaign progress.

## What to try

| Mode | Try this in the scene | What to look for in the report |
| --- | --- | --- |
| [01 · Shift Change](shift.md) | Open the casebook during the walk, pick a lead and check it again after collecting a signature. | Compare the reply highlight against Brine's coat and check how much of the room remains visible during testimony. |
| [02 · Relay Run](relay.md) | Shoot a carrier, rewind and time the catch to charge the next shot. | Switch from the full run to Catch. The palm opens on the rewind. Watch the trigger finger and rear spindle during recoil. |
| [04 · Last Exit](exit.md) | Enter a narrowing road beside another car, then sound the horn at a crossing. | At eight seconds, two thrown performers rebound from the same gate. The horn and car contact produce different reactions. |
| [06 · Silent Manifest](silent.md) | Compare a short move with a dash, preview the patrol and risk an exposed shot. | Two actions per turn. The alternate duct route can avoid detection and leave all porters alive. |
| [08 · Dockstrike](dock.md) | Select the forge and a pump, buy gunners and take the original squad down the other lane. | Forge rally shows the split. Flank shows four queued orders and the timing of a radio jam. |
| [09 · Rewire](rewire.md) | Spend a move before playing Punch. Try a gold hex, a shot across the board or a push at the edge. | The second route opens all three locks while the dealer survives. |
| [10 · Blackout Overpass](mail.md) | Bank across a searchlight, hold a lock and fire a missile. | City pass shows twenty continuous seconds. The full flight continues beyond the bridge to the mill and docks. |
| [B1 · Servo](boss.md) | Try a three-hit sword sequence, paced pistol shots, then sustained fire into the double guard. | Three weapons shows six seconds per kit. Each separate tab contains the complete fight and its controls. |

03, 05, 07 and B2 retain their previous recordings. The old unarmed style
runs remain available under the workshop bosses. The comparison for 08 starts
with the bridge repair concept, since this is the first playable combat version.

## Compare the motion

**Before & after** opens a 50-second split-screen MP4. Each pair lasts five
seconds and keeps both 1280 × 800 images at their native size. The earlier
version is on the left. The right side supplies the sound. The films use
similar situations, with the timing allowed to differ on redesigned routes.
For Dockstrike the left side shows the earlier static concept. Servo has
separate chapters at 0:35, 0:40 and 0:45 for sword, pistol and machine gun.

To make this optional video, run `node tools/dev/round_pairs.mjs` after the
first publication. Run `node tools/dev/round.mjs` again to attach it. The
pair generator defaults to Segoe UI Bold on Windows. Set `RTAI_PAIR_FONT`
to a local bold sans-serif font file elsewhere. It needs FFmpeg with drawtext.

## Reading a shot

Select a thumbnail for the original still, then choose **Play from**.
Choose **Loop at ½×** on a still to see it in motion. Use **Loop 2s** to repeat the second on either side of the current time.
Slow playback makes it easier to see a forearm or tyre change direction.
The ±1 frame controls seek in 1/60 s increments. The displayed timestamps
are local to each clip. A simulation tick numbered one corresponds to the
first frame at time zero. Video decoders can round seeks near a frame boundary.

On the individual Servo fights, **Inspect attacks at ½×** jumps to a
recorded hit, deflection, burst, reload or aim lock. The arrows step through
matching events. The distance shown is between combatants at the recorded
cue. Shot times come from the game and match the trace or blade checks.

**Compare stills** pairs each new take with an earlier one. These pairs can
have different simulation ticks and camera positions. **Play vs film** on a
still in 01, 04 or 10 uses the same tick at two rendering budgets.
The **4K** gallery contains 45 HUD-free PNGs from separate 3840 × 2160 renders.
The framing changes slightly from the 1280 × 800 review movies.

In **10**, switch between **City pass** and **HUD-free** for the opening
20 seconds with and without instruments. The HUD-free tab uses a separate
1920 × 1080 render and links directly to the matching 4K stills. To make
another copy, take the first 1,200 frames of a fresh
`node tools/dev/field.mjs clean-film 10` recording, preserving stereo
sound at 48 kHz. The viewer includes the optional H.264 file at
`build/round/10/city-clean.mp4` when you run `node tools/dev/round.mjs`.

The page keeps feedback in the current browser under a key separate from
the first review. **+ Timestamp** pauses the clip and inserts the take name
and position into the note. Export Markdown from **Notes** before moving
the folder, changing browsers or closing a session with storage disabled.

## Recheck the report

Run the following from the repository root with FFmpeg and ffprobe available.

```powershell
node --test tools/dev/round_evidence.test.mjs
node tools/dev/round.mjs --check
```

The test uses small fixtures. The report check requires the actual local
recordings, the previous `build/review/index.json`, and the evidence under
`build/round`. A clean checkout contains the playable code and generator.
Keep the previous review's media directories in place. A report check reopens
the existing evidence and compares the generated manifest, viewer and
launchers to their on-disk versions. It does not launch a new game.

- Run `node tools/dev/round.mjs --prepare` after replacing the source movies.
  It creates the 60 s reel, 18 s weapon comparison and 20 s flight. The cut
  list uses source seconds from each take's `notes.json`. Adjust the audio
  trim in the generator when recording a new mix.
- Run `node tools/dev/round.mjs` to refresh the page after the timings are
  ready. Use `--render` to regenerate the cuts and publish in one pass.
- A pilot can reproduce an outcome even when a controller binding is broken.
  Exercise the controls in a window as well. Use `node tools/dev/field.mjs walk`
  and `node tools/dev/field.mjs tour` for board transitions. For the individual
  missions see the links above. The live pass for a single scene is
  `node tools/dev/field.mjs bench 08`. The three armed fights use
  `node tools/dev/servo_take.mjs bench`.

## Reading the live test

The **Run data** table covers the seven revised missions and three separate
armed duels. The tests cap rendering at 60 fps. All timings measure the
interval between completed renders in a window. The active duration column
counts simulation ticks divided by 60, excluding the result screen. The
number of renders can differ from the number of simulation ticks. In Servo,
the combat sampler skips the opening entrance. The clip and its simulation
tick counter include that entrance.

The frame time chart starts on each run's highest peak. Each interval
is assigned to the elapsed second in which it began. The last bar may
cover a fraction of a second. A gold outline shows the selected bar.
Use the slider or arrow keys to inspect surrounding seconds. Median
and peak timings are local to the selected bar. P99 and the count of
intervals at least 25 ms long in the table cover the entire run.

At 1280 × 800, the interactive 3D pass runs at 1× in Shift Change, 1.25×
in Last Exit and 1.65× in Blackout. The movie and regular still captures use
2× in these three scenes. The game keeps UI coordinates and resolution
unchanged. Handheld and caller-owned scaling policies take precedence.
