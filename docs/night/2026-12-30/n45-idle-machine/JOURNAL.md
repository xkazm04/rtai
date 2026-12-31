# n45 idle-machine: journal

- **Seen, without a picture:** the war machine of the war-stomp scene, put 2.3 m to Rivet's left at the street's start, stands at x = -2.78. The street begins
  at x = 0. It is behind the end wall and sees nobody in 900 of 900 ticks.
- **Worst thing about it:** none in the game. The scene calls `spawn_member` and stops there; a wave (`GauntletLiveWave._foe`) then puts its man on free ground
  (`BodySettle.entry`). Put there the same way, the same machine sees Rivet in 900 of 900 ticks and attacks.
- **What would tell a real fault:** a stand of more than 3 s near Rivet that no cooldown, wait for a turn or cover explains. Counted by `StandTally`.

## Steps
1. First try with a bot: the bot had already walked Rivet to x = 4.8, so the machine landed inside the street and fought. Repeated with Rivet standing still.
2. First form of the count had a reason "turns" that came before the others and hid what a turning machine waits for. Now the turn of the body is counted beside
   the reason.
3. The planted fault (the machine behind the wall) is found: one stand of 899 ticks, 868 of them blind. The body turns now and then, so the longest bare stretch
   is 326 ticks.
4. Eighteen fights: no stand without a reason. Stopped, as the brief says. No switch was made.

After the merge: the count's class was called `IdleTally`, the name n33's idle probe gives its own tally; that probe no longer parsed. It is `StandTally` now.
