class_name FarLook
extends WorldSystem
## n45: the picture stands at one place of the city while the simulation stays round Rivet (dev,
## filming: city_drive --drive-look=<x,y>). The view reads the city's focus after the tick, so the
## last system of a tick puts it on the place and the first of the next one puts it back.

var _city: CitySystem = null
var _look: Vector2 = Vector2.ZERO
var _real: Vector2 = Vector2.INF
var _first: FarLook = null


static func mount(world: World, look: Vector2) -> void:
	var systems: Array[WorldSystem] = world.loop()._systems
	var last: FarLook = FarLook.new()
	last._first = FarLook.new()
	last._look = look
	for sys: WorldSystem in systems:
		if sys is CitySystem:
			last._city = sys as CitySystem
			last._first._city = last._city
	systems.push_front(last._first)
	systems.push_back(last)


func setup(_ctx: WorldContext) -> void:
	pass


func step(_tick: int, _input: TickInput) -> void:
	if _first != null:
		_first._real = _city.focus
		_city.focus = _look
	elif _real != Vector2.INF:
		_city.focus = _real
