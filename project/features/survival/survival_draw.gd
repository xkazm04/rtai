class_name SurvivalDraw
extends GauntletDraw
## n45 survival-look: a hand in the yard is never three bare percentages. When the ordinary draw
## deals only those, the last card is dealt again from the weapons, ghosts and effects that are on
## offer at that wave, by their own weights. Nothing new is on offer and nothing comes earlier.


func offer(
	wave: int, history: Array[Dictionary], held: Array[StringName], reserve: Dictionary = {}
) -> Array[StringName]:
	var hand: Array[StringName] = super.offer(wave, history, held, reserve)
	if hand.is_empty() or not hand.all(_bare):
		return hand
	var drawn: StringName = _something(wave, history, held)
	if drawn != &"":
		hand[-1] = drawn
		last_offer = hand.duplicate()
	return hand


func _bare(id: StringName) -> bool:
	return rows[id]["kind"] == "stat"


## One card with a picture, or &"" when Rivet has them all.
func _something(wave: int, history: Array[Dictionary], held: Array[StringName]) -> StringName:
	var pool: Array[StringName] = []
	var total: int = 0
	for id: StringName in _eligible(wave, history, held):
		if not _bare(id):
			pool.append(id)
			total += _weight(id)
	if pool.is_empty():
		return &""
	var ticket: int = _rng.randi_range(1, total)
	for id: StringName in pool:
		ticket -= _weight(id)
		if ticket <= 0:
			return id
	return pool[-1]
