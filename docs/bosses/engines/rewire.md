# Rewire · a deck-building duel

The dealer declares its next move before the player spends a card. Highlight a
play to see both remaining hull totals if you end there. Timed bonuses are
optional, so the estimate assumes neither side gets a bonus. The player can
break the dealer or open the vault with a key and reflected attacks. The
dealer survives the vault route. Keep those consequences distinct when the
campaign eventually consumes the result.

## Build another table

Keep the rules in `project/dev/field/rewire/` independent from its illustrated
card faces and the articulated actors.

1. `shoe.gd` holds the hand, draw, discard and reward piles. Interleaving the
   discard makes the next pass depend on play order. Red-eye holds the first
   unspent card. Verify the total across all piles, the held card and trades.
2. `table.gd` owns the effect of a play and each hit of a reply.
   `forecast.gd` runs the same resolver on a public snapshot. The receipt
   never draws from the live shoe. If a new card depends on hidden information,
   label the unknown explicitly. Add its modifiers to the projection tests.
3. `match_clock.gd` owns the hand, play, reply, draft, take, draw and end phases.
   `counter.gd` caches a projection until the rule set, selection, turn or
   number of played cards changes. Add an invalidation point if another event
   can change combat state during selection.
4. `pledge.gd` quotes the oldest discard during a draft. Down or a click
   arms the trade. A second press cancels it. Only confirming the reward
   removes that exact card, pays three hull and grants one extra energy for
   this hand. A missing discard, stale offer or lethal price blocks the trade.
   `payout.gd` shows the severed mechanical finger on the bench. A broken
   dealer sheds cards, bearings and its head. Opening the safe keeps it intact.
5. The caller sees the new cards, removed cards, trade ticks, locks, both hull
   totals and the timing record from `game.gd`. These are observations.
   No side mission writes campaign inventory or decides what a quest is worth.

## Balance check

Run `node tools/dev/field.mjs study 09`. Inspect `build/field/09/study.json`.
Both rule sets cross three timing strategies (mixed, never, consistently
accurate), five draft strategies and five trade schedules. Offer indices 0,
1 and 2 always draft that slot, −1 uses the ordinary pilot, −2 pursues the
vault. Trade −1 declines. A request on turn 3, 5, 7 or 9 only counts as a
trade if the run reaches it and pays.

| Strategy | Runs | Wins | Vault opened | Paid | Changed loss to win | Changed win to loss |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Ordinary and fixed offers | 120 | 98 | 0 | 63 | 1 | 3 |
| Key and counters | 30 | 30 | 30 | 9 | 0 | 0 |

Compare a paid run with the same rule set, timing and draft strategy without
a sale. Some requested trades are too late to occur. Treat these numbers as
deterministic test coverage. They do not measure a human win rate. In the
ordinary group the no-timing policy won 18/40, compared with 40/40 for each
of the other policies. The vault is fast and reliable once understood. Test
whether a new player can discover it and whether its future quest consequence
justifies that advantage before increasing enemy health.

`node tools/dev/field_tape.mjs 09` reproduces the vault ending through the
viewport with 30 recorded button presses. The standard pilot wins in 3,993
ticks and the vault input finishes in 2,535. The latter is a shortcut.
`test_studio_rewire.gd` checks pricing, cancellation, key wins without timed
input and 416 projections across 16 turns, two rule sets and 13 choices.

## Design references

The [designers' interface retrospective](https://arstechnica.com/video/watch/war-stories-slay-the-spire-war-stories/)
motivated showing the consequence of a turn before asking for a commitment.
[Dominion Strategy's glossary](https://dominionstrategy.com/glossary/) separates
permanent removal from removal for a benefit. Here the named card and immediate
cost are visible together. The [GDC talk on metrics and balance](https://www.gdcvault.com/play/1025731)
informed the decision to keep draft policy, timing and paid trades separate
when reading the results.
