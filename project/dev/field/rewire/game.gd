extends Node3D
## Rewire. The stage and pilot observe the exact same table as manual play.
var outcome: StringName
var d := RewireClock09.new()
var theatre := RewireTheatre09.new()
var counter := RewireCounter09.new()
var readout := RewireReadout09.new()
var hand := RewireHand09.new()
var route := RewireWire09.new()
var notes := RewireNotes09.new()
var controls := RewireInput09.new()
var bot := RewirePilot09.new()
var attacks := RewireSalvo09.new()
var impacts := RewirePulse09.new()
var score := RewireScore09.new()
var tickets := RewireTickets09.new()
var stock := RewireStock09.new()
var late := RewireLate09.new()


func _ready() -> void:
	add_child(theatre)
	route.d = d
	route.hand = hand
	route.board = theatre
	readout.d = d
	counter.d = d
	counter.z_index = 33
	notes.d = d
	hand.calm = theatre.calm
	attacks.board = theatre
	attacks.d = d
	impacts.board = theatre
	impacts.d = d
	add_child(score)
	theatre.front.add_child(route)
	theatre.front.add_child(attacks)
	theatre.front.add_child(impacts)
	theatre.front.add_child(readout)
	tickets.d = d
	tickets.calm = theatre.calm
	theatre.front.add_child(tickets)
	theatre.front.add_child(hand)
	theatre.front.add_child(notes)
	theatre.front.add_child(counter)
	notes.z_index = 38
	late.d = d
	late.hand = hand
	late.z_index = 32
	theatre.front.add_child(late)
	stock.d = d
	stock.z_index = 52
	theatre.front.add_child(stock)
	_paint()


func _unhandled_input(event: InputEvent) -> void:
	controls.listen(event)


func advance(pilot: bool) -> void:
	if pilot:
		bot.read(d)
		d.advance(bot.option, bot.tap)
	else:
		controls.read(d, theatre, hand)
		d.advance(controls.option, controls.tap, controls.change_rules)
	score.update(d)
	outcome = d.outcome
	_paint()


func _paint() -> void:
	theatre.pose(d)
	hand.update(d)
	attacks.update()
	impacts.update()
	counter.mouse = controls.mouse
	counter.queue_redraw()
	readout.mouse = controls.mouse
	notes.mouse = controls.mouse
	notes.pad = controls.pad
	readout.pad = controls.pad
	stock.visible = controls.inspect
	stock.mouse = controls.mouse
	if stock.visible:
		stock.queue_redraw()
	readout.update(theatre)
	route.queue_redraw()
	late.queue_redraw()
	notes.queue_redraw()
	tickets.queue_redraw()


func report() -> Dictionary:
	var data: Dictionary = {
		"turns": d.turn,
		"hp": d.hp,
		"dealer": d.dealer,
		"plays": d.plays,
		"perfect": d.boosts,
		"taps": d.taps,
		"drafts": d.shoe.additions,
		"shuffles": d.shoe.reshuffles,
		"removed": d.pledge.removed,
		"pledge_ticks": d.pledge.bought_at,
		"vault": d.vault
	}
	if d.shoe.night:
		data["red_eye"] = true
	return data
