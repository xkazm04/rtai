class_name PlayerGap
extends RefCounted
## A push, whoever gave it, can leave Rivet in a gap narrower than he is (a prop a metre off kerb).
## The guard of his walk (PlayerVault.guard_move) keeps his footing when a step would end inside
## something solid. In such a gap every step does, so it held his feet there for good. With the
## switch it lets go of a Rivet who already stands in one: he walks as the walls let him.

const FLAG: String = "--torque-pin-n45"


static func wedged(probe: VaultProbe, me: Fighter) -> bool:
	return LaunchArgs.on(FLAG) and not probe.clear_at(me.pos, me.radius_m)
