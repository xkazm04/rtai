class_name WaveArgs
extends RefCounted
## Shared validation for wave-arena entries, each with its own supported flags.


static func invalid_flag(args: ArenaArgs, known: PackedStringArray) -> String:
	for flag: String in args.values:
		var s: String = args.text(flag)
		if not known.has(flag):
			return flag
		var valid: bool = true
		match flag:
			"--pick-view":
				valid = s.is_empty()
			"--seed":
				valid = s.is_valid_int() and s.to_int() >= 0 and s.to_int() <= RngRegistry.SEED_MASK
			"--waves", "--wave-timeout":
				valid = s.is_valid_int() and s.to_int() >= 1
			"--bot":
				valid = s in ["novice", "average", "expert"]
			"--pick":
				valid = s in ["random", "greedy"]
			"--controls":
				valid = s in ["legacy", "wheel"]
			"--foe-fire":
				valid = s in ["hot", "calm"]
			"--foe-moves":
				valid = s in ["legacy", "split"]
			"--foe-press", "--foe-wall", "--foe-flank":
				valid = s in ["off", "on", "hold", "cover"]
			"--gore":
				valid = s in ["full", "reduced"]
			"--kill-feed", "--melee-sweep", "--baton-arc", "--kerf-ring":
				valid = s in ["", "on", "off"]
			"--result":
				valid = s.is_absolute_path()
		if not valid:
			return "%s=%s" % [flag, s]
	return ""
