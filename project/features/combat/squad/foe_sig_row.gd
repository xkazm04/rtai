class_name FoeSigRow
extends RefCounted

var kind: StringName


static func from_row(t: DataTable, row: Dictionary) -> FoeSigRow:
	var sig: FoeSigRow = FoeSigRow.new()
	sig.kind = StringName(t.text(row, "kind"))
	return sig
