extends GutTest
## n45: a line of every beat of a fight is kept in the ring but not written (a written line is
## flushed to disk in the middle of a frame); the engine's --verbose writes them.


func test_a_beat_is_kept_but_not_written() -> void:
	var want: int = Log.Level.DEBUG if OS.is_stdout_verbose() else Log.Level.INFO
	assert_eq(int(Log.min_level), want)
	Log.debug("rivet", "beat TEST at 1")
	assert_eq(Log.recent()[-1], "[DEBUG] rivet: beat TEST at 1")
