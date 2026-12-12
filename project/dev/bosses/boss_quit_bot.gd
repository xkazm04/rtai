class_name BossQuitBot
extends InputSource
## n38 core (dev): `--quit-on-down=<ticks>` ends a `--bot=boss` run that many ticks after the boss
## is defeated, instead of playing on to `--quit-after` (a won King fight is ~3500 ticks of an
## 18000-tick run: the measuring nights spent four fifths of their time on an empty floor). The
## telemetry is written at quit as at --quit-after (ArenaGame._notification). It only reads the
## sim and quits the tree; the input is the wrapped bot's, so a run replays as before.

const FLAG: String = "--quit-on-down"

var base: InputSource
var boss: BossBot
var after: int = 0
var _quitting: bool = false


## `src` itself without the flag, else wrapped (`bot` is the BossBot inside it that finds the hook).
static func wrap(src: InputSource, bot: BossBot, args: ArenaArgs) -> InputSource:
	if not args.has(FLAG):
		return src
	var q: BossQuitBot = BossQuitBot.new()
	q.base = src
	q.boss = bot
	q.after = maxi(int(args.number(FLAG, 120.0)), 0)
	return q


func sample(tick: int) -> TickInput:
	var inp: TickInput = base.sample(tick)
	var hook: BossHook = boss.hook
	if _quitting or hook == null or hook.defeated_tick < 0 or tick < hook.defeated_tick + after:
		return inp
	_quitting = true
	Log.info("boss", "quit on down: boss down at %d, quitting at %d" % [hook.defeated_tick, tick])
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.quit.call_deferred(0)
	return inp
