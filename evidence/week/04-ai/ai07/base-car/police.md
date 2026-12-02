# Police runs (base)

Method: `node tools/police/police_run.mjs --out=C:/Users/kazda/kiro/gtai-wt/wk-04-ai/evidence/week/04-ai/ai07/base-car --mode=car --heat=2-3 --seeds=1-10` (res://dev/sim/police_run.tscn, sandbox city, heat forced at A on tick 180, then Rivet on a scripted route away from A: foot 6.75 m/s on the sidewalks, car 12 m/s in the lane). Shares are of the ticks after the raise; nearest cop = nearest live foot cop.

| mode | heat | runs | seen % | police car within 15 m % | nearest cop p10 / p50 m (median of runs) | rounds fired | through Rivet (%) | peds killed (heat > 0) | crews out | bail-outs | roadblock runs, tick p50 | to heat 0 runs, ticks p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| car | 2 | 10 | 7.6 | 6.8 | 10.16 / 26.06 | 110 | 9 (8.2) | 19 | 38 | 3 | 0, - | 4, 1500 |
| car | 3 | 10 | 7.6 | 7 | 9.78 / 27.98 | 122 | 13 (10.7) | 34 | 108 | 22 | 10, 300 | 1, 4500 |
