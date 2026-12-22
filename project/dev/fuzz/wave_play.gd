class_name WavePlay
extends RefCounted
## An open WaveCase: the session, its run and its waves.

var run: GauntletRun = GauntletRun.new()
var session: GauntletSession
var waves: GauntletWaves
## Nodes this run made for itself (its event bus, its data store), freed with it.
var owned: Array[Node] = []


func step() -> void:
	session.step()


func over() -> bool:
	return waves.done


func loop() -> SimLoop:
	return session.world.loop()


## Re-runs `log` on this fresh world and compares; "" when every checkpoint, event and the final
## hash agree and every recorded decision was accepted.
func verify(log: ReplayLog) -> String:
	var reason: String = log.first_divergence(loop().replay(log))
	return loop().choices.refused if loop().choices.refused != "" else reason


func close() -> void:
	RunMeta.close(run, &"fuzz", false)
	session.close()
	for node: Node in owned:
		node.free()
	owned.clear()
