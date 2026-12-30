# n45 card-steady: journal (start 19:07)

**Seen.** `yes-live/city_s1.mp4` s11-14: the health card turns see-through and back. Cause (proven by `dev/n40_roam/card_probe`):
`HudSee.covers` tests the foes' FEET points with a 40 px pad, every tick, with no dwell and a 0.2 s way both ways. A man
walking past a few pixels above the card turns it. Worst thing: half the see-through spells are under a second.

**Will be different.** Only drawn bodies count (`BossBarClear.body_rect`, as bar-clear does), a passer does not turn it,
a turn holds. Told by: changes per chase and spells under 1 s, same seeds (`card-end:` lines, old and new on one run).

**Found before writing.** bar-clear's hysteresis (near/free distance, hold before coming back) reused; `hud/see-through
corners` (2026-11-07) rejected fading for civilians: kept (only the fight's hostiles and Rivet count).
The city view is not built headless: the probe uses `dev/bench/bench_world.gd`. Headless the view is square: set 1422x800.
