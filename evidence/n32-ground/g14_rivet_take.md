# n32-g14: armed Rivet gauntlet take before | after the bob rows - NOT DELIVERED (no armed seed found in time)

Started 04:47, stopped 05:10. No film, no masters, no frames.json entries. Status: NEED (a seed whose bot takes one of the 13 weapons).

## What was found (reading + takes)
- Rivet starts every gauntlet run bare. A weapon arrives only as an upgrade card after a cleared block (`gauntlet_bonuses.json`
  `weapon_*` rows; at wave 1 only electro_baton, gloria, katana, pistol qualify; hand_cannon, machine_pistol from wave 2; chainsaw,
  plasma_rifle, flamethrower from 3; plasma_sword 4; rocket_launcher 5; gatling 6). The bot (`--pick=random`, `BotPick`) takes a random
  offered card, so the held weapon is not a function of `--seed` that can be read off without running; there is no log line for it
  (only the offer cards are visible in a still).
- Takes run (HEAD arm `--rev=f09b42d73`, 32 px/m, `tools/ground/play_take.mjs`, about 3 min per 1800 ticks, 6 min per 2700):
  - seed 10, 2700 ticks (`build/n32/g14/after`): wheel slots all locked at 2025 ticks (wave 2), Rivet bare. Not armed.
  - seed 1, 1800 ticks (`build/n32/g14/probe1`): wave 1 offer was Tonnage / Gloria / Max health; the bot took Tonnage (ghost form),
    not Gloria. Not armed.
  - seed 2, 1800 ticks (`build/n32/g14/probe2`): wheel locked at wave 2, 4.5 s. Not armed.
- Sim identity between arms was not tested (the before arm `d772bcb6b` was never run: no armed seed to compare).

## How to finish
Find the seed cheaply with a headless probe that logs the picked card per wave (needs a dev script, outside this brief's allowlist),
or use `tools/dev/run.mjs` on `res://dev/gauntlet/gauntlet.tscn` with `--pick=greedy` if the profile values a weapon. Then run
`play_take.mjs --rev=d772bcb6b|f09b42d73 --seed=<s> --ticks=<pick tick + 900..2400>` per arm, `--side`, and the 64 px/m pair.

What a player now feels differently: not filmed here; the lab figure stands (g12: armed sprint helmet travel worst row 19 -> 3 px at 32 px/m).
