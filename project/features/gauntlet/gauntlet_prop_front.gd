class_name GauntletPropFront
extends PropOcclusion
## n45 stall-roof (`--stall-roof-n45`): who stands behind a stall, a dumpster or a planter is behind
## it. The street's cover is painted on the floor, under everybody, and its picture reaches a metre
## or two up past its solid box: whoever stood there stood on the roof. As in the boss arenas
## (PropOcclusion) the piece covers him. Drawn a second time up here a grey dumpster turned black
## (this canvas prints one ink a pixel), so the street as it is printed is copied before any body is
## drawn and laid back over him, as CityOcclusion does it with the houses. It is laid on at COVER:
## a man who shoots from behind a stall is still seen, as RivetSeen shows Rivet. Drawing only.

const FLAG: String = "--stall-roof-n45"
const SHADER: Shader = preload("res://features/gauntlet/gauntlet_prop_front.gdshader")
## How much of a hidden body the piece takes away. At 0.62 a rifleman aiming from behind the oil
## drums could not be read any more.
const COVER: float = 0.5
## Over every body (RigDepthSort's top band ends below) and under the cars, so that a car keeps its
## place before or behind the piece when somebody walks behind it.
const UNDER_CARS: int = 1

var _street: GauntletStreet
var _copy: BackBufferCopy = BackBufferCopy.new()
var _areas: Dictionary[ArenaStation.Prop, Rect2] = {}
var _arts: Dictionary[ArenaStation.Prop, String] = {}
var _of: Array[GauntletSegment] = []
var _view: int = -1


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## On the street view's actor layer; nothing with the switch off or under a flat view.
static func mount(layer: Node, floor_view: GauntletFloor) -> void:
	if not on() or not ViewMode.shared().occlude:
		return
	var front: GauntletPropFront = GauntletPropFront.new()
	front._street = floor_view.street
	put(front, layer, floor_view)


## `front` over the bodies on `layer`, and the copy it pastes from under them.
static func put(front: GauntletPropFront, layer: Node, floor_view: ArenaFloorView) -> void:
	front._floor = floor_view
	front._layer = layer
	front.name = &"gauntlet_prop_front"
	front.scale = floor_view.scale
	var paste: ShaderMaterial = ShaderMaterial.new()
	paste.shader = SHADER
	front.material = paste
	front.z_index = RenderLayers.z(&"vehicles") - UNDER_CARS
	front.process_priority = 101  # after RigDepthSort, as PropOcclusion.attach
	front._copy.z_index = RenderLayers.z(&"blood") + 1  # blood on the ground is part of the street
	layer.add_child(front._copy)
	layer.add_child(front)


func _process(_delta: float) -> void:
	super._process(0.0)
	_copy.copy_mode = (
		BackBufferCopy.COPY_MODE_DISABLED if _hits.is_empty() else BackBufferCopy.COPY_MODE_VIEWPORT
	)


## The street's own picture of every piece with somebody behind it.
func _draw() -> void:
	var done: Dictionary[ArenaStation.Prop, bool] = {}
	for h: Hit in _hits:
		if done.has(h.prop):
			continue
		done[h.prop] = true
		for line: PackedVector2Array in cut_of(h.area, h.prop, h.area):
			draw_colored_polygon(line, Color(Color.WHITE, strength(h.prop)))


## How much of a body behind `_p` it takes away.
func strength(_p: ArenaStation.Prop) -> float:
	return COVER


func hits() -> Array[Hit]:
	if _stale():
		_lay()
	return super.hits()


func _stale() -> bool:
	return _of != _street.window or _view != ViewMode.revision


## Where the window's pieces are drawn (m).
func _lay() -> void:
	_of = _street.window.duplicate()
	_view = ViewMode.revision
	_areas.clear()
	_arts.clear()
	for block: GauntletSegment in _of:
		for p: ArenaStation.Prop in block.station.props:
			var at: Rect2 = GauntletLandmarks.card_rect(block, p)
			if at.has_area():
				_areas[p] = GauntletFrontage.px(at)
				_arts[p] = block.dressing[GauntletLandmarks.entry_of(p)]


func drawn_area(_r: Rect2, p: ArenaStation.Prop) -> Rect2:
	return _areas.get(p, Rect2())


func cut_of(_r: Rect2, p: ArenaStation.Prop, area: Rect2) -> Array[PackedVector2Array]:
	return GauntletPropArt.outline(_arts[p], area)
