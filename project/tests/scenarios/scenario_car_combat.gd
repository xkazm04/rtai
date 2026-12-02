extends Scenario
## w07 VC-02..VC-04: cars in a fight on a bare CombatArena (scripted fire, no brains, so the
## numbers are the car rules' alone), each arm run twice and the traces compared (deterministic).
## Arm "cover": three pistol guards 12 m north fire every 24 ticks for 10 s at Rivet 1.5 m behind
## a broadside sedan: hits on Rivet with car combat off vs on (bar: on at most 1) and the share of
## rounds the car stopped (bar: at least 90 %). Arm "blast": one rocket into the middle of three
## sedans parked side by side among 5 patrol cops and 2 robot thugs: the middle car blows on the
## impact tick, both neighbours burn and blow fuse_s later (chain 2), every cop within 3 m dies
## by car_blast, knockdowns counted. Writes car-combat.json.

const COVER_TICKS: int = 10 * SimClock.TICK_RATE
const BLAST_TICKS: int = 8 * SimClock.TICK_RATE


func run(_tree: SceneTree) -> String:
	ArenaCarCombat.forced = false
	var off: Dictionary = CarCombatBench.cover(false, COVER_TICKS)
	ArenaCarCombat.forced = true
	var on: Dictionary = CarCombatBench.cover(true, COVER_TICKS)
	var on2: Dictionary = CarCombatBench.cover(true, COVER_TICKS)
	var blast: Dictionary = CarCombatBench.blast(BLAST_TICKS)
	var blast2: Dictionary = CarCombatBench.blast(BLAST_TICKS)
	ArenaCarCombat.forced = false
	var out: Dictionary = {"cover_off": off, "cover_on": on, "blast": blast}
	var err: String = write_evidence("car-combat.json", out)
	Log.info("scenario", "car combat: %s" % JSON.stringify(out))
	if on != on2 or blast != blast2:
		return "car combat is not deterministic"
	var on_hits: int = on["rivet_hits"]
	var stopped: int = on["car_stopped"]
	var fired: int = on["fired"]
	if on_hits > 1 or stopped < 0.9 * fired:
		return "cover bar missed: %s" % on
	var chain: int = blast["blasts"]
	var near_alive: int = blast["cops_within_3m_alive"]
	if chain != 3 or near_alive != 0 or blast["first_blast_tick"] != blast["impact_tick"]:
		return "blast bar missed: %s" % blast
	return err
