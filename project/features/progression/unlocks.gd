class_name Unlocks
extends RefCounted
## wk 02 CL-14: campaign unlocks that persist (quest.json `unlocks` ids such as weapon:,
## safehouse:, system:, giver:). Quest 1 grants its five at payment; later quests gate on has().
## Stored in the progress ledger (Save.progress()), independent of --meta.


static func has(id: String) -> bool:
	return _book().campaign_unlocks.has(id)


## Adds `ids` (once each) and stores the ledger; false when the store is read-only.
static func grant(ids: Array) -> bool:
	var book: ProgressLedger = _book()
	book.grant_campaign(ids)
	var store: ProgressStore = Save.progress()
	if not store.save(book.to_dict()):
		return false
	store.flush()
	return true


static func _book() -> ProgressLedger:
	return ProgressLedger.shipped().from_dict(Save.progress().read())
