extends Node2D
## Field adapter. Start on the first order so the player can read the field,
## preselect a crew, or try the controls without losing the first wave.
var outcome: StringName
var s := DockFront08.new()
var bot := DockPilot08.new()
var screen := DockCanvas08.new()
var mixer := preload("res://dev/field/dock/sound.gd").new()


func set_pilot(enabled: bool) -> void:
	screen.pilot = enabled


func _ready() -> void:
	var paper := CanvasLayer.new()
	screen.s = s
	add_child(paper)
	paper.add_child(screen)
	add_child(mixer)


func _input(event: InputEvent) -> void:
	if not screen.pilot:
		screen.input.listen(event, get_viewport_rect().size)


func advance(pilot: bool) -> void:
	if pilot:
		bot.play(s)
		screen.input.scope.follow(s.tick, screen.calm)
	else:
		screen.input.advance(s)
	if pilot or screen.input.launched:
		s.advance()
		mixer.sync(s)
	screen.queue_redraw()
	outcome = s.outcome


func report() -> Dictionary:
	return s.report()
