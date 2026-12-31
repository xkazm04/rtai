class_name StageHooks
extends AudioHooks
## The fight's hooks (StageAudio): AudioHooks with the foes' own placed wind-ups in place of the
## generic one, and, in the free roam, silent on what the city's audio already says.

## n45 (--sound-gaps-n45): the city's own audio voices the bus and his steps; this one the kills.
var city_speaks: bool = false


## n45: the free roam mounts the fight's audio and the city's on one bus, and both answered every
## event: two steps a step, two engines, two sirens, two radios. The fight's keeps the kill alone.
func leave_to_city(bus: EventBus) -> void:
	city_speaks = true
	set_process(false)  # his steps; StageAudio clears kill_pending
	for id: StringName in bus.signal_names():
		for link: Dictionary in bus.get_signal_connection_list(id):
			var to: Callable = link["callable"]
			if to.get_object() == self and to.get_method() != &"_on_killed":
				bus.disconnect(id, to)


func _on_telegraph(weapon: StringName) -> void:
	# The positional wind-up replaces the generic, non-positional servo warning.
	if weapon in [&"baton", &"war_cannon"] and TellCues.enabled():
		return
	super._on_telegraph(weapon)
