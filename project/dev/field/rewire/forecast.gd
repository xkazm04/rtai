class_name RewireForecast09
extends RewireTable09
## Quote the selected play followed by End Turn, without timed bonuses.
## Work from public information. The simulated shoe never sees a hidden card.
var valid: bool
var locks: int
var rivet: int
var house: int


func quote(d: RewireTable09, card_id: int = -1, spot: Vector2i = RewireGrid09.EMPTY) -> void:
	var moving: bool = spot != grid.EMPTY
	var target: Vector2i = spot if moving else d.grid.hero
	valid = card_id < 0 or (COST[card_id] <= d.energy and d.grid.legal(card_id, target))
	if not valid:
		return
	_copy(d)
	if moving:
		valid = grid.go(grid.order(spot))
		if not valid:
			return
	if card_id >= 0:
		# Cell has no effect on a reply if we end here. Its draw stays private.
		if card_id != CARD.CELL:
			cast(card_id, false)
	for i: int in HITS[index()]:
		if hp <= 0 or dealer <= 0 or vault >= 3:
			break
		clear()
		reply(false, i == 0)
	locks = vault
	house = dealer
	rivet = hp


func _copy(d: RewireTable09) -> void:
	grid.copy_from(d.grid)
	turn = d.turn
	shoe.night = d.shoe.night
	hp = d.hp
	dealer = d.dealer
	block = d.block
	armor = d.armor
	energy = d.energy
	attacks = d.attacks
	boost = d.boost
	multiply = d.multiply
	flipped = d.flipped
	thorn = d.thorn
	vault = d.vault
	stolen = d.stolen
	reflection = d.reflection
	clear()
