class_name ShieldTrue
extends RefCounted
## n45 (--shield-true-n45, drawing only): a street officer is drawn as what he is in a fight. The
## city makes its ordinary foot officers with look 7 (SimConst.ART_COP), a passer-by's look, so
## RigVariant.look_for took patrol or riot by his number: half of them carried a riot shield they
## do not have (RoamCops.archetype: a patrol officer). Here every look that is no officer's own is
## the patrol officer's; the squad's riot (6) and SWAT (8) stay. A host asks for it, so a quest's
## figures keep the drawing they have.
## The far crowd is written by the sim in C++, which picks by the number too. Its shader is told who
## really has a shield (`tell`) and prints everybody else of the riot row as patrol.

const FLAG: String = "--shield-true-n45"
const PATROL: int = 5
const RIOT: int = 6
const OWN: Array[int] = [PATROL, RIOT, RigVariant.SWAT, RigFeed.LOOK_AUTO]
const BITS: int = 32

var _riot: PackedInt32Array = PackedInt32Array()


## Null with the switch off.
static func make() -> ShieldTrue:
	return ShieldTrue.new() if LaunchArgs.on(FLAG) else null


## The look to draw an officer with whom the sim gave `look`.
static func look_of(look: int) -> int:
	return look if look in OWN else PATROL


## The near officers, after the host has filled their rows.
func dress(feed: RigFeed) -> void:
	var i: int = feed.kinds.find(BodyPlan.Kind.COP)
	while i >= 0 and i < feed.count:
		feed.looks[i] = look_of(feed.looks[i])
		i = feed.kinds.find(BodyPlan.Kind.COP, i + 1)


## The far ones: `looks` is the sim's look of every slot, `m` the people layer's material.
func tell(m: ShaderMaterial, looks: PackedByteArray) -> void:
	var now: PackedInt32Array = slots(looks)
	if m == null or now == _riot:
		return
	_riot = now
	m.set_shader_parameter("riot_slots", now)
	m.set_shader_parameter("shields_true", true)


## One bit a slot: the sim gave him the riot officer's look.
static func slots(looks: PackedByteArray) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	@warning_ignore("return_value_discarded")
	out.resize(ceili(SimConst.CAP / float(BITS)))
	var slot: int = looks.find(RIOT)
	while slot >= 0 and slot < SimConst.CAP:
		var word: int = floori(slot / float(BITS))
		out[word] = out[word] | (1 << (slot % BITS))
		slot = looks.find(RIOT, slot + 1)
	return out
