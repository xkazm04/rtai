"""n36 soften S3: the waves batch per entry and arm (copy of evidence/n35/types2/waves_table.py with named arms).
python evidence/n36/soften/waves_table.py <dir> <entry> off,n35,n36 -> one JSON object (stdout) and
<dir>/runs-<entry>.json (every run, compact). Paired rows compare each arm with the first and the last with the
one before it; a wave counts when it was cleared in both runs of the pair."""
import json, os, statistics as st, sys

d, entry, arms = sys.argv[1], sys.argv[2], sys.argv[3].split(",")
SEEDS = range(1, 21)


def load(arm, s):
    p = os.path.join(d, f"{entry}-average-{arm}-{s}.json")
    return json.load(open(p)) if os.path.exists(p) else None


def cleared(r, w):
    return w.get("seconds") is not None and not (r.get("death") and r["death"]["wave"] == w["n"])


def mean(xs):
    return round(st.mean(xs), 2) if xs else None


runs = {arm: {s: r for s in SEEDS if (r := load(arm, s))} for arm in arms}
out = {"entry": entry, "arms": {}, "paired": {}}
for arm, rs in runs.items():
    deaths = [r["death"]["wave"] for r in rs.values() if r.get("death") and r["death"]["by"] != "timeout"]
    late = [w for r in rs.values() for w in r["waves"] if 6 <= w["n"] <= 10 and cleared(r, w)]
    early = [w for r in rs.values() for w in r["waves"] if w["n"] <= 5 and cleared(r, w)]
    out["arms"][arm] = {
        "runs": len(rs), "deaths": len(deaths), "death_waves": sorted(deaths),
        "reached_10_alive": sum(1 for r in rs.values() if r["wave_reached"] >= 10 and not r.get("death")),
        "seeds_clearing_a_late_wave": sum(1 for r in rs.values() if any(6 <= w["n"] <= 10 and cleared(r, w) for w in r["waves"])),
        "late_cleared": len(late), "late_mean_damage": mean([w["damage_taken"] for w in late]),
        "late_mean_clear_s": mean([w["seconds"] for w in late]),
        "early_cleared": len(early), "early_mean_damage": mean([w["damage_taken"] for w in early]),
    }


def paired(a, b):
    res = {"late": [], "early": []}
    for s in SEEDS:
        ra, rb = runs[a].get(s), runs[b].get(s)
        if not ra or not rb:
            continue
        for wa in ra["waves"]:
            wb = next((x for x in rb["waves"] if x["n"] == wa["n"]), None)
            if wb and cleared(ra, wa) and cleared(rb, wb):
                res["late" if wa["n"] >= 6 else "early"].append((wb["damage_taken"] - wa["damage_taken"], wb["seconds"] - wa["seconds"]))
    return {k: {"pairs": len(v), "mean_d_damage": mean([x[0] for x in v]), "mean_d_seconds": mean([x[1] for x in v])} for k, v in res.items()}


for b in arms[1:]:
    out["paired"][f"{arms[0]}->{b}"] = paired(arms[0], b)
if len(arms) > 2:
    out["paired"][f"{arms[-2]}->{arms[-1]}"] = paired(arms[-2], arms[-1])


def fate(r):
    return r["death"]["wave"] if r and r.get("death") else (">" + str(r["wave_reached"]) if r else "?")


out["fates"] = [[s] + [fate(runs[a].get(s)) for a in arms] for s in SEEDS]
compact = {arm: {s: {"death": r.get("death"), "waves": [[w["n"], w.get("seconds"), w["damage_taken"], w.get("enemies")] for w in r["waves"]]}
                 for s, r in rs.items()} for arm, rs in runs.items()}
json.dump(compact, open(os.path.join(d, f"runs-{entry}.json"), "w"))
print(json.dumps(out))
