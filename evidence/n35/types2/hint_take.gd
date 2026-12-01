extends "../../../tools/film/owner_take.gd"
## n35 types2 Y3 take (evidence only): the staged robot take, plus three wheel scrolls (plasma sword
## -> hands -> chainsaw -> plasma sword) while Rivet walks up to the shield robot, so the wheel's
## readout shows each weapon's pip against it; the same scrolls in front of the war machine.

const SCROLL_AGES: Array[int] = [-100, -88, -76]


func _process(delta: float) -> void:
	var tick: int = session.tick()
	if robots and tick >= 4:
		var idx: int = clampi(floori(float(tick - FIRST + 96) / gap), 0, HUMAN.size() - 1)
		if idx >= 3 and (tick - FIRST - idx * gap) in SCROLL_AGES:
			OpeningFilmPad.scroll(session.live)
	super(delta)
