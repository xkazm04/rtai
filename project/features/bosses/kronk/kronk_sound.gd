class_name KronkSound
extends Node
## What Kronk's weight sounds like (render side only, its own AudioService with a fixed jitter
## seed, the ServoHorn pattern): a low thud per footfall, a heavier one when the lurch lands,
## the crash of the magnet into the ground, a clang when Rivet strikes the stuck magnet and a
## crackle when it jams. Rows `kronk_*` of audio_cues.json; a missing row is silent.

const SEED: int = 9400
const STEP: StringName = &"kronk_step"
const LAND: StringName = &"kronk_land"
const SLAM: StringName = &"kronk_slam"
const CLANG: StringName = &"kronk_clang"
const JAM: StringName = &"kronk_jam"
## n38: the hunting magnet hitches up its cable at the lock (the "move now" is heard too).
const HITCH: StringName = &"kronk_hitch"

var service: AudioService = null
## Cues asked for, by id (the tests' and the films' count; a culled cue still counts as asked).
var asked: Dictionary[StringName, int] = {}


static func attach(parent: Node) -> KronkSound:
	var s: KronkSound = KronkSound.new()
	s.service = AudioService.new(AudioTables.shipped(), SEED)
	parent.add_child(s)
	s.add_child(s.service)
	return s


## Plays `id` at `at` (m) on sim tick `tick`.
func play(id: StringName, at: Vector2, tick: int) -> void:
	asked[id] = asked.get(id, 0) + 1
	if service != null:
		@warning_ignore("return_value_discarded")
		service.cue(id, at, tick)
