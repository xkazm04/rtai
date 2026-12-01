class_name BotTypePick
extends RefCounted
## n35 types T5: the gauntlet bot switches to the carried weapon whose damage type its target is
## weakest to (DamageResist.k). Among the slots that could strike now (the carried blades at claw
## range, else the guns that reach) it keeps BotView.weapon_for's choice unless another one scores
## at least MARGIN higher: its k, doubled when the type skips the target's plate (plate_ignore).
## A carried blade scoring CHARGE_K times the best reaching gun wins at range (the bot closes in).
## `--bot-switch=on` (default off: the bot keeps its reach rule).

const FLAG: String = "--bot-switch"
const MARGIN: float = 0.25
const PLATE_BONUS: float = 2.0
## A carried blade scoring this many times the chosen weapon is worth closing the distance for.
const CHARGE_K: float = 2.0

## Tests: &"on" / &"off" overrides the launch flag; &"" reads it.
static var mode: StringName = &""


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on" and DamageResist.on()


## The slot to hold for `kind` at `distance`, given weapon_for's `chosen` (may be null).
static func pick(
	slots: Array[BotView.Slot],
	chosen: BotView.Slot,
	distance: float,
	melee_m: float,
	kind: StringName
) -> BotView.Slot:
	if not on() or kind == &"":
		return chosen
	var blade: BotView.Slot = _best_blade(slots, kind)
	var close: bool = distance <= melee_m and blade != null
	var best: BotView.Slot = chosen
	var best_k: float = k_of(chosen, kind)
	for slot: BotView.Slot in slots:
		var fits: bool = slot.melee if close else (not slot.melee and slot.reach >= distance)
		var k: float = k_of(slot, kind)
		if fits and k >= best_k + MARGIN:
			best = slot
			best_k = k
	if not close and blade != null and k_of(blade, kind) >= CHARGE_K * best_k:
		return blade  # a counter blade worth closing in for: the bot chases to claw range
	return best


static func k_of(slot: BotView.Slot, kind: StringName) -> float:
	var type: StringName = DamageTypes.of_weapon(MeleeTable.CLAW if slot == null else slot.id)
	var k: float = DamageResist.k(kind, type)
	return k * PLATE_BONUS if DamageResist.ignores_plate(kind, type) else k


static func _best_blade(slots: Array[BotView.Slot], kind: StringName) -> BotView.Slot:
	var best: BotView.Slot = null
	for slot: BotView.Slot in slots:
		if slot.melee and (best == null or k_of(slot, kind) > k_of(best, kind)):
			best = slot
	return best
