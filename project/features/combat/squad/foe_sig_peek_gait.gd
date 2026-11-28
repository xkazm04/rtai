class_name FoeSigPeekGait
extends FoeGait
## The step beside the box is a fighting walk even before Rivet comes into view.

var peek_tick: int = NEVER


func update(tick: int, want: Mode, now: bool, min_ticks: int, settle_ticks: int) -> void:
	super.update(
		tick, Mode.FIGHT if tick == peek_tick and not now else want, now, min_ticks, settle_ticks
	)
