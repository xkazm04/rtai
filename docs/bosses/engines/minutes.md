# Point and click · Missing Minutes

## A puzzle should change what the player believes

[Ron Gilbert on adventure puzzle design](https://grumpygamer.com/why_adventure_games_suck/)
argues for puzzles that advance the story. Here the mechanical route explains
how a bag was stamped out before it arrived. A separate investigation asks
who was inside. A single time correction can cover up a death. A player who
understands both can identify the porter on the permanent record.

## Author another room

1. Paint the room in a fixed reference frame. Declare the bounds of each
   interactive prop once in `project/dev/field/minutes/case.gd`. Validate
   them against the final art. The hand sits just below the suitcase.
   A collectable leaves the room's hit map as soon as its inventory slot takes over.
2. Keep geometry in `clues.gd` and the case. `focus.gd` cycles the same
   clickable controls using the pad. `pilot.gd` navigates with a cursor and
   must pass hit testing. It cannot grant items or edit the answer.
3. Give each physical puzzle a reason, a reversible mistake and an in-world
   hint. The receipt supplies both the lock number and the gate on the tape.
   Listening to the wrong gate never consumes the recording. Keep the escape
   button live until the player files a correct verdict.
4. The room has six physical inventory slots. Story observations belong in
   `project/dev/field/evidence.gd`. Wrist, order and receipt work in any
   order. Inspecting one twice cannot replace another. Reopening the wrist
   shows which sources remain. The third verdict becomes available on the
   audit page only after corroboration. Quiet filing remains possible.
5. The inspector uses a cropped region of the painted office for the scanner.
   Reframe both together when moving a prop. The desk clock, eyes, oil drops,
   tape reels and scanner move independently. Keep the ticket, magnifier and
   stamp legible at gameplay size.

Test `test_field_minutes.gd` and `test_studio_evidence.gd`. Also try ignoring
the hand altogether. The original silent route has to remain solvable. The
review pilot deliberately finds the hand first. This cannot tell us whether
a new player notices it unaided.
