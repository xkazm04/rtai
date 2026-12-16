class_name MailParcel
extends RefCounted
## One fragile passenger. Collecting is optional and pays only after the next
## crossing. A late or early roll is a failed gamble even on a valid stamp.

const CASH := 500
const DOUBLE := CASH * 2

var aboard: bool
var picked: int
var dropped: int
var delivered: int
var bonus: int
var event: StringName
var stamp: int
var taken_at: int
var last_payment: int


func pick(tick: int) -> void:
	aboard = true
	picked += 1
	taken_at = tick
	stamp = tick
	event = &"pick"


func spill(tick: int) -> void:
	if not aboard:
		return
	aboard = false
	dropped += 1
	stamp = tick
	event = &"spill"


func arrive(tick: int, hazard: bool, won: bool) -> int:
	if not aboard:
		return 0
	if hazard and not won:
		spill(tick)
		return 0
	aboard = false
	delivered += 1
	last_payment = DOUBLE if hazard else CASH
	bonus += last_payment
	stamp = tick
	event = &"arrive"
	return last_payment


## After a clean pickup, vent lift against the roof until the trailing
## edge clears. Holding climb on the stamp must not eject the passenger.
func lift(index: int, pos: Vector3) -> float:
	var ahead := MailChart.target(index - 1).z - pos.z
	if ahead > 30.:
		return 1.
	var rise := pos.y - MailChart.deck(index - 1)
	var vent := smoothstep(-15., -10.14, rise) * (1. - smoothstep(12., 28., ahead))
	return 1. - vent


func report(summary: Dictionary) -> void:
	if picked:
		summary["passengers"] = picked
		summary["delivered"] = delivered
		summary["spilled"] = dropped
		summary["fare"] = bonus
