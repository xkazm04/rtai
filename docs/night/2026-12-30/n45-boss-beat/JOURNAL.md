# n45 boss-beat: journal

**What I saw.** Only two bosses call helpers in a normal launch: King (three bodyguards, his second phase) and Kronk (two
cultists at a time). Each helper is a small fight of its own (`BossAdds`) with its own clock; the conductor never sees them,
because they are no squad. **The worst of it:** in King's court, for a player who fights close, 9 of the 20 gang blows that
arrived came within 0.35 s of another one, 8 of them on top of King's own (seeds 1 to 10). In nearly every one the helper had
his arm up already when King began a quick jab, so no gate before the helper's wind-up can help.

**What will be different.** The helper whose moment is taken keeps his arm raised, turns with Rivet, and strikes half a second
after King. King waits for nobody. One can tell by the log (pairs within 0.35 s) and by a held arm on the screen.

**Two ways, same seeds 1 to 10, King and Kronk, two bots (pairs 18 today):**
- *gate*, the conductor's way (do not raise the arm until the moment is free, call the blow off if the boss begins): 1 pair, but
  King's gang lands 5.6 blows a minute on the close fighter instead of 12.6. Lost.
- *hold* (raise it as today, wait with it raised): 1 pair, 13.3 a minute. The wait comes off the idle end of his cooldown. Kept.

Then the spacing went from 0.43 to 0.5 s (Rivet stepping in makes the gap a little shorter than asked for): 0 pairs.

**On 20 unseen seeds (11 to 30)** 38 pairs became 0, but the helpers swung 12 % less often (noise -18 to -5). The log showed why:
three guards queue for the few gaps King leaves, and many of the blows they queue for end more than a metre short of Rivet.
So a lunge that cannot reach him now needs no turn and takes none. Judged on 20 other unseen seeds (31 to 50): 36 pairs to 1,
helper swings -1 %, boss blows -2 % (noise -4 to +1).

**On film** (King, seed 7, average bot): before, a guard lunges into Rivet while King's bar sweeps both; now he stands with his arm
cocked through the sweep and steps in after it.
