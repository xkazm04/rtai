class_name GunLog
extends Node
## n45 guns-all (dev): what is drawn of Rivet and of what he holds, one tab-separated line a tick:
## the sheet and its cell where they stand, the weapon asked for and the one in his hand, whether
## the drawn figure or a loose part carries it, and where a round's muzzle was put. Read by
## tools/art/rivet_gun_count.py. It only reads.

const HEADER: String = (
	"tick\twant\tsim\tshown\tstate\tsheet\tframe\tcols\trows\tflip\tdx\tdy\tsx\tsy\tox\toy\trot"
	+ "\tpress\tneck\tx\ty\tmps\toct\taim\towns\tloose\tshots\tage\tmx\tmy\tbusy\tart"
)

var want: String = ""
var _stage: CollectCallStage
var _cast: ArenaRigs
var _file: FileAccess
var _held: RivetHeldView
var _last: int = -1


static func attach(host: Node, stage: CollectCallStage, cast: ArenaRigs, path: String) -> GunLog:
	var out: GunLog = GunLog.new()
	out._stage = stage
	out._cast = cast
	out._file = FileAccess.open(path, FileAccess.WRITE)
	out.process_priority = 100
	if out._file == null or not out._file.store_line(HEADER):
		Log.error("gun_log", "cannot write %s" % path)
		return out
	host.add_child(out)
	for node: Node in host.find_children("*", "", true, false):
		if node is RivetHeldView:
			out._held = node
	return out


func _process(_delta: float) -> void:
	var arena: CombatArena = _stage.arena
	if _file == null or arena == null or arena.rivet == null or arena.tick == _last:
		return
	var rig: CutRig = _cast.rigs.rig_for(arena.rivet.id)
	if rig == null or rig.head_card == null or rig.head_card.texture == null:
		return
	_last = arena.tick
	var row: Array = [arena.tick, want, arena.rivet.weapon, RivetFrames.weapon_of(rig)]
	row.append(_stage.pilot.hold.state if _stage.pilot != null else -1)
	row.append_array(_card(rig, rig.head_card))
	row.append_array(_body(rig, arena))
	@warning_ignore("return_value_discarded")
	_file.store_line("\t".join(row.map(func(v: Variant) -> String: return str(v))))


func _card(rig: CutRig, card: Sprite2D) -> Array:
	var at: Vector2 = card.global_position - rig.global_position
	var press: Vector2 = RivetPress._cell(card)
	var out: Array = [card.texture.resource_path.trim_prefix(RivetStrips.DIR), card.frame]
	out.append_array([card.hframes, card.vframes, int(card.flip_h), at.x, at.y])
	out.append_array([card.global_scale.x, card.global_scale.y, card.offset.x, card.offset.y])
	out.append_array([card.global_rotation, press.x, press.y])
	return out


func _body(rig: CutRig, arena: CombatArena) -> Array:
	var aim: float = RivetStrips.aim_of(rig)
	var loose: bool = _held != null and _held._sprite != null and _held._sprite.is_visible_in_tree()
	loose = loose and _held._sprite.modulate.a * _held._sprite.self_modulate.a > 0.05
	var muzzle: Vector2 = Vector2(INF, INF)
	if HeldMuzzle.fresh():
		var card: Sprite2D = rig.head_card
		var to_card: Transform2D = card.get_global_transform_with_canvas().affine_inverse()
		muzzle = card.global_transform * (to_card * HeldMuzzle._canvas_px) - rig.global_position
	var at: Vector2 = arena.rivet.pos
	var out: Array = [at.x, at.y, rig.speed_now / CharacterRigs.PX_PER_M, RivetFrames.oct_of(rig)]
	out.append_array(["%.1f" % rad_to_deg(aim), int(RivetFrames.owns_weapon(rig)), int(loose)])
	out.append_array([arena.gun.shots_fired if arena.gun != null else _stage.shots_fired])
	out.append_array([rig.get_meta(RivetNoFlash.AGE, -1), muzzle.x, muzzle.y])
	return out + [StopLog._busy(rig), ViewMode.shared().art]
