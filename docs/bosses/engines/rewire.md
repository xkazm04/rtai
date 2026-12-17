# Rewire · a deck-building duel on 29 hexes

The dealer declares its next attack before the player spends a card. Highlight
a card, then choose a destination. The board and the hand show what changes
there. The top strip projects both hull totals if Rivet moves, plays that
card and ends the turn without timing bonuses. An unplayable selection falls
back to the cost of ending there. A win can mean breaking the dealer or
opening its vault while it lives. Keep those consequences distinct when the
campaign consumes the result.

## Play a hand

Run `node tools/dev/field.mjs play 09`. Click a mint hex or press F on the
keyboard or X on a pad to enter movement mode. Use the arrows, D-pad or left
stick to cross a row or change rows. Confirm with Enter or A, or use F or X
again to cancel. Choose cards with left and right. Down selects End Turn. Up
opens the deck and toggles back. On the first hand, change to Red-eye from
the deck before moving or playing. A click on a card plays it immediately.
Tap again as the timing rings meet for a bonus. During an ordinary reply,
the same gesture can take two damage off the first hit.

- Spend two steps per hand independently of energy. Dash adds two steps and
  three to the next attack. Split the route around card plays as needed.
- The red stripes show the dealer's fixed firing pattern. Step off them to
  reduce the first hit by three. Avoided damage cannot turn a vault lock.
- Gold conducts two extra damage per attack, including **each** dealer hit.
  A shove or pull can change that price before the dealer fires.
- Punch or Breaker reaches one or two hexes. Adjacent blows add three.
  Breaker pierces armor and knocks the dealer one hex away. Pinning the
  dealer against the rim adds four damage. Magnet steals armor and pulls
  the dealer one hex closer, stopping before Rivet's space.
- Rail Dice fires from two to five hexes. Timing doubles the base five to ten.
  The dealer tries to close after a shot and make room after a melee attack.
  From hand seven, stakes rise by one per hit every three hands.
- Draft after hands two, four, six and eight. The first offer includes the
  Vault Key. Use it to start unlocking the safe. Another Key or a returned
  hit advances a lock. A volley can turn at most one lock. Three open it.

## Build another table

Keep the rules in `project/dev/field/rewire/` independent from its illustrated
card faces and the articulated actors.

1. `lattice.gd` holds axial distance and breadth-first routes. `grid.gd`
   combines the reachable set, an occupied hex, the dealer's aim, weapon
   bands, conductive tiles and knockback. Rebuild routes after changing an
   actor or its movement allowance. Crossings never pass through an actor.
2. `shoe.gd` holds the hand, draw, discard and reward piles. Interleaving the
   discard makes the next pass depend on play order. Red-eye holds the first
   unspent card. Verify the total across all piles, the held card and trades.
3. `table.gd` owns the effect of a play and each hit of a reply.
   `forecast.gd` runs the same resolver on a public snapshot. The receipt
   never draws from the live shoe. If a new card depends on hidden information,
   label the unknown explicitly. Add its modifiers to the projection tests.
4. `match_clock.gd` owns hand, movement, play, reply, draft, take, draw and
   end phases. `counter.gd` invalidates the projection after a move, hover,
   new play, new hand, card selection or rule change. Keep attack contacts
   in fixed ticks. `circuit.gd` projects the 2D board. `staging.gd` maps its
   hex centers to 3D metres. `theatre.gd` moves camera and table in tandem
   and restores scale before the next decision. The models use the shared
   Express kit. Gun, dealer, safe, sparks, sightlines and hexes use local code.
5. `pledge.gd` quotes the oldest discard during a draft. Down or a click
   arms the trade. A second press cancels it. Only confirming the reward
   removes that exact card, pays three hull and grants one extra energy for
   this hand. A missing discard, stale offer or lethal price blocks the trade.
   `payout.gd` shows the severed mechanical finger on the bench. A broken
   dealer sheds cards, bearings and its head. Opening the safe keeps it intact.
6. `game.gd` reports steps, shots, melee hits, displacements, evasion,
   charged attacks, drafted and removed cards, trade ticks, locks, both hull
   totals and timing. No side mission writes campaign inventory or decides
   what a quest is worth.

## Balance check

Run `node tools/dev/field.mjs study 09`. Inspect `build/field/09/study.json`.
Both rule sets cross three timing strategies (mixed, never, consistently
accurate), five draft strategies and five trade schedules. Offer indices 0,
1 and 2 always draft that slot, −1 uses the ordinary pilot, −2 pursues the
vault. Trade −1 declines. A request on turn 3, 5, 7 or 9 only counts as a
trade if the run reaches it and pays. Switching to Red-eye starts a fresh
planning tick, so both opening hands get a chance to move.

| Strategy | Runs | Wins | Vault opened | Paid | Changed loss to win | Changed win to loss |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Ordinary and fixed offers | 120 | 108 | 1 | 75 | 3 | 5 |
| Key and counters | 30 | 30 | 30 | 9 | 0 | 0 |

Compare a paid run with the same rule set, timing and draft strategy without
a sale. Some requested trades are too late to occur. Treat these numbers as
deterministic test coverage. They do not measure a human win rate. In the
ordinary group the no-timing policy won 28/40, compared with 40/40 for each
of the other policies. The vault is fast and reliable once understood. Test
whether a new player can discover it and whether its future quest consequence
justifies that advantage before increasing enemy health.

`node tools/dev/field_tape.mjs 09` reproduces the vault ending through the
viewport with 32 recorded button presses. This route holds position while
the dealer moves. It opens the vault in 2,227 ticks. The standard pilot
wins in 4,796 ticks with twelve steps, two shots and five melee attacks.
`test_studio_rewire.gd` checks pricing, cancellation, key wins without timed
input and 416 projections across 16 turns, two rule sets and 13 choices.
`test_rewire_hex.gd` and `test_rewire_forces.gd` cover cursor reachability,
hit bands, route costs, knockback and pull directions, and forecast parity.

## Drawing the board

Each hex keeps its own face, engraving and symbol draw lists. Selecting an
attack can change reach symbols on several cells at once. The enamel and
scratches only need new commands when their colours or threat marks
change. Shadows sit below the cells and the route still crosses the top.
The grid and input projection stay in logical board coordinates.

Across the same 4,796 ticks at 1280 × 800, the original combined build had
121 intervals at least 25 ms long. With the retained cells that fell to 26.
P99 fell from 30.80 to 22.63 ms. The two runs averaged 59.89 and 60.01 fps.
The peak in the second pass was still 40.2 ms. A separate rendering check
compared 196 captured frames byte for byte, including the nine review marks.
When changing the painter, repeat the comparison at hand changes, on the
rim, after moving and while previewing dealer fire.

## Design references

The [designers' interface retrospective](https://arstechnica.com/video/watch/war-stories-slay-the-spire-war-stories/)
motivated showing the consequence of a turn before asking for a commitment.
[Dominion Strategy's glossary](https://dominionstrategy.com/glossary/) separates
permanent removal from removal for a benefit. Here the named card and immediate
cost are visible together. The [GDC talk on metrics and balance](https://www.gdcvault.com/play/1025731)
informed the decision to keep draft policy, timing and paid trades separate
when reading the results.
