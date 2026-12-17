// Editorial notes for the December comparison. Footage, timing and controls
// come from the separate playtest receipts in roundup.mjs.
export const topics = {
  '01': {
    genre: 'Party cRPG', poster: 30,
    premise: 'Don Brine offers Rivet a place in his book if someone takes the blame for selling Theo. Search the club with two companions and decide whose name goes on the record.',
    question: 'When Brine asks for collateral, do you know which friend could end up in a collar?',
    reuse: 'Party leadership, corroborating evidence and jobs that change with the specialist at your side.',
  },
  '02': {
    genre: 'First-person shooter',
    premise: 'Ride a moving sorter train, break the carriers’ shields and hold a magnetic link on the stolen relay before the train reaches the terminus.',
    question: 'Can you feel the difference between a normal pulse, a clean rewind and a shield break without looking at the counter?',
    reuse: 'Rivet’s two-handed weapon rig, moving targets, timed reloads and detachable armour.',
  },
  '03': {
    genre: 'Command JRPG',
    premise: 'On the carrier wing, Torque strikes, Daystar dives at Rivet and Halo heals him. Rivet shoulders a heavy rifle. Link all three operators to free Daystar, or tear out its collectors for salvage.',
    question: 'When Daystar turns to attack, is it clear who needs protection and whose turn comes next?',
    reuse: 'A party turn queue with timed inputs, visible intentions, recovery after a knockout and branching victories.',
  },
  '04': {
    genre: 'Arcade racing', poster: 343,
    premise: 'Put a battered coupe through a midnight parade. Beat both rivals or buy the judges with 24 crowns. A horn clears a lane, but hitting a skater can throw the car sideways.',
    question: 'Can you judge the next corner and choose between a drift and a clean line while the crowd scatters?',
    reuse: 'Speed-sensitive steering, banked roads, vehicle suspension, traffic and a second win condition.',
  },
  '05': {
    genre: 'Point-and-click mystery', poster: 30,
    premise: 'A bag was stamped out before it arrived. Match the wrist serial, receipt and work order. Correcting the clock might also hide who died on shift.',
    question: 'Which clue makes you want to put the porter’s name on the record?',
    reuse: 'Inventory combinations, a separate evidence register and verdicts that depend on how much the player uncovers.',
    labels: ['The desk', 'Wrist serial', 'Claim ticket', 'Work order', 'Recorded call', 'Clock', 'The record', 'Verdict'],
  },
  '06': {
    genre: 'Tactical stealth', poster: 1157,
    premise: 'Steal two records on a three-level pier. Throw a chime to split the patrol. At the relay, decide whether to spare the porter at the compressor.',
    question: 'After a guard loses sight of Rivet, can you predict where the second guard will look?',
    reuse: 'Shared sightings, searches around a last known position, repeated decoys and a reversible alarm.',
    labels: ['Arrival', 'First patrol', 'Tally', 'Waybill', 'Pier relay', 'Press closes', 'Aftermath', 'Exit route'],
  },
  '07': {
    genre: 'Precision platformer', poster: 36,
    premise: 'Sabotage tears through Rivet’s factory. A detonator points to him. Swing across moving machinery and rescue the six coworkers who can clear his name.',
    question: 'Can you spot a stranded worker and still judge when to let go of a swinging crane?',
    reuse: 'Moving-platform momentum, grapple timing and rescues that disable hazards later on the route.',
  },
  '08': {
    genre: 'Real-time strategy',
    premise: 'Direct a repair crew across a blocked bridge as freight barges arrive. A reopened port or a temporary crossing could change the next job in the city.',
    question: 'Would directing several repair crews add a decision that Rivet could not make on foot?',
    reuse: 'Proposed first test with unit selection, formation movement, one choke point and a repair queue.',
  },
  '09': {
    genre: 'Deck-building duel', poster: 30,
    premise: 'The dealer declares its next move. Pawn a finger for energy, break the dealer or open the vault with a key and reflected attacks.',
    question: 'Does the forecast make the finger trade and the cost of sparing the dealer easy to weigh?',
    reuse: 'Card previews resolve both sides of a turn before the player commits. The vault and the dealer have separate outcomes.',
    labels: ['Opening hand', 'Next draw', 'First draft', 'Finger offer', 'Trade', 'Last strike', 'Dealer down', 'Result'],
  },
  '10': {
    genre: 'Arcade air combat', poster: 188,
    premise: 'Fly a twin jet through the storm above the expressway. Down 16 interceptors and survive the first minute to draw out the squadron leader. Finish the ace before the clock runs out.',
    question: 'Can you keep a missile lock while reading the next attack through the rain and the lights of the city?',
    reuse: 'Independent aim and steering, lock-on missiles, evasive rolls and timed waves that lead to an ace duel.',
  },
  servo: {
    genre: 'Action RPG · Adaptive duel',
    premise: 'A parcel delivery turns into a 3D duel. Fight Servo at sword range, space out pistol shots or sustain a burst. Its rotors change guard and counterattack with your distance and cadence.',
    question: 'With impact guides off, which movement tells you to jump, counter or step sideways?',
    reuse: 'The 2D entrance, weapon-specific player actions and boss responses based on recent hits and distance.',
  },
  kiln: {
    genre: 'Action RPG · Heavy boss', poster: 535,
    premise: 'Kiln plants its weight before a rush, snaps its jaws and vents pressure. Stay close enough to punish the exposed engine without getting caught in the next clamp.',
    question: 'Can you tell a rush from a clamp before the furnace starts moving?',
    reuse: 'The same combat clock as Servo with different reach, recovery windows and a heat cycle. Kiln is an unarmed fight.',
  },
};

// One minute at 60 Hz. Each mission gets six seconds. The bosses share six.
export const edit = [
  ['01', 5.5, [0, 3], [70.5, 3]],
  ['02', 0, [0, 3.3], [7.95, 2.7]],
  ['03', 0, [4.6, 6]],
  ['04', -3.1, [0, 3], [6.4, 3]],
  ['05', 12, [.1, 3], [50, 3]],
  ['06', 4, [17.2, 3], [45.45, 3]],
  ['07', 1.2, [0, 3], [8.35, 3]],
  ['09', 0, [31.9, 3], [62.5, 3]],
  ['10', -4.9, [0, 3], [37.8, 3]],
  ['servo', -2, [4.85, 3]],
  ['kiln', -2, [5.15, 3]],
];
