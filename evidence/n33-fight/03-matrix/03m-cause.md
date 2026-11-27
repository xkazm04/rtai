# Riot shield contacts outside the rig pool

Starting revision `ad700761`, branch `n33-fight`.

In tilt70, a living pit riot cop outside the 16 full rigs uses `ArenaWaveCards.Card`. Its helmet look selects `cop_riot_armed_walk.png`. In the flat view the same card uses the baked cop sprite. The card has stride and facing but no wound pose or hit-flash hook. The 03i cream flash reaches a full rig's head card and several machine cards. An ordinary gun hit on the far riot card can still show a body flick and simulation displacement.

`ArenaRigs.attach` gives the fallback layer the pit's `standing` array. `GauntletLiveWave.spawn` instead adds street fighters to its own `members`. The riot cop has no entry in `cast_cards.json`, so `FoeCastView` does not supply it with a second far-card path. A street riot cop absent from the rig pool can therefore lack a drawing entirely. An active feed row alone cannot establish that the player saw a card.

`ReactLink.apply` skips a missing rig before `InkHit.hit` and `_wound`. The latter asks `ReactTable.reaction_for` for the shield family and emits `blocked(victim, dir)`. The equivalent front-half test in world space is a negative dot product of the fighter's facing and the round's travel. A perpendicular or rear hit is outside that half. This is a presentation decision and leaves the arena's damage calculation intact.

There is a second gate. On `wounded`, `ShieldSparks._round` records the victim as a body contact and sprays blood. Its subsequent `blocked` listener suppresses the shield spray for that victim on the same tick. Both paths must agree about a visible card block for the existing white spray to originate at `ShieldSparks.FACE_M` on the incoming side.
