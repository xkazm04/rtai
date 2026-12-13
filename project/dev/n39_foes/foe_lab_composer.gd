class_name FoeLabComposer
extends GauntletComposer
## The lab's waves: the same chosen roster every wave (dev only; the game's composer is untouched).

const LABS: Dictionary[String, Array] = {
	"pouncer": [&"pouncer"],
	"pouncers": [&"pouncer", &"pouncer"],
	"winch": [&"winch"],
	"lobber": [&"lobber"],
	"snapper": [&"snapper"],
	"snapper_pair": [&"snapper", &"pouncer", &"pouncer"],
	"winch_line": [&"winch", &"riot_cop", &"riot_cop"],
	"lobber_guns": [&"lobber", &"patrol_cop", &"patrol_cop", &"patrol_cop"],
	"mixed": [&"pouncer", &"winch", &"lobber", &"riot_cop", &"patrol_cop", &"patrol_cop"],
}

var roster: Array[StringName] = []


static func make(registry: RngRegistry, lab: String) -> FoeLabComposer:
	var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	var table: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	var out: FoeLabComposer = FoeLabComposer.new(
		registry, rules, table.array(table.raw, "archetypes")
	)
	out.roster.assign(LABS[lab])
	return out


func compose(_wave: int) -> Array[StringName]:
	return roster.duplicate()
