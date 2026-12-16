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
  '03': { marks: [30, 360, 960, 1580, 2300, 3200, 3950], compare: [30, 30], start: 12 },
  '06': { marks: [26, 352, 720, 1380, 2190, 2620, 3350], compare: [26, 26], start: 3 },
  '07': { marks: [39, 320, 1000, 1820, 2550, 2850, 3700], compare: [39, 39], start: 21 },
  '09': { marks: [30, 234, 691, 1500, 2130, 3300, 4100], compare: [30, 30], start: 9 },
  '10': { marks: [119, 352, 1000, 1756, 2230, 3150, 3550], compare: [119, 119], start: 18 },
};
export const order = ['02', '04', 'servo', 'kiln', '01', '05', '03', '06', '07', '09', '10'];
export const firstPass = order.slice(0, 6);
