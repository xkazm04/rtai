class_name TestStateGuard
extends RefCounted
## 09 CH-04: the process-wide state a test script can leave behind for the next one (InputMap
## actions, the pinned ViewMode, LaunchArgs, Engine time scale and tick rate, the tree's pause).
## gut_pre_run takes a baseline after its own setup and diffs it after every script: each
## difference is one `LEAK <what>` string. Phase 1 reports only; restore() puts the baseline back.

## What the comparison profile of gut_pre_run writes into a tape's head.
const COMPARISON: Array[String] = [
	"--block-men-n45=off",
	"--boss-beat-n45=off",
	"--bossmind-n43=off",
	"--car-loose-n45=off",
	"--cars-brake-n45=off",
	"--chase-bites-n45=off",
	"--chase-clean-n45=off",
	"--city-spell-n45=off",
	"--conductor-n43=off",
	"--cop-low-n45=off",
	"--cruiser-loose-n45=off",
	"--foot-hunt-n45=off",
	"--free-spot-n45=off",
	"--guard-room-n45=off",
	"--hunt-n43=off",
	"--hunters-n43=off",
	"--impact-n44=off",
	"--in-picture-n45=off",
	"--meter-n41=off",
	"--mind-n42=off",
	"--n41=off",
	"--n42=off",
	"--n43=off",
	"--n44=off",
	"--one-more-touch-n45=off",
	"--relay-n41=off",
	"--riot-mill-n45=off",
	"--road-ahead-n45=off",
	"--run-n43=off",
	"--servo-look-n45=off",
	"--shoot-standing-n45=off",
	"--small-faults-n45=off",
	"--solid-n44=off",
	"--squad-n41=off",
	"--street-wrecks-n45=off",
	"--swing-back-n45=off",
	"--they-come-n45=off",
	"--torque-pin-n45=off",
	"--torque-walls-n45=off",
	"--traffic-n45=off",
	"--turns-n44=off",
	"--walk-in-n45=off"
]

var actions: Dictionary[StringName, int] = {}
var view_id: StringName = &""
var view_revision: int = 0
var launch: PackedStringArray = []
var time_scale: float = 1.0
var ticks: int = 60
var paused: bool = false
var _events: Dictionary[StringName, Array] = {}


## Expected simulation header for the explicit comparison profile in gut_pre_run.
static func comparison_flags(extra: Array[String] = []) -> Array[String]:
	var flags: Array[String] = COMPARISON.duplicate()
	flags.append_array(extra)
	flags.sort()
	return flags


static func snapshot(tree: SceneTree = null) -> TestStateGuard:
	var g: TestStateGuard = TestStateGuard.new()
	for action: StringName in InputMap.get_actions():
		var events: Array[InputEvent] = InputMap.action_get_events(action)
		g.actions[action] = events.size()
		g._events[action] = events.duplicate()
	g.view_id = ViewMode.shared().id
	g.view_revision = ViewMode.revision
	g.launch = launch_args()
	g.time_scale = Engine.time_scale
	g.ticks = Engine.physics_ticks_per_second
	g.paused = tree.paused if tree != null else false
	return g


## The parsed command line as args (known flags first, then the unknown ones), sorted.
static func launch_args() -> PackedStringArray:
	var out: PackedStringArray = LaunchArgs.unknown()
	for flag: String in LaunchArgs.known():
		if LaunchArgs.has(flag):
			var v: String = LaunchArgs.value(flag)
			@warning_ignore("return_value_discarded")
			out.append(flag if v.is_empty() else flag + "=" + v)
	out.sort()
	return out


## What `now` differs in from this baseline, one `LEAK <what>` line per difference.
func diff(now: TestStateGuard) -> PackedStringArray:
	var out: Array[String] = []
	for action: StringName in now.actions:
		if not actions.has(action):
			out.append("LEAK InputMap action %s added" % action)
		elif actions[action] != now.actions[action]:
			out.append(
				(
					"LEAK InputMap action %s events %d -> %d"
					% [action, actions[action], now.actions[action]]
				)
			)
	for action: StringName in actions:
		if not now.actions.has(action):
			out.append("LEAK InputMap action %s erased" % action)
	if view_id != now.view_id:
		out.append("LEAK ViewMode %s -> %s" % [view_id, now.view_id])
	if view_revision != now.view_revision:
		out.append("LEAK ViewMode.revision %d -> %d" % [view_revision, now.view_revision])
	if launch != now.launch:
		out.append("LEAK LaunchArgs %s -> %s" % [launch, now.launch])
	if time_scale != now.time_scale:
		out.append("LEAK Engine.time_scale %s -> %s" % [time_scale, now.time_scale])
	if ticks != now.ticks:
		out.append("LEAK Engine.physics_ticks_per_second %d -> %d" % [ticks, now.ticks])
	if paused != now.paused:
		out.append("LEAK SceneTree.paused %s -> %s" % [paused, now.paused])
	return PackedStringArray(out)


## Puts this baseline back (phase 2): the actions and their events, the view, args, Engine, pause.
func restore(tree: SceneTree = null) -> void:
	for action: StringName in InputMap.get_actions():
		if not actions.has(action):
			InputMap.erase_action(action)
	for action: StringName in actions:
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action)
		for event: InputEvent in _events[action]:
			InputMap.action_add_event(action, event)
	if ViewMode.shared().id != view_id:
		ViewMode.select(view_id)
	ViewMode.revision = view_revision
	if launch_args() != launch:
		LaunchArgs.parse(launch)
	Engine.time_scale = time_scale
	Engine.physics_ticks_per_second = ticks
	if tree != null:
		tree.paused = paused
