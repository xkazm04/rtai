class_name InputDevice
extends RefCounted
## The app-wide last-used input device (UX-07, STM-09): the keyboard and mouse, or a pad. Fed by
## an observe-only tap (InputTap: it never consumes an event). A switch is held for HOLD_MS before
## another switch may happen, so alternating devices do not flicker the prompts; a stick under
## the deadzone never switches, and on a handheld row mouse motion (the Deck trackpad) does not
## hand the prompts to the keys, only a click or a key does (`click_flips`).

signal changed(pad: bool)

const HOLD_MS: int = 500
const DEADZONE: float = 0.2
## Mouse motion shorter than this (px) is a nudge, not a device change.
const MOTION_PX: float = 3.0

static var _shared: InputDevice = null

var pad: bool = false
var deadzone: float = DEADZONE
var click_flips: bool = false
## The pad's glyph family (PadGlyphs.family: xbox, playstation, nintendo) when a pad was used last.
var family: StringName = &"xbox"
var switches: int = 0
var _switched_ms: int = -1_000_000_000


static func shared() -> InputDevice:
	if _shared == null:
		_shared = InputDevice.new()
		var handheld: bool = DeviceProfile.shared().is_handheld()
		_shared.pad = handheld
		_shared.click_flips = handheld
	return _shared


## Feeds one event seen at `now_ms`; returns true when it switched the device.
func observe(event: InputEvent, now_ms: int) -> bool:
	var want: int = kind_of(event)
	if want < 0 or (want == 1) == pad:
		return false
	if now_ms - _switched_ms < HOLD_MS:
		return false
	pad = want == 1
	_switched_ms = now_ms
	switches += 1
	if pad and Input.get_connected_joypads().has(event.device):  # a scripted event has no pad
		family = PadGlyphs.family(
			Input.get_joy_info(event.device), Input.get_joy_name(event.device)
		)
	changed.emit(pad)
	return true


## 1 for a pad event, 0 for keys or the mouse, -1 for an event that says nothing (a released
## key, a resting stick, mouse motion on a handheld row or under MOTION_PX).
func kind_of(event: InputEvent) -> int:
	if event is InputEventKey:
		return 0 if (event as InputEventKey).pressed else -1
	if event is InputEventMouseButton:
		return 0 if (event as InputEventMouseButton).pressed else -1
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		return 0 if not click_flips and motion.relative.length() >= MOTION_PX else -1
	if event is InputEventJoypadButton:
		return 1 if (event as InputEventJoypadButton).pressed else -1
	if event is InputEventJoypadMotion:
		return 1 if absf((event as InputEventJoypadMotion).axis_value) >= deadzone else -1
	return -1
