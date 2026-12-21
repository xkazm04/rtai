class_name GauntletWavesState
extends RefCounted
## What of a waves run goes into the replay hash: the offer on the table, the waves in play, the
## cards held and the scrap. Two runs that differ only in a pick diverge at once, not when the
## card's effect first shows.


static func write(
	out: StreamPeerBuffer,
	waves: GauntletWaves,
	run: GauntletRun,
	live: Array[GauntletLiveWave],
	next_wave_tick: int
) -> void:
	out.put_8(int(waves.done))
	out.put_8(int(run.alive))
	out.put_32(run.wave)
	out.put_64(next_wave_tick)
	out.put_32(waves.owed_total)
	out.put_32(waves.owed_index)
	_ids(out, waves.pending)
	out.put_32(live.size())
	for wave: GauntletLiveWave in live:
		out.put_64(wave.start_tick)
		_ids(out, wave.kinds())
		out.put_32(wave.remaining())
	out.put_32(run.picks.size())
	if not run.picks.is_empty():
		var taken: StringName = run.picks[-1]["taken"]
		out.put_utf8_string(String(taken))
	out.put_32(waves.spend.rerolls)
	out.put_32(waves.spend.tokens)
	out.put_8(int(waves.spend.extra))
	out.put_32(run.purse.left() if run.purse != null else -1)


static func _ids(out: StreamPeerBuffer, ids: Array[StringName]) -> void:
	out.put_32(ids.size())
	for id: StringName in ids:
		out.put_utf8_string(String(id))
