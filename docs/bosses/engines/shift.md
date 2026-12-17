# Shift Change · The Sump

Don Brine offers Rivet a place in his book if someone takes the blame for
selling Theo, his enslaved barman. Day shift took over at eight. Find two
traces, put up a friend as collateral, or get the other families on the line.

Run `node tools/dev/field.mjs play 01` for the development mission. On foot,
steer with the movement controls or click a name or a clear patch of deck.
Steering cancels the route. Select a leader with the party portraits, Tab or the
controller shoulder buttons. Walk up and interact, then select and confirm
a reply or click it. Back leaves a job. A commitment closes that branch.

While walking, click **Casebook** or press R (Y on a controller). The party
stops while you read. Select a row to go there, or close the book to resume
your route. The three diamonds correspond to the clinic, scales and wire
room. A saved statement replaces its lead. The smoke den updates as people
gain trust or sign. When the contract closes, the exit replaces the book.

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

After a broadcast, two offers come in over the radio. A lightning bolt
marks Ma Fuse’s call. She wants a driver. Spend the advance with her and
four servers lose their collars and ankle irons. Three ingots mark Jack
Gilt’s offer. Collect his debts to keep the gold and leave the staff in
chains. Hear either offer and return to the calls before committing.
A stolen key gives the crew a third option. They can free the servers,
take the advance and work for themselves. The pilot takes Ma’s deal.

## Implementation

- `case.gd` runs the mission at 60 ticks per second. `quay.gd` handles
  steering and arrival, while `deck.gd` maps both gates and obstacles.
  `controls.gd` and `pilot.gd` produce the same command type.
- `casebook.gd` and `folio.gd` read the existing case state. The study
  command pauses foot travel while leaving the room animated. Selecting an
  entry sends a normal destination order. The automated route never opens
  the notebook. Run `test_shift_casebook` to check navigation and reveals.
- `jobs.gd` requires the button to come up after choosing an operator.
  `trial.gd` resolves a timed pulse, hold and release, or steered and
  confirmed signal. The wire room also accepts direct pointer presses.
  Three slips offer a reset. `meter.gd` paints the instrument and contacts.
- `verdict.gd` routes testimony, collateral and recruitment. The shared
  evidence ledger keeps the established IDs `seal`, `weight`, `tram` and
  `broadcast`. `lines.gd` selects speakers and localized lines.
- `trip.gd` synchronizes collar detonation, loose wiring, oil and hardware
  with the camera and crew recoil. `crew.gd` leaves a bonded signer at the
  table. `bond.gd` moves the same hinged case from Brine’s hand to Rivet,
  then onto his back or open on the deck if he spends the advance.
- The mission report retains the employer, personnel count, rescue, advance,
  witness, debt, copied key location and evidence. These choices last through
  the exit and appear in the receipt. The development mission writes no save.

## Reading the room

The clinic monitor sweeps across a pulse. Press when the line enters the
green window. At the scales, hold to raise the tray and release when the
brass needle lies between the two turquoise pointers. In the wire room,
steer and confirm each contact, or click the target in the signal display.
The three meters respond in turn. `market.gd` reads the operator’s cursor
and window directly from `trial.gd`.

The walk camera keeps more of the far bank in focus than the camera at
Brine’s table. `blocking.gd` offsets the followers on the narrow bridge
without moving the player’s waypoint. `treads.gd` turns Tow’s links and
rollers from the distance and yaw of the tug. Patch’s visor draws a pulse.
Rivet’s harness, pressure seams and ear grilles sit on the shared helmet.

Eight guests lounge in four different poses in `salon.gd`.
Each server keeps the tray balanced with two jointed arms. `reach.gd`
solves the elbows and palms against the tray, then brings one hand to
the throat after release. `service.gd` staggers the collars, chains,
flinches and expressions across all four staff.

The far reservoir painting sits behind two tiers of modeled lock galleries.
The skiff, sluice spray, water, hookah smoke and musicians move on mission
time. `footlights.gd` sets up the light pools, shadows, fog and reflections.
`casino.gdshader` projects enamel, patina, silk and leather in local space.
`paving.gdshader` places the carpets, timber, stone and drains on the deck.
Both material sheets have provenance records in
[`art_src/shift_light.manifest.json`](../../../art_src/shift_light.manifest.json).

## Conversation and departure

The [portraits and trim](../../../art_src/shift_regalia.manifest.json)
share a warm lamp color with the stage. `regalia.gd` tiles the frame edges
without stretching the corners. `expressions.gd` poses Rivet’s visor and the
others’ eye lights, with scratches sampled in local space from
[painted enamel](../../../art_src/shift_enamel.manifest.json).

`coverage.gd` cuts in for testimony and for a specialist’s report. The
bandstand in `trio.gd` clears the sightline between the lens and the
leader. The lift opens as the crew approaches. `ride.gd` brings each robot
to a berth before the grille closes and the cage rises. Interact skips the
departure after the first 16 ticks. The collateral route still uses the
separate service exit. Reduced motion keeps the walking camera throughout.

## Verification

Run `node tools/tests/run_unit.mjs --import --select=test_field_harbour,test_studio_evidence,test_field_routes,test_shift_sump,test_shift_troupe,test_shift_fittings`.
Exercise the live pilot with `node tools/dev/field.mjs review 01` and
record its full route with `node tools/dev/field.mjs film 01`. Set
`RTAI_FIELD_TICKS` to `30,540,1050,1800,2479,2940,3125,4150,4353,4388,4620,4777,4820,4900,5200,5290,5432,5490`
before a review to include the three stations, testimony, detonation, radio
offer, release and lift in the stills. The recorded Fuse route takes 5,518 ticks,
or 91.97 seconds at 60 ticks per second including the ride.

For a manual check, collect both companions’ signatures in separate runs,
try selling each one, and compare the two remaining portraits and escort.
For the independent ending, take a specialist to earn a signature, make a
clean solo pass on a different rig and send the recording to the families.

## Live and offline lighting

At the 1280 × 800 reference size the game uses the native 3D buffer, 2× MSAA,
the painted reservoir on the metal and one 25 m directional shadow map.
Keeping the same fog, contact ink and local stage lights preserves the edges
of the cast. Use `node tools/dev/field.mjs play-stills 01` for screenshots
of these settings. The files are in `build/field/live/01/`.

The offline `review` and `film` paths spend the larger 2560 × 1600 sample
budget on fine edges. They also allow extra screen-space reflections and
the longer 36 m split shadows. Use `bench 01` for actual play timings.
