class_name MenuSound
extends Node
## n45 (--sound-gaps-n45): the menus had sounds (audio_cues.json ui_click, ui_back) and no page
## ever asked for one: every press was mute. This hangs on a MenuStack: a button, or a setting
## stepped left or right, clicks; a page that closes sounds the way back. One sound a frame, the
## way back first (Back is a button too). It plays while the tree is paused.

const CLICK: StringName = &"ui_click"
const BACK: StringName = &"ui_back"
const SEED: int = 4500

## Sounds started, by cue (evidence and tests).
var played: Dictionary[StringName, int] = {}
var _tables: AudioTables = AudioTables.shipped()
var _bank: SoundBank = SoundBank.new()
var _dice: AudioDice = AudioDice.new(SEED)
var _player: AudioStreamPlayer = AudioStreamPlayer.new()
var _stack: MenuStack = null
var _frame: int = -1


## Null with the flag off.
static func attach(stack: MenuStack) -> MenuSound:
	if not SoundGaps.on():
		return null
	var m: MenuSound = MenuSound.new()
	m._stack = stack
	stack.add_child(m)
	@warning_ignore_start("return_value_discarded")
	stack.page_opened.connect(func(_id: StringName) -> void: m._wire())
	stack.page_closed.connect(func(_id: StringName) -> void: m._play(BACK))
	@warning_ignore_restore("return_value_discarded")
	return m


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if AudioServer.get_bus_index(&"ui") < 0:  # a title screen before any fight has built them
		AudioBuses.new(_tables.mix).ensure()
	add_child(_player)


## Every button of the page on top, once; again after each press (a tab lays out new rows).
func _wire() -> void:
	var page: MenuPage = _stack.top()
	if page == null:
		return
	for n: Node in page.find_children("*", "BaseButton", true, false):
		var button: BaseButton = n
		if button.pressed.is_connected(_on_press):
			continue
		@warning_ignore_start("return_value_discarded")
		button.pressed.connect(_on_press)
		if button is OptionRow:
			(button as OptionRow).value_changed.connect(_on_press.unbind(1))
		@warning_ignore_restore("return_value_discarded")


func _on_press() -> void:
	_play(CLICK)
	_wire.call_deferred()


func _play(id: StringName) -> void:
	var now: int = Engine.get_process_frames()
	var cue: AudioCue = _tables.cue(id)
	if now == _frame or cue == null or not is_inside_tree():
		return
	_frame = now
	_player.stream = _bank.stream(cue, _dice.take(id, cue.takes))
	_player.bus = cue.bus
	_player.volume_db = cue.gain_db
	_player.play()
	played[id] = played.get(id, 0) + 1
