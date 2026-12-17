# Shift Change · The Sump

Don Brine offers Rivet a place in his book if someone takes the blame for
selling Theo, his enslaved barman. Day shift took over at eight. Find two
traces, put up a friend as collateral, or get the other families on the line.

Run `node tools/dev/field.mjs play 01` for the development mission. On foot,
steer with the movement controls or click a name to route there. Steering
cancels the route. Select a leader with the party portraits, Tab or the
controller shoulder buttons. Walk up and interact, then select and confirm
a reply or click it. Back leaves a job. A commitment closes that branch.

## Choices the crew remembers

| Decision | Consequence |
| --- | --- |
| Give the clinic to Patch | She can sign in the smoke den and erase one slip per later attempt. |
| Put Tow on the scales | His signature widens every later target. Only one crew member can sign. |
| Run a rig solo | Narrower window and no new trust. An error-free result copies Brine’s master key. |
| Report two traces and name day shift | Brine hires Rivet, the crew keeps his case and the street lift opens. |
| Spend a signature | The signer stays at the throne, loses trust and cannot lead. Two leave through the slave tunnel. |
| Blame night shift twice | The second accusation costs the crew the job. |
| Bring all three traces and a willing witness | Play the tape, then broadcast, spare Brine or go back to testimony. |

After a broadcast, Ma Fuse wants a driver. Spend the advance with her and
four servers lose their collars and ankle irons. Jack Gilt offers the gold
for collecting his debts and keeps the staff in chains. Hear either offer
and return to the calls before committing. A stolen key gives the crew a
third option. They can free the servers, take the advance and work for
themselves. The pilot takes Ma’s deal.

## Implementation

- `case.gd` runs the mission at 60 ticks per second. `quay.gd` handles
  steering and arrival, while `deck.gd` maps both gates and obstacles.
  `controls.gd` and `pilot.gd` produce the same command type.
- `jobs.gd` requires the button to come up after choosing an operator.
  `trial.gd` resolves a timed pulse, hold and release, or steered and
  confirmed signal. The wire room also accepts direct pointer presses.
  Three slips offer a reset. `meter.gd` paints the instrument and contacts.
- `verdict.gd` routes testimony, collateral and recruitment. The shared
  evidence ledger keeps the established IDs `seal`, `weight`, `tram` and
  `broadcast`. `lines.gd` selects speakers and localized lines.
- `trip.gd` synchronizes collar detonation, loose wiring, oil and hardware
  with the camera and crew recoil. `salon.gd` handles the servers’ release.
  `crew.gd` leaves a bonded signer at the table or straps the case to Rivet.
- The mission report retains the employer, personnel count, rescue, advance,
  witness, debt, copied key location and evidence. These choices last through
  the exit and appear in the receipt. The development mission writes no save.

## Verification

Run `node tools/tests/run_unit.mjs --select=test_field_harbour,test_studio_evidence,test_field_routes,test_shift_sump`.
Exercise the live pilot separately with `node tools/dev/field.mjs review 01`.
For a manual check, collect both companions’ signatures in separate runs,
try selling each one, and compare the two remaining portraits and escort.
For the independent ending, take a specialist to earn a signature, make a
clean solo pass on a different rig and send the recording to the families.
