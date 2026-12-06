extends GutTest
## The `duel` bot style: guards just as a parryable blow lands, rolls from one that cannot be
## parried, and goes for whoever is broken.


class View:
	extends BotView

	func add(id: int, at: Vector2, blow: int, parry: bool = true) -> BotView.Hostile:
		var h: BotView.Hostile = BotView.Hostile.new()
		h.id = id
		h.pos = at
		h.blow_ticks = blow
		h.blow_reach_m = 2.0
		h.parryable = parry
		_hostiles.append(h)
		return h


var view: View
var duel: BotDuel


func before_each() -> void:
	view = View.new()
	view.player().can_guard = true
	view.player().can_roll = true
	var profile: BotProfile = BotProfile.shipped(&"expert")
	profile.tells_read = 1.0
	duel = BotDuel.new(profile, RngRegistry.new(4))


func test_it_guards_toward_a_blow_about_to_land_and_not_before() -> void:
	var foe: BotView.Hostile = view.add(1, Vector2(1.5, 0.0), 40)
	assert_eq(duel.defend(view, 0).action, &"")
	foe.blow_ticks = 0
	var choice: BotDefence.Choice = duel.defend(view, 40)
	assert_eq(choice.action, &"guard")
	assert_eq(choice.aim, Vector2.RIGHT)


func test_it_rolls_from_a_blow_that_cannot_be_parried() -> void:
	@warning_ignore("return_value_discarded")
	view.add(1, Vector2(1.5, 0.0), 10, false)
	assert_eq(duel.defend(view, 0).action, &"roll")


func test_it_goes_for_the_broken_one_first() -> void:
	@warning_ignore("return_value_discarded")
	view.add(1, Vector2(1.0, 0.0), -1)
	var prey: BotView.Hostile = view.add(2, Vector2(0.0, 2.5), -1)
	prey.broken = true
	var intent: GauntletBot.Intent = GauntletBot.Intent.new()
	BotDuel.steer(intent, view)
	assert_eq(intent.aim, Vector2.DOWN)
	assert_eq(intent.attack, &"melee")
