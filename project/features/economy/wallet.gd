class_name Wallet
extends RefCounted
## Rivet's cash. The one setter is add(), and it emits Events.cash_changed (ARC-08); a run's
## starting cash is set once with start_with() before its first tick.

var cash: int = 0
var _events: EventBus


func _init(events: EventBus, starting: int = 0) -> void:
	_events = events
	cash = starting


## The run's starting cash (the campaign bank's, or a tape's or checkpoint's record of it), set
## between ticks before the first. No event: nothing was earned or spent.
func start_with(amount: int) -> void:
	cash = amount


func add(delta: int) -> void:
	if delta == 0:
		return
	cash += delta
	_events.cash_changed.emit(cash, delta)
