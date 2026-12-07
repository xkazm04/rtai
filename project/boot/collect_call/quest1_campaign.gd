class_name Quest1Campaign
extends RefCounted
## What a quest-1 run leaves to the campaign (Quest1Game's seam): its beat autosaves; its cash,
## banked in the CampaignStore as the Wallet changes and seeding the next Start's Wallet
## (money-between-runs); the unlocks a paid run grants (wk 02 CL-14). Only a real session touches
## them: a game with a save path that is not a --replay. A test opts in to the bank by setting
## `store` (on a TestTmp.dir root).

## The bank under the save profile (null until a real session needs it, or a test's).
var store: CampaignStore = null


## Start: a fresh run whose Wallet starts at the banked cash; null when the quest does not load.
func open(events: EventBus, data: DataStore, save_path: String) -> Quest1Session:
	var s: Quest1Session = Quest1Session.open(events, data)
	var bank: CampaignStore = _bank(save_path)
	if s != null and bank != null:
		s.externals.seed_cash(bank.state.cash)
	return s


## A run begins (Start or Continue): its beat autosaves go to the save slots and the bank
## follows its Wallet from now on (the last run attached wins); neither in a test or a replay.
func attach(session: Quest1Session, save_path: String) -> void:
	if save_path != "":
		session.autosave.sink = Save.autosave
	var bank: CampaignStore = _bank(save_path)
	if bank == null:
		return
	var wallet: Wallet = session.stage.wallet
	bank.follow(session.stage.events(), func() -> int: return wallet.cash)


## A paid run: the quest's unlocks persist (tests run with save_path "").
func settle(session: Quest1Session, save_path: String) -> void:
	if save_path != "":
		@warning_ignore("return_value_discarded")
		Unlocks.grant(session.system.runner.granted_unlocks)


func _bank(save_path: String) -> CampaignStore:
	if store == null and save_path != "" and not LaunchArgs.has("--replay"):
		store = CampaignStore.new(Save.slots().root)
		store.read()
	return store
