extends GutTest
## The three hostile guns keep their sound ordering (n32 melee 01h): pistol light and short,
## rifle heavier, cannon heaviest. A later edit must not collapse them.


func test_pistol_rifle_cannon_stay_apart() -> void:
	var tables: AudioTables = AudioTables.shipped()
	var pistol: AudioCue = tables.cue(&"shot_cop_pistol")
	var rifle: AudioCue = tables.cue(&"shot_swat_rifle")
	var cannon: AudioCue = tables.cue(&"shot_gunner_cannon")
	assert_gt(pistol.pitch, rifle.pitch, "the pistol is the higher snap")
	assert_gt(rifle.pitch, cannon.pitch, "the rifle sits above the cannon")
	assert_lt(pistol.gain_db, rifle.gain_db, "the pistol is the quieter pop")
	assert_lt(rifle.gain_db, cannon.gain_db, "the cannon is the loudest")
	assert_gt(pistol.pitch * (1.0 - pistol.pitch_jitter), rifle.pitch * (1.0 + rifle.pitch_jitter))
	assert_gt(rifle.pitch * (1.0 - rifle.pitch_jitter), cannon.pitch * (1.0 + cannon.pitch_jitter))
