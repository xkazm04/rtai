# n32 melee 02g: plasma sword wide sweep in real play

Commands (env: GODOT_BIN, APPDATA as in the brief):
- `node tools/melee/play_take.mjs --label=before --weapons=plasma_sword --seed=7 --frames=1500 --ppm=32 --game-flags=--melee-sweep --tag=02g --out=C:/Users/kazda/kiro/gtai-masters/n32/melee/02-plasma`
- same with `--label=after --game-flags=--melee-sweep,--plasma-wide`
- `play_plasma_side.mp4`: ffmpeg scale 960 + drawtext ("main" / "n32 wide sweep", worked) + hstack.
- `node tools/melee/play_baseline.mjs --label=wide --seeds=20 --waves=4 --weapons=plasma_sword --sweep --plasma-wide --out=evidence/n32-melee/02-plasma/baseline-wide`

Files (gtai-masters/n32/melee/02-plasma/): `before_play_plasma_sword.mp4` 25.0 s, `after_play_plasma_sword.mp4` 25.0 s,
`play_plasma_side.mp4` 25.0 s 1920x600. Source films are 1280x800, not 1080p (the tool's movie window comes out 1280x800
on this machine; not changed, tool edit forbidden). Both start in wave 1 (cop wave, HUD timer from 0 s). frames.json: 2 entries added.

Frames (`g/swing_a|b|c.png`, side by side, main left, n32 right, video t = 8, 11, 13 s):
- a: Rivet stands among a cop group with kills already down on both sides; the right side shows no obvious wider arc, the blade is a short amber stub.
- b: Rivet swings into a cluster at the kerb; on the right the glowing blade and a bigger burst of red/white spray reads slightly larger, the cops beside the swing die in the same swing.
- c: Rivet just after a swing, a pile of fresh kills and blood behind him on both sides; the right has a bit more spray around the hit point.
Honest read: at 32 px/m the wider sweep is not clearly visible as an arc in stills; the glow and the hit spray are the visible part. The two runs diverge physically after the first differing hit, so frames are not pixel-aligned.

DPS (`baseline-wide/wide/`, n = 20 seeds, waves 4, --sweep --plasma-wide): 585 swings, 560 hits, 710 own kills.
kills/swing mean 1.227 sd 0.132 (pooled 1.214) vs before 1.207 sd 0.146: +1.7 % (mean), inside +-15 % and inside the
+-0.065 se noise band. Hits/swing 0.959 sd 0.041 (before 0.962). Damage taken per run 59.5 sd 31.7 (before 57.8), 0 deaths,
wave 4 all runs, mean run length 3994 ticks sd 833 (no before figure for time-to-clear in before.md). Single-target DPS is unchanged;
the wide sweep adds no bot advantage, it only pays when a group is in front.

Not done: 1080p films, a frame that catches the sweep mid-arc at 64 px/m.
