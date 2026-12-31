extends Node2D
## n45 paper-see (dev, windowed): the four looks of the WANTED paper side by side at their real
## size, on the dark road (above) and the cream pavement (below), with an officer's dark body
## under each. From left: hunted, somebody under it, getting away, both at once.
## Usage: node tools/film/take.mjs res://dev/paper_true/paper_sheet.tscn --out=<mp4> --frames=2

const ROAD: Color = Color("#3A353B")
const PAVEMENT: Color = Color("#C9B89C")
const BODY: Color = Color("#26334A")
const STEP: Vector2 = Vector2(310.0, 360.0)
const AT: Vector2 = Vector2(40.0, 90.0)


func _ready() -> void:
	for k: int in 8:
		@warning_ignore("integer_division")
		var cell: Vector2 = Vector2(k % 4, k / 4)
		var place: Node2D = Node2D.new()
		place.position = AT + cell * STEP
		add_child(place)
		place.add_child(_paper(k % 2 == 1, k % 4 >= 2))


static func _paper(under: bool, away: bool) -> HudWanted:
	var w: HudWanted = HudWanted.new()
	w.level = 2
	w.level_of = func() -> int: return 2
	w.presence = 1.0
	w.grey = 1.0 if away else 0.0
	w.see.alpha = HudSee.SEE_A if under else 1.0
	return w


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 360.0), ROAD)
	draw_rect(Rect2(0.0, 360.0, 1280.0, 360.0), PAVEMENT)
	for k: int in 8:
		@warning_ignore("integer_division")
		var c: Vector2 = AT + Vector2(k % 4, k / 4) * STEP + HudWanted.box(3).get_center()
		draw_rect(Rect2(c + Vector2(-4.0, -40.0), Vector2(26.0, 64.0)), BODY)
