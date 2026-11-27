class_name LastKillRec
extends RefCounted
## n33 fight 01a (dev only): one kill the probe saw.

var tick: int = 0
var victim: int = 0
var row: String = "generic"
var weapon: String = ""
var serial: int = -1
## Ticks the data tables say the death plays; settle = ticks until its gibs rest (-1 = unknown).
var table: int = LastKillNeed.GENERIC_TICKS
var settle: int = 0


func needed() -> int:
	return maxi(table, settle)


func to_dict(cards: int) -> Dictionary:
	return {
		"tick": tick,
		"row": row,
		"weapon": weapon,
		"needed": needed(),
		"table": table,
		"settle": settle,
		"visible": cards - tick,
		"full": cards - tick >= needed(),
	}
