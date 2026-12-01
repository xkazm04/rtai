class_name MotionPolicy
extends RefCounted
## Reduced motion (UX-05): the `reduced_motion` setting OR the `--reduced-motion` flag. Every view
## that stills a kick, a bob, a shake or a spin asks here, so the player's setting reaches every
## mode, not only the one that reads the flag (the test in test_motion_policy fails on any other
## flag read in boot, core or features).


static func reduced() -> bool:
	return LaunchArgs.has("--reduced-motion") or SettingsStore.shared().b(&"reduced_motion")
