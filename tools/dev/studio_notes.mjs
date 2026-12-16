// The first mark doubles as the poster. Remaining marks are editorial picks in
// simulation ticks. The reel uses continuous shots in seconds at real speed.
export const shots = {
  '02': {
    title: 'The courier still has a grip',
    body: 'Rivet’s articulated pincer opens to vent the spool. Watch the rig kick on contact, then follow a broken carrier as its panels bounce down the train.',
    engine: 'A power window, hit events and individual break points drive the hand, the target and the debris together.',
    marks: [31, 1, 120, 527, 1010, 2430, 3745, 4124], compare: [1, 1], start: 0,
  },
  '04': {
    title: 'The back end can let go',
    body: 'Tap the wheel, then release it. Compare that with a handbrake turn. Watch the suspension unload on the ramp and settle on landing.',
    engine: 'Steering and grip respond to speed and input. Cornering, slip and recovery feed the chase camera and the instruments.',
    marks: [405, 20, 249, 1470, 1800, 2603, 3240, 3820], compare: [20, 12], start: 4.75,
  },
  servo: {
    title: 'Read the courier',
    body: 'Watch the wrist, shoulder and parcel rack before the release. A guard or counter can interrupt the exchange. Ground markers start off.',
    engine: 'Committed attacks use separate tracking, release and recovery times. Brief inputs survive the gap between simulation ticks.',
    marks: ['tell', 'drop_tell', 'counter', 'sort_tell', 'sort', 'sweep_tell', 'sweep', 'finish'],
    start: 5.4,
  },
  kiln: {
    title: 'Watch the pressure build',
    body: 'The furnace plants its weight before it drives. Track the jaws, the pressure release and the exposed engine between attacks.',
    engine: 'The same combat clock supports a different body, spacing rules, vents and movement. Rehearse a move in the workshop.',
    marks: ['clamp_tell', 'clamp', 'rush_tell', 'rush', 'pulse_tell', 'pulse', 'vent_tell', 'vent'],
    start: 3.2,
  },
  '01': {
    title: 'A witness with a choice',
    body: 'Get all three logs and a willing witness. Play the foreman’s signature at the desk. The broadcast trips his collar. Taking the deal leaves him alive.',
    engine: 'An evidence register counts distinct sources. Trust, a signed debt and testimony produce different consequences at the same desk.',
    marks: [26, 1324, 2331, 3840, 4000, 4087, 4122, 4190], compare: [26, 26], start: 65.62,
  },
  '05': {
    title: 'Someone checked a body as luggage',
    body: 'Trace the wrist serial. Match the work order to the claim ticket. Correct the clock and decide whether to put the porter’s name on the record.',
    engine: 'The party RPG and this investigation share the same evidence register. Here it unlocks a verdict without consuming an inventory slot.',
    marks: [30, 220, 1112, 2285, 3109, 3695, 4312, 4533], compare: [30, 30], start: .1,
  },
  '03': {
    title: 'The cost of a quick win',
    body: 'Link all three party members to free Daystar. In the alternate run, stripping the first collector ends the rescue. Watch the crippled manta struggle to fly.',
    engine: 'A shared command clock and separate role effects let the same party rescue a creature or dismantle it. The choice changes the animation and the outcome.',
    marks: [3385, 30, 458, 766, 1665, 2887, 3541, 3635], compare: [30, 30], start: 56, alternateStart: 14.9,
  },
  '06': {
    title: 'The dock counts people as cargo',
    body: 'Use the relay for a long diversion, or hold Dash to send a porter to the press. Release before the transfer ends to spare him.',
    engine: 'An observer sends a last known position to a colleague. Repeat the same decoy and fewer porters follow it.',
    marks: [26, 353, 1157, 1925, 2791, 2854, 2887, 3715], compare: [26, 26], start: 44.65,
  },
  '07': {
    title: 'Five trains, one departure',
    body: 'Take the high line and release as the cable turns gold. Drop onto the freight cars for extra stamps. A wrong landing under a press costs a heart.',
    engine: 'Moving platforms carry momentum across jumps. A short grace period protects a late release. Springs reward a deliberate fast descent.',
    marks: [32, 494, 645, 773, 895, 1910, 3040, 3933], compare: [32, 30], start: 0,
  },
  '09': {
    title: 'The house takes a finger',
    body: 'Pawn a finger to remove a card and get one more energy this turn. Break the dealer or take the Vault Key. The second recording shows a heist with a living dealer.',
    engine: 'The forecast plays out the selected card and the reply without spending anything. A second set of inputs checks the exact vault and hull totals.',
    marks: [30, 205, 950, 1966, 2048, 3849, 3908, 3959], compare: [30, 30], start: 60.45, alternateStart: 35.8,
  },
  '10': {
    title: 'No seat belts in First Class',
    body: 'Dip into a violet underpass to pick up a fare. Carry the passenger to the ring for cash or risk a roll for double. Get the timing wrong and parts rain down over the harbour.',
    engine: 'A fare has its own lifecycle from pickup to payout. The gate can still count after a botched delivery.',
    marks: [2730, 119, 753, 1670, 2644, 2924, 2981, 3982], compare: [119, 119], start: 43.8,
  },
};
export const order = ['02', '04', 'servo', 'kiln', '01', '05', '03', '06', '07', '09', '10'];
export const firstPass = order.slice(0, 6);
