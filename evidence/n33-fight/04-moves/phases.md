# Rivet's move phases at 32 px/m

Measured product commit `46f2690aeab023275e826c019274e786c20dd01f`. One stationary, east-facing wheel press per move in an empty gauntlet street, tilt70, 60 Hz. The Gatling trigger stayed held until its first round. Tick 0 is the press. Each row starts from the sampled rest pose at tick −1.

The katana already shows its fully extended thrust at tick 0. Its body then travels 0.55 m, reaching full distance at tick 5, one tick before nominal contact. The pistol fires immediately and kicks 2.56 screen pixels. The Gatling is the only gun with visible anticipation.

| Move · 46f2690ae | Anticipation ticks | Drawn contact tick | Sim contact¹ | Follow ticks² | Recovery ticks³ | First rest tick | Flash ticks | Recoil px / return ticks |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Claw rake (shipped jab) | 3 | 3 | 4 | 2 | 19 | 24 | — | — |
| Katana | 0* | 0 | 6 | 5 | 26 | 31 | — | — |
| Electro baton | 2 | 2 | 3 | 0* | 17 | 19 | — | — |
| Plasma sword | 6 | 6 | 7 | 18 | 13 | 37 | — | — |
| Chainsaw tap | 10 | 10 | 11 | 10 | 18 | 38 | — | — |
| Pistol | 0* | 0 | 0 | 0* | 9 | 9 | 3 | 2.56 / 9 |
| Machine pistol | 0* | 0 | 0 | 0* | 9 | 9 | 2 | 2.39 / 9 |
| Gloria | 0* | 0 | 0 | 0* | 9 | 9 | 2 | 2.90 / 9 |
| Gatling | 29 | 29 | 29 | 0* | 30 | 59 | 2 | 2.26 / 9 |
| Hand cannon | 0* | 0 | 0 | 0* | 9 | 9 | 4 | 2.62 / 9 |
| Plasma rifle | 0* | 0 | 0 | 0* | 9 | 9 | 3 | 2.60 / 9 |
| Flamethrower | 0* | 0 | 0 | 0* | 9 | 9 | 7 (jet) | 2.25 / 9 |
| Rocket launcher | 0* | 0 | 0 | 0* | 9 | 9 | 2 | 1.69 / 9 |
| Assault rifle (street pickup) | 0* | 0 | 0 | 0* | 9 | 9 | 3 | 2.72 / 9 |

\* 0 (not drawn). A dash means the metric does not apply. A question mark would mean unmeasured. The live claw selects `claw_rake` on every attack. The legacy `claw_1` jab, `claw_2` backhand and `claw_3` slam require a different `single_swing` setting. The gauntlet's weapon offers and its rifle pickup supply no throwable.

1. **Drawn contact** is the first strike or discharge pose. **Sim contact** is the first active melee tick from `combo.lands()`, or the round leaving the gun. Victim impact depends on distance and facing. No victim was in these takes. The live sweep tested ticks 2–9 for claw, 4–11 for katana, 1–7 for baton and 5–15 for plasma sword. The saw stayed in its timed bite after release, with nominal land pulses at 11, 22 and 30. Its cut predicate was true from 9 through 33.
2. **Follow** runs from drawn contact to the last forward extent. For the claw this is the crescent's last advancing angle. For the katana it is the forward lunge. The saw and plasma each hold a single baked strike drawing and rock upright. Tracking the distal tip through that rotation gives a further **0.17 px** for the saw and **1.06 px** for plasma. Their 10 and 18 elapsed ticks therefore include time spent holding essentially the same image. The baton reaches its maximum when the strike cell appears. Guns reach peak kick on the discharge tick.
3. **Recovery** runs from that endpoint to the first rest tick, including any held cell. Rest requires the original figure, frame and transform, with the weapon trail or spin whirl cleared. This measures Rivet and his weapon. A projectile or an ejected casing can continue moving. Gatling returns the gun and arm nine ticks after firing at 29, and the whirl finishes at 59.

## Recoil visible on the weapon

The first pair below tracks a point on the metal bore rim from the ready drawing to the firing drawing, including the arm changing pose. The second pair isolates the kick by comparing that same fire-cell point with and without the card's observed rotation. Both use the real pivot, scale and tilt70 camera basis. Right and down are positive. Landmark placement on the source art is approximate to about two source pixels. Every measured gun returned its arm and weapon at shot +9. The facing cell returned at shot +7, with two ticks of lean remaining.

| Gun · 46f2690ae | Total bore movement (x, y) px | Movement from kick (x, y) px | Visible flash or nozzle ticks |
|---|---:|---:|---|
| Pistol | +7.19, −3.46 | −1.45, −2.10 | 0–2 |
| Machine pistol | +11.31, −15.26 | −1.65, −1.73 | 0–1 |
| Gloria | +8.66, −3.43 | −1.42, −2.53 | 0–1 |
| Gatling | +6.40, +15.47 | −0.80, −2.12 | 29–30 |
| Hand cannon | +17.02, −18.68 | −1.70, −1.99 | 0–3 |
| Plasma rifle | +5.31, +8.64 | −1.41, −2.19 | 0–2 |
| Flamethrower | +6.79, +15.53 | −0.89, −2.06 | 0–6, painted jet on the fire cell |
| Rocket launcher | −2.60, +2.38 | −1.16, −1.23 | 0–1 |
| Assault rifle | +11.41, +5.88 | −1.55, −2.24 | 0–2, pickup rifle's stand-in muzzle FX |

## What the strips show

- **Katana.** The blade is horizontal and fully out at press. The planted-background crop shows the whole figure sliding forward on ticks 2–5. The blade draws back at 8, holds there through 30, then jumps to the upright guard at 31. [Katana strip](strip_katana.png)
- **Claw.** The raised pincer stays back on 0–2. An ink-edged crescent appears at 2, the arm snaps out at 3, and the crescent advances through 5. Its last fragment is visible at 6. The lowered hand stays out through 23 and returns at 24. [Claw strip](strip_claw.png)
- **Pistol.** The large flash is visible at 0–1, a small painted flash remains at 2, and the muzzle is clear at 3. The ready cell returns at 7. The remaining rotation is small enough that the last two ticks are easier to distinguish in the transform trace. [Pistol strip](strip_pistol.png)

## Reproduction

The probe drives `MatrixInput` through `StagePilot`, then samples the posed head-card texture, frame, transform, clip clock, visible trails, trigger and sweep state once per simulation tick. The windowed run reads back pixels after drawing and keeps the crop fixed on the starting ground point at 64 px/m. The 32 and 64 px/m runs selected the same cells on the same ticks for all three strips. Gun flash duration combines the visible fire cell (including its flashless twin if selected) with the active external muzzle effect. The pickup rifle follows `BareGunFx` and the other guns follow `FxView`.

Use `tools/dev/run.mjs` with entry `res://dev/fight_n33/moves/move_measure.tscn`, `--out=<absolute-directory>` and `--commit=<full-product-commit>`. The entry declares fixed 60 fps. For strips add `--windowed --strips`, use a separate output directory and pass engine option `--position 0,1440` through the runner's exported `main` and `runGodot` adapter. Set the APPDATA and GODOT_BIN from the measurement brief before running.

The raw trace retains ticks −1 through 90 for every move. Running `python phase_summary.py <film-directory>` in this evidence directory recomputes the summaries and assembles the strips at their native pixel size. [Per-tick readings](phase_ticks.json) · [Summary and source-art landmarks](phases.json) · [Measurement probe](../../../project/dev/fight_n33/moves/move_measure.gd)

The headless phase run and D3D12 strip run both returned 0, with fresh output and zero script errors. The headless log contains a kill-shader compiler diagnostic. Both runs logged retained Godot objects and resources at shutdown. The visual check above uses the rendered D3D12 frames.
