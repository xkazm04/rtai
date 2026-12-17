class_name RewireGrid09
extends "res://dev/field/rewire/lattice.gd"
## Axial coordinates. Keep the route and dealer's aim in public state so the
## forecast, the pilot and a real player can all ask the same questions.
const CARD = RewireShoe09.Card
const STRIDE: int = 13
const GAIT: int = 2
const COVER: int = 3
const POWER: int = 2
const EDGE_HIT: int = 4
const PORTS: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(2, -1), Vector2i(-2, 1), Vector2i(1, 1)]

var hero := Vector2i(-1, 0)
var house := Vector2i(1, 0)
var anchor := hero
var prior := house
var slide: Array[Vector2i] = []
var track: Array[Vector2i] = []
var left: int = GAIT
var walked: int
var zones: int
var slugs: int
var blows: int
var pushes: int
var pulls: int
var jams: int
var charged: int
var response: int = 0
var contact := EMPTY
var _adapt: int


func _init() -> void:
	super()
	_index()


func legal(id: int, from: Vector2i) -> bool:
	var gap: int = distance(from, house)
	match id:
		CARD.PUNCH, CARD.BREAKER:
			return gap >= 1 and gap <= 2
		CARD.ROLL:
			return gap >= 2 and gap <= 5
	return true


func bonus(id: int, from: Vector2i) -> int:
	var extra: int = POWER if PORTS.has(from) else 0
	if id in [CARD.PUNCH, CARD.BREAKER] and distance(from, house) == 1:
		extra += 3
	if id == CARD.BREAKER and legal(id, from) and displacement(id, from) == house:
		extra += EDGE_HIT
	return extra


## The six candidate rays are compared using the axial metric. A push
## into the rim stays on its tile and adds crush damage. A pull stops
## alongside Rivet and can set up a second card.
func displacement(id: int, from: Vector2i) -> Vector2i:
	if id != CARD.BREAKER and id != CARD.MAGNET:
		return house
	var axis: Vector2i = house - from if id == CARD.BREAKER else from - house
	var result: Vector2i = house
	var best: int = -999
	for dir: Vector2i in NEIGHBORS:
		var dot: int = (2 * dir.x + dir.y) * (2 * axis.x + axis.y) + 3 * dir.y * axis.y
		var candidate: Vector2i = house + dir
		if dot > best or (dot == best and not tiles.has(result) and tiles.has(candidate)):
			best = dot
			result = candidate
	return result if tiles.has(result) and result != from else house


func impact(id: int) -> void:
	contact = EMPTY
	if RewireShoe09.attacks(id):
		_adapt = -1 if id == CARD.ROLL else 1
		charged += int(PORTS.has(hero))
	var landing: Vector2i = displacement(id, hero)
	if landing == house:
		jams += int(id == CARD.BREAKER)
		return
	pushes += int(id == CARD.BREAKER)
	pulls += int(id == CARD.MAGNET)
	contact = house
	house = landing
	_index()


func exposed(at: Vector2i) -> bool:
	# A salvo rakes a line through Rivet's last position. Rapid fire
	# saturates a disc. Other attacks trace a fork or a split crossfire.
	var v: Vector2i = at - anchor
	match zones:
		0:
			return v.y == 0
		1:
			return v.x == 0 or v.x + v.y == 0
		2:
			return distance(at, anchor) <= 1
		_:
			return v.y == 0 or v.x + v.y == 0


func _index() -> void:
	_spread(hero, house, left)


func go(option: int) -> bool:
	var i: int = option - STEP
	if i < 0 or i >= tiles.size() or not _routes.has(tiles[i]):
		return false
	track = route(tiles[i])
	walked += costs[tiles[i]]
	left -= costs[tiles[i]]
	hero = tiles[i]
	_index()
	return true


func charge() -> void:
	left += 2
	_index()


func next(turn: int, family: int) -> void:
	# The dealer backs away when cornered, closes against a distant
	# shooter and drifts across the table to keep a flank open.
	anchor = hero
	prior = house
	contact = EMPTY
	response = _adapt
	_adapt = 0
	left = GAIT
	zones = family % 4
	_spread(house, hero, 2)
	var best: int = -999
	var desired: int = clampi(2 + int(family in [0, 2, 4, 5]) + response, 2, 4)
	for candidate: Vector2i in costs:
		if candidate == prior:
			continue
		var gap: int = distance(hero, candidate)
		var v: Vector2i = candidate - hero
		var dx: int = absi(v.x * 2 + v.y)
		var value: int = -14 * absi(gap - desired) - absi(candidate.y)
		value -= 13 * int(dx < 2) + 2 * absi(candidate.x * 2 + candidate.y)
		value += costs[candidate] * 3 + (1 if turn % 2 else -1) * candidate.y
		if value > best:
			house = candidate
			best = value
	slide = route(house)
	_index()


func copy_from(source: RewireGrid09) -> void:
	hero = source.hero
	house = source.house
	anchor = source.anchor
	zones = source.zones
	left = source.left
	_index()
