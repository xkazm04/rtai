1. **His blows throw Rivet now (`knock_m`, 0.6 m a jab to 4 m the ram). Keep it, and on the other four bosses?**
   Recommendation: keep on King; play it before spreading it. It gives his heavy blows weight, and it also throws
   Rivet out of the follow-up, which makes the fight a little easier for a good player.
2. **Rivet's blade now moves him a third as far (and the car not at all). Right weight?** Recommendation: keep
   0.35. If hits on him feel dead in the hand, 0.5 is the next value to try (`king.json` `stride.shove_k`).
3. **He is again the boss a perfect parrier takes almost nothing from (perfect bot: 14 hp lost in 55 s; the
   base was 17).** The human bot is where the brief wanted it (wins every fight in about 64 s with one death).
   A parrier is only made to pay by a blow that can be neither parried nor walked out of for free, and the
   doctrine says every blow stays told and answerable. Recommendation: accept it for act 1's boss (he is the
   teaching duel), or allow one two-beat blow like Krump's backhand. Your call: it is a doctrine line.
4. **Bursts of three and a 1 s breath in which he backs off and flips a coin.** Recommendation: keep. If the
   breath reads as him giving up pressure, 0.7 s is the next value (`king.json` `rhythm.breath_s`).
5. **He sidesteps one swing in five seconds.** Recommendation: keep; if a whiff you did not cause feels unfair, make
   it once per 8 s (`steps.side.cd_s`) rather than remove it: it is his only dodge.
6. **Attack poses for his card (generated art).** Not done: the lane file said polish, not new sheets. It is the
   one thing that would lift the look most now. Recommendation: yes, as the next art job (3 cells x 5 facings).
