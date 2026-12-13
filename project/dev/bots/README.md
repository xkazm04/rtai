# dev/bots

Scripted play bots. dev/ is gated by `devtools` and excluded from release exports (EXP-07).

## A bot that plays like a person: `BotHand` (n39)

Every lane of n39 wrote "nobody played this by hand" and then built its own late-reading bot. The three
numbers they all need now live in one place: `features/test_player/bot_hand.gd` with the rows of
`data/tables/bot_hands.json`. A bot keeps its own brain (where to stand, what to press) and asks the hand
whether a person would have managed it.

| row | reacts after | reads a tell | fumbles a press | aim / stick off by | panics below | then |
|---|---|---|---|---|---|---|
| `novice` | 26 to 42 ticks (0.43 to 0.70 s) | 40 % | 20 % | 14 degrees | 50 % health | 1.7 x slower, +20 % fumbles |
| `average` | 16 to 26 ticks (0.27 to 0.43 s) | 70 % | 8 % | 7 degrees | 30 % health | 1.4 x slower, +12 % fumbles |
| `expert` | 10 to 15 ticks (0.17 to 0.25 s) | 90 % | 2 % | 3 degrees | 15 % health | 1.15 x slower, +4 % fumbles |
| `perfect` | the same tick | always | never | 0 | never | the machine: the ceiling, never "the player" |

The rows start from what the game already had: the gauntlet's `test_player.json` (reaction 30 / 16 / 8 ticks,
tells read 0.3 / 0.65 / 0.9, aim error 14 / 7 / 3 degrees) and the boss bot's `--bot-human` (`BossBotRead`:
reads 70 %, 18 to 32 ticks late). New in the set: the spread of the reaction, the fumbled press, and panic.
Nobody has measured a person on this game; they are numbers to judge against, and the table is the one
place to change them.

```gdscript
var hand: BotHand = BotHand.named(&"average", ctx.rng.stream(&"bot_hand"))

func tick(t: int) -> void:
	hand.feel(rivet.hp / rivet.hp_max)            # once a tick: low health is pressure
	if foe.winding_up():
		hand.sees(foe.id, t)                       # rolled once per tell: noticed? how late?
		if hand.reacts(foe.id, t) and hand.presses():
			parry()                                 # read in time AND the press came out
	else:
		hand.forget(foe.id)                        # the next wind-up is a new tell
	fire_at(hand.aim(to_target))                   # a street or duel bot's aim
	car.steer(hand.stick(wanted_steer))            # a driving bot's wheel: the same error on an axis
```

- **Street** (`features/gauntlet/bot`): `BotDefence` and `BotDuel` roll `tells_read` and add a fixed
  `reaction_ticks`; swapping those two lines for `sees` / `reacts` adds the spread and the panic, and
  `presses()` before the roll or the guard adds the fumble. The `--bot=novice|average|expert` ids are the
  same on purpose.
- **Duel** (`features/bosses/boss_bot_read.gd`): `BossBotRead.see` / `reacts` are the same two questions with
  constants; `average` is within a tick or two of them.
- **Driving** (`dev/n39_vehicles`): the scripted stick is `perfect`. `sees` a cruiser's brake lamps or a
  blocked lane, `reacts` before the stick moves, `stick()` on the wheel.
- The key of `sees` is anything that names one stimulus (an enemy id, `[boss, attack]`, a StringName). The
  hand never reads the game: the bot says what there was to see.
- Deterministic: every roll comes from the RNG the caller hands in, so a run replays; two bots must not share
  one stream if their order of asking can differ.

It is offered, not wired: no existing bot calls it yet (each belongs to a lane), so no digest moved.
Tests: `tests/unit/test_bot_hand.gd`.
