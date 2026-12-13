extends Node
## n39 impact (dev only): what the impact layer's draw costs. Draws two sets of live bursts at
## every age of their first 20 ticks, FRAMES times each, on a canvas item in the tree, and prints
## the mean and the worst microseconds per frame of the draw calls (the CPU side: the commands a
## frame hands the renderer). `node tools/dev/run.mjs impact_cost`.

const FRAMES: int = 240
const PX: float = 48.0

var _host: Node2D = Node2D.new()
var _bursts: Array[ClashBurst] = []
var _frame: int = 0
var _sum: int = 0
var _worst: int = 0
var _case: int = 0
var _table: ImpactTable


func _ready() -> void:
	_table = ImpactTable.shipped()
	add_child(_host)
	@warning_ignore("return_value_discarded")
	_host.draw.connect(_draw_all)
	_fill(0)


## Case 0: every slot the heaviest row (cannot happen: a counter-strike is one at a time).
## Case 1: a gatling on a crowd of robots: light sprays, a few plain and heavy, two kills.
func _fill(which: int) -> void:
	_bursts.clear()
	var street: Array[StringName] = [
		HitSpray.LIGHT,
		HitSpray.LIGHT,
		HitSpray.LIGHT,
		HitSpray.LIGHT,
		HitSpray.LIGHT,
		HitSpray.LIGHT,
		HitSpray.PLAIN,
		HitSpray.PLAIN,
		HitSpray.HEAVY,
		HitSpray.HEAVY,
		HitSpray.KILL,
		HitSpray.KILL,
	]
	var count: int = ImpactFx.KEEP if which == 0 else street.size()
	for n: int in count:
		var id: StringName = ClashWatch.RIPOSTE if which == 0 else street[n]
		var at: Vector2 = Vector2(4.0 + n % 7, 4.0 + n / 7)
		_bursts.append(ClashBurst.make(_table.rows[id], at, Vector2.from_angle(n * 0.7), n % 6))


func _process(_delta: float) -> void:
	_frame += 1
	_host.queue_redraw()
	if _frame <= FRAMES:
		return
	var line: String = "impact cost: %s, %d live bursts: mean %.1f us, worst %d us a frame"
	var label: String = "every slot a counter-strike" if _case == 0 else "gatling on a robot crowd"
	printerr(line % [label, _bursts.size(), float(_sum) / float(FRAMES), _worst])
	if _case == 1:
		get_tree().quit()
		return
	_case = 1
	_frame = 0
	_sum = 0
	_worst = 0
	_fill(1)


func _draw_all() -> void:
	var t0: int = Time.get_ticks_usec()
	for b: ClashBurst in _bursts:
		ClashArt.draw(_host, b, PX, _frame % 20)
		ClashArt.chips(_host, b, PX, _frame % 20 - b.tick)
	var took: int = Time.get_ticks_usec() - t0
	_sum += took
	_worst = maxi(_worst, took)
