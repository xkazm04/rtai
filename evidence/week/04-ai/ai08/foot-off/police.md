# Police runs (base)

Method: `node tools/police/police_run.mjs --out=C:/Users/kazda/kiro/gtai-wt/wk-04-ai/evidence/week/04-ai/ai08/foot-off --mode=foot --heat=1-3 --seeds=1-10` (res://dev/sim/police_run.tscn, sandbox city, heat forced at A on tick 180, then Rivet on a scripted route away from A: foot 6.75 m/s on the sidewalks, car 12 m/s in the lane). Shares are of the ticks after the raise; nearest cop = nearest live foot cop.

| mode | heat | runs | seen % | police car within 15 m % | nearest cop p10 / p50 m (median of runs) | rounds fired | told % | stopped at Rivet | through Rivet (%) | peds killed (heat > 0) | crews out | bail-outs | roadblock runs, tick p50 | to heat 0 runs, ticks p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| foot | 1 | 10 | 7 | 8.5 | 11.88 / 27.29 | 84 | 0 | 0 | 30 (35.7) | 18 | 0 | 0 | 0, - | 10, 1500 |
| foot | 2 | 10 | 9.4 | 7.1 | 9.63 / 27.57 | 110 | 0 | 0 | 35 (31.8) | 36 | 40 | 9 | 0, - | 7, 3000 |
| foot | 3 | 10 | 8.5 | 8.2 | 9.36 / 34.76 | 146 | 0 | 0 | 51 (34.9) | 50 | 120 | 21 | 8, 748 | 1, 4500 |
