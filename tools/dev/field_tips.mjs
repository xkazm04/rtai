// Each still comes from a second run with player controls. Keep the sequence
// separate from the timed pilot so seeking the movie always follows its clock.
import { existsSync } from 'node:fs';
import { join } from 'node:path';

const tips = {
  '01': [
    ["Crew", "Ask a crew member to sign",
      "Find Tow by the umbrellas. Talk to him before returning to the desk. A signed favour can buy access even if you leave a job unfinished."],
    ["Warning", "Back out of a bad story",
      "The foreman has already caught one lie. Watch the red reply. Back out or show your evidence if you want to keep the pass."],
    ["Favour", "Take the staff gate",
      "Trading a favour puts you in debt. Take the west staff gate. For a debt-free crossing, bring the foreman enough records to expose the forgery."],
  ],
  '02': [
    ["Empty", "Leave the spool empty",
      "Hold the pulse until the tenth cell runs out. Wait for the dial to reach the mint band. An early tap spends the attempt."],
    ["Rewind", "Catch the mint band",
      "Tap E or A once while the rewind cue is mint. You have 21 ticks. If you miss, wait for the spool to refill."],
    ["Double", "Spend the double pulse",
      "A successful rewind refills ten cells immediately. Aim the next pulse at a red carrier to clear both layers at once."],
  ],
  '03': [
    ["Flare", "Start a Flare run",
      "Wait a moment at the first command. Click the switch or press left or right to try a tougher Daystar. The setting locks when you choose a move."],
    ["Siphon", "Watch the charge meters",
      "Siphon goes after the character with the most charge. Check the target after changing your command. Cover can stop the drain."],
    ["Miss", "Miss the timing",
      "A late, unprotected response lets Daystar steal up to 24 charge. You may need to change your next Link."],
    ["Parry", "Turn the drain around",
      "Confirm as the rings meet. The Flare window lasts 11 ticks. A perfect parry returns up to 18 charge."],
    ["Rescue", "Keep Daystar alive",
      "Give all three allies three Links apiece. This crew restored the signal with health left on the manta."],
  ],
  '04': [
    ["Ramp", "Launch from the ramp",
      "Take the left fork and release a drift on the straight. The ramp can carry you past traffic if the landing is clear."],
    ["Chase", "Stay on the truck",
      "Check the distance in the top right. Crossing within 25 metres can win the pursuit even if you leave some parcels behind."],
    ["Cargo", "Secure the manifest instead",
      "Take the sidings to collect more parcels. Once you have 24, protect the car and finish before time runs out."],
    ["Finish", "Let the truck go",
      "This driver crossed outside the pursuit distance with the manifest complete. Either objective counts once you cross the line."],
  ],
  '05': [
    ["Cog", "Start with the clockwork",
      "Take the loose cog before talking to the clerk. You can collect the evidence in several orders. Inspect an item again to read your notes."],
    ["Lock", "Recover from a wrong code",
      "A bad guess leaves the case locked. Close it and look for the matching ticket. No reset needed."],
    ["Hint", "Ask for a nudge",
      "Use Hint if you lose the thread. It points you towards the next lead. Page Up and Page Down or the bumpers cycle between targets."],
    ["Wire", "Follow the wiring plan",
      "Compare each arrow to the marks under the contacts. Turn one contact at a time. You can test the circuit without losing any parts."],
  ],
  '06': [
    ["Duct", "Take the quiet entrance",
      "Slip behind the first patrol and use the blue duct to the left of the orange lift. The lift would bring a guard over to investigate."],
    ["Survey", "Scout the records deck",
      "Hold Tab or RB to look down on both records from the west entrance. The two desks can be visited in either order."],
    ["Chime", "Send two porters the other way",
      "Right click by the conveyor to aim a chime. Cross behind the porters and copy the waybill first."],
    ["Alarm", "Recover from a report",
      "This second run starts with an alarm. Dash around the starting stack to put a wall between Rivet and the patrol."],
    ["Cover", "Break sight before moving on",
      "Stay behind cargo until the bar fills. The porter will check the last corner while you take another path."],
  ],
  '07': [
    ["Fork", "Take the freight train",
      "At a wide crossing with a train below, release the crane button. Hold jump near the edge and keep moving right."],
    ["Dive", "Aim for the red spring",
      "Steer over the train. Save your air jump for a miss. You need three cells to use one."],
    ["Seal", "Let the train throw you",
      "The spring propels Rivet to the next pier and sends a freight seal to the counter at the top left."],
    ["Reward", "Find the other four trains",
      "Each new seal restores a missing heart. At full health you get up to three cells instead."],
  ],
  '09': [
    ["Red-eye", "Set up a night match",
      "Before playing a card, press Up to inspect the deck. Use Left or Right to switch to Red-eye. Your first unused card carries over, but each hit from the dealer costs one more health."],
    ["Draft", "Pick the Vault Key",
      "After two turns, pick the rightmost card. The vault also exists in the daylight match. A Key or a returned hit can light a lock."],
    ["Key", "Time the Key for extra block",
      "Play the Key and tap again as the ring closes. Red-eye has a tighter timing window. The Key advances the vault even on a missed tap."],
    ["Reflect", "Save four energy for turn five",
      "Play the Key and then Prism. In this run the dealer’s reflected reply lit the last lock."],
    ["Vault", "Win with the dealer still standing",
      "All three locks are lit. Rivet wins the prize with 18 health and the dealer still on 56. This route used ten cards in five turns."],
  ],
  '10': [
    ["Line up", "Spend charge on a roll",
      "Line up the centre and wait for the mint strip. Tap F or X once. A roll costs charge and you only get one attempt at each ring."],
    ["Roll", "Cross while inverted",
      "Hold your line through the ring. A clean crossing during the middle of the roll earns 250 extra points and restores boost."],
    ["Fork", "Pick the last gold route",
      "Gold gives a faster exit. If you are late moving across, the mint ring on the right is a safer line to the finish."],
    ["Exit", "Bank right as you exit",
      "Turn right as soon as you clear the last gold ring. Briefly brake to line up the final gate if you drift too far left."],
  ],
  'B': [
    ["Pause", "Practise with the guides off",
      "Pause a fight and choose Practice an attack. Leave both training switches off to read the boss. You can also switch them on independently."],
    ["Moves", "Choose a move or a rotation",
      "Each attempt gives Rivet fresh health at the selected attack’s range. The boss keeps its current phase speed. Your original fight waits."],
    ["Read", "Follow the body",
      "Watch Servo lift the parcel and commit to the drop. The practice strip waits until the danger has passed to tell you what happened."],
    ["Counter", "Build a clean streak",
      "This return came from a timed guard. Moving out of reach can also keep the streak alive. Try following the counter with a strike."],
    ["Return", "Pick up where you left off",
      "Pause and choose Return to your fight. Your position and health are still there. A streak stays in practice."],
  ],
};

export function examples(dir, id) {
  const rows = tips[id] || [];
  const slides = rows.map(([label, text, note], i) => ({
    url: 'tips/' + id + '/' + (i + 1) + '.png', label, text, note,
  }));
  return slides.every(f => existsSync(join(dir, f.url))) ? slides : [];
}
