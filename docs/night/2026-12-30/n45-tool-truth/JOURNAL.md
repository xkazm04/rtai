# n45 tool-truth: journal

31 December 2026, 03:30.

**What I saw:** three tools say something false, each for a plain reason.
1. `city_frames` starts the game's own main scene, and `boot.gd` warns there about every flag the registry does not list. The entry's own
   flags are such flags; the runner checked them a second earlier, then counts the warning as a fault.
2. `krump_look`: a boss who beat Rivet remembers him (`RunMemory`, n43), and the memory lives as long as the engine. The next seed meets a
   boss who has learned. Seen: seed 2 alone and after seed 1 differ from tick 0.
3. The kill lab: since the weapon wheel, Rivet starts with bare hands and the wheel puts the lab's gun away on the first tick. So the lab
   fires **no gun at all**, not only not the electro gun. Seen: 420 ticks, 0 wounds, 0 deaths.

**The worst thing:** the third. A film of the kill lab shows two men who stand there, and nothing says why.
**What will be different, and how one can tell:** a good run ends in "ok"; seed 2 has one hash, alone or in a row; the lab's guard dies.

## What came of it
- 03:41 Krump: seeds 2 and 3 alone and in a row are the same row for row; at 03:53 seed 2 again over 5000 ticks. The memory was the whole cause.
- 03:43 kill lab: electro gun, pistol and gatling each land their own signature death. Drawn past the wheel as guns-all does it for a bot.
- For item 2 I had two places: in `ArenaSession.open` (one line for all) or in each lab. The first is the game's, and a player's retry is
  meant to be remembered. So: each lab, and a Node test that names a lab without it. It found five I had missed by reading.
- For item 1: registry rows for a lab's own flags are forbidden (FP-1), and a quiet `boot.gd` would hide a player's typing mistake.
- Found by reading: 40-odd labs with their own flag of seeds took `--seed=6` and played their default; six labs set the launch line afresh
  and dropped `--n45=on`; `car_table --case` was read by nobody.
- My mistake: an edit script stopped half way at 03:37 and I ran the tests on the half; the parse error showed it.
