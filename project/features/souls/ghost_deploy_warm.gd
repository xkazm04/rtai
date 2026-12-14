class_name GhostDeployWarm
extends Node
## n40 souls (--souls-n40): warms the souls' deploy body while the fight opens, so the first soul
## press costs nothing extra (it cost one frame of 52-62 ms in every street fight: the rig built
## and its sheets loaded on its first step inside the deploy view's _process). One soul a frame
## shows its strike once on a puppet at a trace of alpha (GhostDeployBody.warm); then the body
## is put away.

## The deploy view whose body this warms (its stage is the fight's).
var host: GhostDeployView
var body: GhostDeployBody
var _frame: int = 0


## d40 frames: the rig cache and this warm run by default with the kill warm (ImpactN40.warm:
## load and build timing only); an explicit `--souls-n40=off` or a forced SoulsN40 is the before.
static func on() -> bool:
	if SoulsN40.forced >= 0 or LaunchArgs.has(SoulsN40.FLAG):
		return SoulsN40.on()
	return SoulsN40.on() or ImpactN40.warm()


func _ready() -> void:
	process_priority = host.process_priority + 1  # after the view, which puts an idle body away


func _process(_delta: float) -> void:
	var ghost: GhostDeploy = host.stage.pilot.ghosts.deploy
	if ghost.phase == GhostDeploy.Phase.ACTIVE:
		queue_free()  # a deploy already owns the body
		return
	var all: Array[StringName] = forms(host.stage.pilot.ghosts.forms)
	if _frame < all.size():
		warm(all[_frame])
		_frame += 1
		return
	@warning_ignore("return_value_discarded")
	body.cache.show(body.cache.current)  # only the last rig stays in the capture
	body.visible = false
	body.source.render_target_update_mode = SubViewport.UPDATE_DISABLED
	queue_free()


## One soul's strike shown once through the body's real path on a puppet deploy, at a trace of
## alpha: its rig is built and kept, its sheets load on the first step (40 ms for Tonnage,
## measured) and its materials draw, so no first press pays for it.
func warm(form: StringName) -> void:
	var ghosts: GhostPilot = host.stage.pilot.ghosts
	var row: GhostAttacks.DeployRow = ghosts.deploy.strike.attacks.deploy.get(form)
	if row == null:
		return
	var tick: int = host.stage.tick
	var puppet: GhostDeploy = GhostDeploy.new(ghosts.deploy.strike.attacks, ghosts.hauler.form)
	puppet.phase = GhostDeploy.Phase.ACTIVE
	puppet.form = form
	puppet.spot = host.stage.arena.rivet.pos
	puppet.origin = puppet.spot
	puppet.ticks_left = row.life_ticks
	puppet.start_tick = tick - row.charge_ticks
	puppet.strike.release_tick = tick
	puppet.strike.release_form = form
	body.show_strike(puppet, row.charge_ticks, 1)
	body.self_modulate.a = 0.01


## The souls a deploy can show (every form row; ownership changes during a run).
static func forms(table_forms: GhostForms) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in GhostAttacks.GHOSTS:
		if table_forms.table.form(id) != null:
			out.append(id)
	return out
