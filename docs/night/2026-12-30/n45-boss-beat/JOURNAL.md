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
