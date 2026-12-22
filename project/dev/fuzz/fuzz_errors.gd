class_name FuzzErrors
extends Logger
## Script and engine errors since the last drain, by file and line: GDScript has no exceptions, so
## a crash inside a tick only shows here.

var _mutex: Mutex = Mutex.new()
var _seen: Array[Array] = []


# DEVIATION GDS-03: Logger._log_error is an engine virtual with 8 fixed parameters.
# gdlint: disable=function-arguments-number
func _log_error(
	function: String,
	file: String,
	line: int,
	code: String,
	rationale: String,
	_editor_notify: bool,
	error_type: int,
	backtraces: Array[ScriptBacktrace],
) -> void:
	if error_type == ERROR_TYPE_WARNING:
		return
	var at: String = "%s:%d" % [file.get_file(), line]
	for trace: ScriptBacktrace in backtraces:
		if trace.get_frame_count() > 0:
			at = "%s:%d" % [trace.get_frame_file(0).get_file(), trace.get_frame_line(0)]
			break
	var text: String = rationale if rationale != "" else code
	_mutex.lock()
	_seen.append([at, "%s in %s (%s:%d)" % [text, function, file, line]])
	_mutex.unlock()


# gdlint: enable=function-arguments-number


## [where, text] of every error since the last call.
func drain() -> Array[Array]:
	_mutex.lock()
	var out: Array[Array] = _seen
	_seen = []
	_mutex.unlock()
	return out
