class_name SoundEar
extends RefCounted
## n45 (--sound-gaps-n45): one ear for all the audio of a scene. A window hears with one
## AudioListener2D, the last that made itself current. The stage's AudioService and the city's
## carry theirs with Rivet or the camera (the host); a boss has services of his own (BossMusic,
## KronkSound, ServoHorn) that nobody told where Rivet is: they measured from the corner of the
## map, so every blow of Kronk's was "too far" and the King's sounds played where no one hears.
## A service without a `listener_fn` (a guest) now asks here, and never keeps the window's ear.

## A cue asked for again and again while one thing goes on (the King's sliding tyres ask every
## tick): with less than SKID_GAP_TICKS between two asks it is the same skid, and sounds once. The
## file lasts 1.4 s, and he slides every other second: a new skid waits until SKID_REST_TICKS after
## the last one started, or the screech would lie under three quarters of his fight.
const SKID: StringName = &"tyre_screech"
const SKID_GAP_TICKS: int = 20
const SKID_REST_TICKS: int = 180
const LAST_ASK: StringName = &"sound_ear_last_skid"
const LAST_START: StringName = &"sound_ear_skid_start"

static var _host: WeakRef = null


## Each frame, before a service moves its listener: a host reads its own place and holds the
## window's ear, a guest takes the host's place.
static func follow(service: AudioService, ear: AudioListener2D) -> void:
	if not SoundGaps.on():
		return
	if not service.listener_fn.is_valid():
		service.listener_m = heard_from(service)
		return
	_host = weakref(service)
	var now: AudioListener2D = service.get_viewport().get_audio_listener_2d()
	var holder: AudioService = now.get_parent() as AudioService if now != null else null
	if now == null or (holder != null and not holder.listener_fn.is_valid()):
		ear.make_current()


## Where a guest hears from (m): the host of its window, or its own place when there is none.
static func heard_from(guest: AudioService) -> Vector2:
	var held: Object = _host.get_ref() if _host != null else null
	var host: AudioService = held as AudioService
	if host == null or not host.is_inside_tree() or not guest.is_inside_tree():
		return guest.listener_m
	return host.listener_m if host.get_viewport() == guest.get_viewport() else guest.listener_m


## True when a guest's skid is still the one it already sounded for.
static func same_skid(service: AudioService, id: StringName, tick: int) -> bool:
	if id != SKID or service.listener_fn.is_valid() or not SoundGaps.on():
		return false
	var last: int = service.get_meta(LAST_ASK, -SKID_GAP_TICKS)
	var start: int = service.get_meta(LAST_START, -SKID_REST_TICKS)
	service.set_meta(LAST_ASK, tick)
	if tick - last < SKID_GAP_TICKS or tick - start < SKID_REST_TICKS:
		return true
	service.set_meta(LAST_START, tick)
	return false
