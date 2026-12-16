# Air Mail

Start `node tools/dev/field.mjs play 10` in the repository root. The host adds
`project/dev/field/mail/game.tscn`, owns pause and retry, and keeps the campaign independent
of the delivery. Rivet has 85 seconds to clear the final ring across three eight-gate districts.
Each missed ring or sustained contact with a lane edge costs hull. Three clean centers restore
one point. A gold ring repairs a point and grants a short burst of speed.

| Action | Mouse and keyboard | Default Xbox layout |
| --- | --- | --- |
| Climb, dive and bank | W A S D or arrows | Left stick or D-pad |
| Boost | Left click or E | RT or A |
| Brake and line up | Right click or Space | LT or B |
| Roll | F | X |

The hollow triangle forecasts where the craft will cross if you release the steering controls.
Its pointer shows which way to correct. Braking near a ring eases the craft toward the selected
opening. A roll costs one fifth of the boost bar and is available once per gate. In a manual
run the timing strip appears as the crossing approaches. Tap during the mint band and stay
on center for 250 bonus points and a refill.

## Try a fragile fare

At gates 8, 16 and 21, follow the violet ribbon under the road and aim between the three
horizontal lights on either side. Get below the road early. The route narrows 32 metres
before the bridge. The upper mint ring remains open. Either ring advances the course once.

A passenger rides on the right wing for one leg. Brake for the climb out of the bridge and
watch the fare slip. Hitting the next ring pays 500 points. A perfect roll pays 1,000 plus
the usual roll bonus. Starting a roll commits the fare. Roll too early, too late or off center
and the bot comes apart, even if you keep the stamp. Hitting a lane edge or missing the ring
also loses the fare. A delivered passenger unfolds a pair of glider wings and leaves intact.

## Reuse the course

- `MailChart` stores the route along negative Z. Set bridge gates in `BRIDGES`, gold
  alternatives in `FORKS` and optional hatches in `VIOLET`. Keep at least one regular leg
  between hatches, a free exit to the next ring, and room for the full aperture above the
  sea floor. Check the exit both at cruise and with a braked climb. `below`, `choice`,
  `offset` and `aperture` serve the brake assist, flight test and sight. The crossing test
  interpolates the craft center between consecutive ticks.
- `MailFlight.advance` consumes one `MailControls` at 60 Hz. The live reader and
  `MailPilot.steer` share that lane. `MailRoll` scores the crossing first. `MailParcel`
  then settles the outstanding fare and can issue one new ticket. Its lift limiter eases
  upward steering until the trailing edge clears the truss, only after a successful pickup.
  The event tick, outcome and total paid are sufficient to drive other fare presentations.
- `MailCourse.aperture` scales the visible ring and its rack together at the very end
  of an off-center pass and holds them clear of the chase camera. The scoring radius
  stays fixed. `MailChase` begins looking up just before a steep exit. The camera rolls
  less than the airframe. `MailGauges` leaves the lower portion of the pitch scale off the
  projected cockpit silhouette.
- `MailRide` separates body inertia, glances, shoulder response and hand positions from
  simulation. Advance once per tick with the current bank, hit and roll state. The sockets
  are in the airframe's local space. `MailGrip` solves each elbow toward an outer pole.
  The opening salute releases one hand while the bar stays under steering control.
  `MailScarf` propagates a bend from collar to tip. `MailSpoilers` moves the outer brakes,
  sheds a panel on impact and restores it when the corresponding damage is repaired.
- `MailHanger` and `MailRider` use the same aerials, lamp shapes and three-stripe wings.
  `MailPassenger` uses prebuilt separate parts for boarding, bracing, a safe departure
  and a broken fare. `MailDispatch` presents the fare in a perforated slip. Its four
  optional `@joke` rows use the same `Loc.t` base keys as the regular lines.
- Reduced motion keeps a steady horizon and field of view, suppresses the visible full
  roll and wingtip streaks, and softens secondary motion. Crossings still use the same
  inputs, timings and scoring. Hit reaction controls camera and body recoil separately.

## Art references

The shell profile, service block and diagonal collar follow the existing
`project/features/characters/art/view/p55/rivet_bust_card.png`. The two warm eyes and
carrying loop come from `project/features/characters/art/d5/portraits/rivet_neutral.png`.
The cockpit claws use `project/features/characters/art/d5/rivet/claw_grip.png` as a
silhouette reference. All new geometry is procedural.

[R8's racing design interview](https://www.unrealengine.com/developer-interviews/how-formula-fusion-nailed-the-feeling-of-fast)
informed the extra detail on the slow dive, pickup and climb.
[Microsoft's guidance on visual motion](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)
informed the stable field of view and restrained secondary movement in reduced motion.
[Riot's notes on clarity](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)
informed the winged silhouette and the separate on-screen fare receipt.

## Verify

```powershell
node tools/tests/run_unit.mjs --select=test_studio_mail,test_field_harbour
node tools/dev/field.mjs check 10
$env:RTAI_FIELD_TICKS='1,11,119,753,2604,2644,2730,2912,2924,2981,4054'
node tools/dev/field.mjs review 10
node tools/dev/field.mjs bench 10
node tools/dev/field.mjs film 10
```

Look in `build/field/10/` for the outcome, screenshots, pacing and film. Measure pacing in
the live window separately from movie encoding. The pilot takes the second violet gate and
rolls through the high gold exit. `project/tests/unit/test_studio_mail.gd` runs the alternate
`MailPadRoute` through the input map. It collects all three passengers, misses a roll,
doubles the second fare and plays the third safe. That test injects controller events and
restores the action map. Check actual controller comfort separately, including the first
steep climb and the optional roll with reduced motion enabled.
