## Design note

00:55 Prague, 12 Dec. Base 4b54d4c75, floor tells off. The hardest part to see is the invitation
to hit back. In the Torque seed 1 take, his jab hits the guard at tick 183. At 190 the cream star
hides both hands. The recovery is over by 198. By 230 I see the same overlapping bodies and
blade arc as before. The perfect reader wins three of three in 61.6 s with 15.3 parries and three
finishers on average. These are different events. A player can miss what one buys towards the other.

Options I considered

- Increase the punish multiplier. It would also reward a held attack and do nothing to buy time.
- Give every parry a free hit. This would erase the decision to turn and press again, and a
  roll through a live blow could still be hit on the way out.
- Let a precise defence put the boss on a knee. Use his own break drawing and the existing
  finisher, with a little room to step back in after rolling. A short flash at contact hands off to
  a sign above the boss that stays until the opportunity closes. Keep the attack input meaningful.

I chose the third. Couple it to a brace after repeated hits. He protects himself through a told
attack, which Rivet can turn against him. Ordinary pressure still wears stance slowly. Avoid
a second HP pool and avoid reading bot identity in the fight. Keep the existing ordinary parry
and block, and require an actual roll contact, excluding other sources of invulnerability.
Check both boss-down and player deaths because the arena respawns Rivet during a run.

## Cycle 1 — measure uninterrupted pressure

A fair comparison needs an attacker using the same blade cadence as the duellist, always moving
toward striking range, who never reacts to a tell. The current hugger shoots and dodges.

01:30. Added press and checked the same Torque jab, seed 1. At t183 the guard takes it on
duel, press loses 7 and keeps swinging. At 360 the bodies are almost touching while he winds
up. Pressure still wins 3/3 in 69.5 s, with 11 deaths. Human wins 3/3 in 81.1 s, five deaths.
Player deaths do not reset boss progress here. Score failure by boss still standing at cap.
180 changed tests and 37 changed scenarios passed. Fixed the blade's float boundary in the bot
and kept BossBot at 248 lines. Full lint then passed 22/22. Base film exits with the existing
resource warnings. Next, earn a knee and try the same press on the guard.
