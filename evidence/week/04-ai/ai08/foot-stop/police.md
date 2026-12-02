# Police runs (base)

Method: `node tools/police/police_run.mjs --out=C:/Users/kazda/kiro/gtai-wt/wk-04-ai/evidence/week/04-ai/ai08/foot-stop --mode=foot --heat=1-3 --seeds=1-10 -- --cop-fire=stop` (res://dev/sim/police_run.tscn, sandbox city, heat forced at A on tick 180, then Rivet on a scripted route away from A: foot 6.75 m/s on the sidewalks, car 12 m/s in the lane). Shares are of the ticks after the raise; nearest cop = nearest live foot cop.

| mode | heat | runs | seen % | police car within 15 m % | nearest cop p10 / p50 m (median of runs) | rounds fired | told % | stopped at Rivet | through Rivet (%) | peds killed (heat > 0) | crews out | bail-outs | roadblock runs, tick p50 | to heat 0 runs, ticks p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| foot | 1 | 10 | 9.2 | 7.8 | 10.75 / 24.11 | 70 | 104.3 | 12 | 1 (1.4) | 19 | 0 | 0 | 0, - | 10, 1500 |
| foot | 2 | 10 | 7.9 | 8.4 | 9.83 / 28.3 | 100 | 105 | 14 | 0 (0) | 36 | 40 | 8 | 0, - | 7, 3000 |
| foot | 3 | 10 | 8.8 | 8.8 | 8.86 / 32.78 | 126 | 104 | 17 | 10 (7.9) | 38 | 120 | 20 | 8, 748 | 2, 1500 |
