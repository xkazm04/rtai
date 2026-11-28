- [2026-11-27] DECISION foes n33 thug claw tell: the thug card now draws its strike (row 2) and recovery (row 3) from `swing_tick + telegraph_ticks`, because `FoeAttacks.swing` never writes `shot_tick` for a melee strike; in play the claw thrust is now seen (take `claw_tell64`, seed 8 wave 6), mutate 5/8 on the attack_row lines.

# Thug claw tell in play (b19c)

- Cause: `attack_row` read `arena.tick - shot_tick`, which a melee swing never sets, so the card jumped from the lock cell to the walk cell. Fix `dfe90e885` (view only, `foe_thug_card_view.gd` `strike_age`); test `test_foe_thug_tell_row.gd`.
- Pick: no wave in the gauntlet table is thug-majority (waves have 11-13 foes; thugs unlock at wave 6 and top out at 4). The bot dies before wave 7 on most seeds (seed 23 average dies wave 5, expert wave 6; seed 11 expert wave 4). Taken: seed 8, wave 6, expert, 3 thugs + 8 others (highest share reachable), `--follow=robot_thug --ppm=64 --seconds=15`, left `e4927ff3c`, right `rev:dfe90e885`.
- Take: `C:/Users/kazda/kiro/gtai-masters/n33/foes/claw_tell64_{left,right,side}.mp4`; side is 15.0 s, 1920x1080 (the tool's side film), 60 fps, 9.4 MB. Strip: `evidence/n33/foes/item2/tells/claw_tell64_play.png` (t = 4.5 s, 4 frames at 6 fps; top row left, bottom row right).
- What the player sees: left, the followed thug keeps its walk cell until the hit lands. Right, the thug braces (wide stance, arm drawn back), then raises the open claw above its head, then the hit lands: a readable draw-back and thrust where before there was none.
- Feel: a thug now visibly winds up and rears its claw before it hits, instead of just standing next to you and damage appearing.
- Mutate (`--lines=58-75`, 8 of 13): killed 5 / (5 + 3 survived) = 62.5 %. Survivors: line 69 `and -> or`, line 69 `0 -> 1`, line 71 `- -> +` (the fallback-to-shot_tick branch is not pinned by a test).
- Not done: the three survivors are not killed by new tests; wave is not thug-majority (see pick); only one swing sequence was framed.
