"""n35 types2 Y4: off vs on per entry from the waves batch results (one JSON per run).
python evidence/n35/types2/waves_table.py <dir> <entry> [<dir2>] -> one JSON line (also the runs, compact, to
<dir>/runs-<entry>.json). With <dir2> (the --bot-switch=on batch, its runs named "on"): "off" = <dir>'s on arm,
"on" = <dir2>'s, i.e. on vs on + switch."""
import json, os, statistics as st, sys

d, entry = sys.argv[1], sys.argv[2]
d2 = sys.argv[3] if len(sys.argv) > 3 else None
def load(arm, s):
    where, name = (d, arm) if not d2 else ((d, "on") if arm == "off" else (d2, "on"))
    p = os.path.join(where, f"{entry}-average-{name}-{s}.json")
    return json.load(open(p)) if os.path.exists(p) else None
def cleared(r, w):
    return w.get("seconds") is not None and not (r.get("death") and r["death"]["wave"] == w["n"])
out = {"entry": entry, "arms": {}}
runs = {}
for arm in ("off", "on"):
    rs = {s: load(arm, s) for s in range(1, 21)}
    rs = {s: r for s, r in rs.items() if r}
    runs[arm] = rs
    deaths = [r["death"]["wave"] for r in rs.values() if r.get("death") and r["death"]["by"] != "timeout"]
    late = [w for r in rs.values() for w in r["waves"] if 6 <= w["n"] <= 10 and cleared(r, w)]
    early = [w for r in rs.values() for w in r["waves"] if w["n"] <= 5 and cleared(r, w)]
    out["arms"][arm] = {
        "runs": len(rs), "deaths": len(deaths), "death_waves": sorted(deaths),
        "reached_10_alive": sum(1 for r in rs.values() if r["wave_reached"] >= 10 and not r.get("death")),
        "late_cleared": len(late),
        "late_mean_damage": round(st.mean([w["damage_taken"] for w in late]), 2) if late else None,
        "late_mean_clear_s": round(st.mean([w["seconds"] for w in late]), 2) if late else None,
        "early_cleared": len(early),
        "early_mean_damage": round(st.mean([w["damage_taken"] for w in early]), 2) if early else None,
    }
pairs = {"late": [], "early": []}
for s in range(1, 21):
    a, b = runs["off"].get(s), runs["on"].get(s)
    if not a or not b:
        continue
    for wa in a["waves"]:
        wb = next((x for x in b["waves"] if x["n"] == wa["n"]), None)
        if wb and cleared(a, wa) and cleared(b, wb):
            pairs["late" if wa["n"] >= 6 else "early"].append((s, wa["n"], wb["damage_taken"] - wa["damage_taken"], wb["seconds"] - wa["seconds"]))
for k, v in pairs.items():
    out["paired_" + k] = {"pairs": len(v), "mean_d_damage": round(st.mean([x[2] for x in v]), 2) if v else None,
                          "mean_d_seconds": round(st.mean([x[3] for x in v]), 2) if v else None}
fates = []
for s in range(1, 21):
    a, b = runs["off"].get(s), runs["on"].get(s)
    f = lambda r: (r["death"]["wave"] if r and r.get("death") else (">" + str(r["wave_reached"]) if r else "?"))
    fates.append([s, f(a), f(b)])
out["fates_off_on"] = fates
compact = {arm: {s: {"death": r.get("death"), "waves": [[w["n"], w.get("seconds"), w["damage_taken"], w.get("enemies")] for w in r["waves"]]} for s, r in rs.items()} for arm, rs in runs.items()}
json.dump(compact, open(os.path.join(d2 or d, f"runs-{entry}.json"), "w"))
print(json.dumps(out))
