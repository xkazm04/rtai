1. **His blows throw Rivet now (`knock_m`, 0.6 m a jab to 4 m the ram). Keep it, and on the other four bosses?**
   Recommendation: keep on King; play it before spreading it. It gives his heavy blows weight, and it also throws
   Rivet out of the follow-up, which makes the fight a little easier for a good player.
2. **Rivet's blade now moves him a third as far (and the car not at all). Right weight?** Recommendation: keep
   0.35. If hits on him feel dead in the hand, 0.5 is the next value to try (`king.json` `stride.shove_k`).
3. **A perfect parrier still pays little (perfect duel bot: 25 hp lost in 59 s on the final build; 17 at the base,
   14 after session 1).** The human bot wins every fight in about 61 s with one death (the brief aimed at about two
   in three). The perfect bot reads the exact tell length, so no fair feint or delay costs it anything. A parrier is
   only made to pay by a blow that can be neither parried nor walked out of for free, and the doctrine says every
   blow stays told and answerable. Recommendation: accept it for act 1's boss (he is the teaching duel), or allow
   one two-beat blow like Krump's backhand. Your call: it is a doctrine line.
4. **Bursts of three and a 1 s breath in which he backs off and flips a coin.** Recommendation: keep. If the
   breath reads as him giving up pressure, 0.7 s is the next value (`king.json` `rhythm.breath_s`).
5. **He sidesteps one swing in five seconds.** Recommendation: keep; if a whiff you did not cause feels unfair, make
   it once per 8 s (`steps.side.cd_s`) rather than remove it: it is his only dodge.
6. **Attack poses for his card (generated art).** Not done: the lane file said polish, not new sheets. It is the
   one thing that would lift the look most now. Recommendation: yes, as the next art job (3 cells x 5 facings).
7. **After a death Rivet respawns about 98 m from the King, at the boulevard's west end.** The King now walks out to
   meet him (he used to stand pinned to his own car for 14 s), but it is still about 10 s of walking per death, and
   the rest of the fight is fought near that end: in the final full-fight take a third to half of the boss camera's
   screen is plaza for its last ~30 s.
   Recommendation: in a boss fight respawn Rivet 20-25 m from the boss (the arena's respawn, shared by all five
   bosses, so not changed tonight).
8. **He aims his tells on foot where a circling Rivet will be when the blow lands (`king.json` `aim.orbit_lead_k`
   1.0).** The zone is drawn there from the tell's first tick. Recommendation: keep. If a circling player feels it
   as unfair, 0.6 is the next value; 0 turns it off.
