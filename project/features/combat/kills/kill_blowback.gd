class_name KillBlowback
extends Node2D
## GibSim carries the whole body through flight and skid. Weapon-specific drawings
## follow their authored ticks. The ordinary hand cannon fall reaches the ground in six.

const FALL_TICKS: int = 6

var clock: SignatureKills
var body: Node2D
var cells: Sprite2D
var wound: KillExitWound
var _born: int
var _dir: Vector2
var _feet: Vector2
var _extra: KillTrackRows.Extra
var _land_tick: int = FALL_TICKS


func mount(rig: CutRig, copy: Node2D, row: SignatureKill, dir: Vector2, ppm: float) -> void:
	name = copy.name
	body = copy
	_dir = dir
	_born = clock.tick
	wound = KillExitWound.attach(body, rig, row, dir, ppm)
	if wound != null:
		wound.kills = clock
		wound.tick0 = _born
	_extra = KillTrackRows.of(row.id)
	cells = KillFallCells.attach(rig, body, dir, _extra)
	if KillDeathCells.owns(cells):
		_land_tick = _extra.cells_at[-1]
		KillFallCells.face(cells, (-dir).angle())
	if cells == null:
		_feet = KillTrack.measure(body, ppm)[0]
	body.position = Vector2.ZERO
	add_child(body)


func _process(_delta: float) -> void:
	var age: int = clock.tick - _born
	if age <= 0 and not KillDeathCells.owns(cells):
		return
	var progress: float = clampf(float(age) / FALL_TICKS, 0.0, 1.0)
	if cells != null:
		if not cells.visible:
			for ch: CanvasItem in body.get_children():
				ch.visible = ch == cells or ch == wound
		if KillDeathCells.owns(cells):
			cells.frame_coords.y = maxi(0, KillDeathCells.frame_at(_extra, age))
		else:
			KillFallCells.step(cells, progress * StreetWalkerFall.FALL_AT[-1])
		if wound != null:
			wound.position = cells.transform * KillCellBody.centroid(cells)
	else:
		var basis: Transform2D = KillTrack.basis(_dir, _dir, Vector3(0.0, 1.0, progress), 1.0)
		KillTrack.lay(body, _feet, basis, Vector2.ZERO)
	if age >= _land_tick:
		set_process(false)
