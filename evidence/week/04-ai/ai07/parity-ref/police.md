# Police runs (base)

Method: `node tools/police/police_run.mjs --out=C:/Users/kazda/kiro/gtai-wt/wk-04-ai/evidence/week/04-ai/ai07/parity-ref --heat=1 --seeds=1-2 --backend=ref` (res://dev/sim/police_run.tscn, sandbox city, heat forced at A on tick 180, then Rivet on a scripted route away from A: foot 6.75 m/s on the sidewalks, car 12 m/s in the lane). Shares are of the ticks after the raise; nearest cop = nearest live foot cop.

| mode | heat | runs | seen % | police car within 15 m % | nearest cop p10 / p50 m (median of runs) | rounds fired | through Rivet (%) | peds killed (heat > 0) | crews out | bail-outs | roadblock runs, tick p50 | to heat 0 runs, ticks p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| foot | 1 | 2 | 5.1 | 13 | 11.88 / 29.48 | 13 | 2 (15.4) | 4 | 0 | 0 | 0, - | 2, 1499 |
