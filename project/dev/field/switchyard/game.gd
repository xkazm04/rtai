extends Node2D
## The host owns pause and the 60 Hz simulation clock.

var outcome: StringName = &""
var _f := YardRunner.new()
var _control := YardControl.new()
var _pilot := YardPilot.new()

var _sky := YardHarbor.new()
var _world := Node2D.new()
var _actor := YardRivet.new()
var _effects := YardSpray.new()
var _escape := preload("escape.gd").new()
var _breaker := preload("breaker.gd").new()
var _plant := YardMachinery.new()
var _hud := YardHud07.new()
var _audio := YardSound.new()
var _deck: Array[YardStanchion] = []
var _msaa: Viewport.MSAA
var _aspect: Window.ContentScaleAspect
var _left: float
var _manual := true


func set_pilot(enabled: bool) -> void:
	_manual = not enabled


func _ready() -> void:
	_aspect = get_window().content_scale_aspect
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	_msaa = get_viewport().msaa_2d
	get_viewport().msaa_2d = Viewport.MSAA_4X
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_sky)
	add_child(_world)
	_escape.background(_world)
	for pier: YardPier in _f.map.piers:
		var art := YardStanchion.new()
		art.pier = pier
		_deck.append(art)
		_world.add_child(art)
	_world.add_child(_escape)
	_world.add_child(_breaker)
	_world.add_child(_plant)
	_world.add_child(_effects)
	_world.add_child(_actor)
	_sky.foreground(self)
	_hud.f = _f
	_hud.manual = _manual
	add_child(_hud)
	add_child(_audio)
	_show()


func _exit_tree() -> void:
	get_viewport().msaa_2d = _msaa
	get_window().content_scale_aspect = _aspect


func _show() -> void:
	var calm := PlayerSettings.shared().reduced_motion
	var target := clampf(_f.p.x - 401., 0., _f.map.stop - 771.)
	if _f.respawn == 0:
		_left = lerpf(_left, target, .152 if not calm else .105)
	if _f.immunity == 72:
		_left = target
	_world.position = Vector2(-_left, _pan(_f.p.y, calm))
	_sky.update(_left, _f.map.stop, _f.tick)
	for i: int in _deck.size():
		var item := _deck[i]
		var point := item.pier.place(_f.tick)
		item.visible = point.x < _left + 1670. and point.x + item.pier.width > _left - 969.
		if item.visible:
			item.position = point
	_escape.update(_f)
	_breaker.update(_f)
	_plant.update(_f)
	_effects.update(_f, calm)
	_actor.update(_f)
	_hud.update()


## A late air kick can put Rivet above the rail. Ease the camera up
## only in those last pixels, leaving ordinary jumps on a stable horizon.
func _pan(sole_y: float, calm: bool) -> float:
	var above := maxf(0., (166. if calm else 180.) - sole_y)
	return above * above / (above + (22. if calm else 30.))


func advance(pilot: bool) -> void:
	if pilot:
		_pilot.command(_f, _control)
	else:
		_control.read()
	_f.advance(_control)
	outcome = _f.outcome
	_show()
	_audio.update(_f, _sky.fracture)


func report() -> Dictionary:
	var summary := {
		"pier": _f.latest + 1,
		"detonator": _f.rescue.key >= 0,
		"rescues": _f.rescue.count(),
		"remote": _f.rescue.remote,
		"isolated": _f.rescue.isolated(_f.rescue.LAST_PRESS, _f.tick),
		"hearts": _f.hearts,
		"swings": _f.line.swings,
		"jumps": _f.jumps,
		"cells": _f.coins.total,
		"springs": _f.springs,
		"lower": _f.recoveries,
		"missed": _f.misses,
		"presses": _f.presses,
		"repairs": _f.coins.repaired,
		"air_kicks": _f.spent,
		"dives": _f.motor.drops,
		"slams": _f.motor.slams,
		"snaps": _f.line.snaps,
		"meters": roundi(_f.p.x * .01)
	}
	if not _f.coins.sealed.is_empty():
		summary["seals"] = _f.coins.sealed.size()
	return summary
