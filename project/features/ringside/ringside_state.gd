class_name RingsideState
extends RefCounted
## The game state Ringside's verbs read and change, as a port onto the features that own it (the
## quest stage's Wallet, HeatMeter and PayphoneRouter, the QuestSystem and its places). Every
## change goes through those features' own setters (Wallet.add, HeatMeter.set_level,
## PayphoneRouter.hold, QuestSystem.offer). Tests subclass it with fakes.

var wallet: Wallet = null
var heat: HeatMeter = null
var router: PayphoneRouter = null
var quests: QuestSystem = null
var places: QuestPlaces = null


static func of(
	p_wallet: Wallet,
	p_heat: HeatMeter,
	p_router: PayphoneRouter,
	p_quests: QuestSystem,
	p_places: QuestPlaces = null
) -> RingsideState:
	var s: RingsideState = RingsideState.new()
	s.places = p_places
	s.wallet = p_wallet
	s.heat = p_heat
	s.router = p_router
	s.quests = p_quests
	return s


func cash() -> int:
	return wallet.cash if wallet != null else 0


func wanted() -> int:
	return heat.level if heat != null else 0


func max_wanted() -> int:
	return heat.max_level if heat != null else 0


func pay_out(amount: int) -> void:
	wallet.add(-amount)


func set_wanted(level: int) -> void:
	heat.set_level(level)


func hold_calls(on: bool) -> void:
	if router != null:
		router.hold(on)


## The contract on offer or running ("" when none).
func open_contract() -> String:
	if quests == null or quests.runner == null:
		return ""
	var runner: QuestRunner = quests.runner
	if runner.state in [QuestRunner.State.OFFERED, QuestRunner.State.ACTIVE]:
		return String(runner.pkg.id)
	return ""


## Offers contract `id` (its package from quests/<id>/quest.json); "" when it is on offer, else
## the reason it is not.
func offer_contract(id: String) -> String:
	if open_contract() != "":
		return "contract_busy"
	if quests == null or places == null:
		return "no_contract_board"
	var loaded: QuestLoader.Result = QuestLoader.load_package(id, QuestRules.shipped(), places)
	if loaded.package == null:
		return "unknown_contract"
	return "" if quests.offer(loaded.package) else "contract_busy"


## The short state line a mid-call `query` gets.
func answer() -> String:
	var contract: String = open_contract()
	return (
		"cash %d, wanted level %d of %d, open contract: %s"
		% [cash(), wanted(), max_wanted(), contract if contract != "" else "none"]
	)
