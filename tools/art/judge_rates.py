"""Per-kind named-rate over many blind judges, with a Wilson 95 % interval. Run: python -I.

  judge_rates.py <pack dir>[=label] ... [--prefix=answers_n] [--md]
  judge_rates.py --merge=<out dir> --key=<canonical key.json> <pack dir> ... [--prefix=answers_n]
  judge_rates.py --selftest

--merge maps every judge of every pack (each pack its own shuffle) onto the canonical key's image
names, through the kind each image truly shows, and writes <out>/key.json + <out>/<prefix><pack>_<judge>.json:
the register reads one key, and a judge per shuffle takes the sheet-order effect out of the rate.

A pack holds key.json ([{img|clip, kind}]) and <prefix>*.json answers ({img: kind} or [{clip, kind}]).
A judge names a kind when it gives that kind on at least one of the kind's images/clips (the register's
judgesNaming rule). Two thirds of the judges is the register's bar (JUDGE_BAR 2 of 3).
"""
import json, math, sys
from pathlib import Path


def wilson(k, n, z=1.96):
    if n == 0:
        return 0.0, 1.0
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return max(0.0, c - h), min(1.0, c + h)


def said_map(answers):
    if isinstance(answers, list):
        return {a.get("clip", a.get("img")): a["kind"] for a in answers}
    return {k: (v["kind"] if isinstance(v, dict) else v) for k, v in answers.items()}


def rates(pack, prefix):
    pack = Path(pack)
    key = json.loads(pack.joinpath("key.json").read_text(encoding="utf-8-sig"))
    files = sorted(pack.glob(prefix + "*.json"))
    judges = [said_map(json.loads(f.read_text(encoding="utf-8-sig"))) for f in files]
    kinds = {}
    for row in key:
        kinds.setdefault(row["kind"], []).append(row.get("img", row.get("clip")))
    out = {}
    for kind, items in kinds.items():
        k = sum(any(j.get(i) == kind for i in items) for j in judges)
        out[kind] = (k, len(judges))
    return out, [f.name for f in files]


def table(packs, prefix):
    cols = [(label, rates(p, prefix)[0]) for p, label in packs]
    kinds = sorted({k for _, r in cols for k in r})
    lines = ["| kind | " + " | ".join(label for label, _ in cols) + " |", "|---|" + "---|" * len(cols)]
    for kind in kinds:
        cells = []
        for _, r in cols:
            if kind not in r:
                cells.append("-")
                continue
            k, n = r[kind]
            lo, hi = wilson(k, n)
            mark = "pass" if 3 * k >= 2 * n else "fail"
            cells.append("%d/%d (%.2f-%.2f) %s" % (k, n, lo, hi, mark))
        lines.append("| %s | %s |" % (kind, " | ".join(cells)))
    return "\n".join(lines)


def item(row):
    return row.get("img", row.get("clip"))


def identity(row):
    """What an image or clip truly shows: the kind (one image per kind), or for a dot clip the subject
    window itself (kind, seed, uid, t0), since a kind has two clips."""
    return (row["kind"], row.get("seed"), row.get("uid"), row.get("t0")) if "uid" in row else row["kind"]


def merge(out, key_path, packs, prefix):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    canon = json.loads(Path(key_path).read_text(encoding="utf-8-sig"))
    img_of = {identity(row): item(row) for row in canon}
    out.joinpath("key.json").write_text(json.dumps(canon, indent=1) + "\n")
    n = 0
    for pack in packs:
        pack = Path(pack)
        truth = {item(r): identity(r) for r in json.loads(pack.joinpath("key.json").read_text(encoding="utf-8-sig"))}
        for f in sorted(pack.glob(prefix + "*.json")):
            said = said_map(json.loads(f.read_text(encoding="utf-8-sig")))
            moved = {img_of[truth[img]]: kind for img, kind in said.items() if img in truth}
            name = "%s%s_%s.json" % (prefix, pack.name, f.stem[len(prefix):])
            out.joinpath(name).write_text(json.dumps(dict(sorted(moved.items())), indent=1) + "\n")
            n += 1
    return n


def selftest():
    lo, hi = wilson(4, 6)
    assert (round(lo, 3), round(hi, 3)) == (0.3, 0.903), (lo, hi)
    assert wilson(0, 6)[0] == 0.0 and round(wilson(0, 6)[1], 3) == 0.39
    assert round(wilson(6, 6)[1], 6) == 1.0 and round(wilson(6, 6)[0], 3) == 0.61
    assert said_map([{"clip": "c1", "kind": "a"}]) == {"c1": "a"}
    assert said_map({"s01": {"kind": "a", "conf": 1}}) == {"s01": "a"}
    import tempfile
    with tempfile.TemporaryDirectory() as t:
        t = Path(t)
        for name, order in (("a", ["x", "y"]), ("b", ["y", "x"])):
            (t / name).mkdir()
            (t / name / "key.json").write_text(json.dumps([{"img": "s%02d" % (i + 1), "kind": k} for i, k in enumerate(order)]))
        (t / "a" / "answers_n1.json").write_text(json.dumps({"s01": "x", "s02": "x"}))
        (t / "b" / "answers_n1.json").write_text(json.dumps({"s01": "y", "s02": "y"}))
        assert merge(t / "m", t / "a" / "key.json", [t / "a", t / "b"], "answers_n") == 2
        assert json.loads((t / "m" / "answers_nb_1.json").read_text()) == {"s01": "y", "s02": "y"}
        got, _ = rates(t / "m", "answers_n")
        assert got == {"x": (1, 2), "y": (1, 2)}, got
        clips = [{"clip": "clip_01", "kind": "x", "seed": 1, "uid": 5, "t0": 0}, {"clip": "clip_02", "kind": "x", "seed": 2, "uid": 6, "t0": 6}]
        for name, order in (("c", clips), ("d", clips[::-1])):
            (t / name).mkdir()
            rows = [dict(r, clip="clip_%02d" % (i + 1)) for i, r in enumerate(order)]
            (t / name / "key.json").write_text(json.dumps(rows))
            (t / name / "answers_1.json").write_text(json.dumps([{"clip": "clip_01", "kind": "x"}, {"clip": "clip_02", "kind": "y"}]))
        merge(t / "n", t / "c" / "key.json", [t / "c", t / "d"], "answers_")
        assert json.loads((t / "n" / "answers_d_1.json").read_text()) == {"clip_01": "y", "clip_02": "x"}
    print("selftest ok")
    return 0


def main(argv):
    if "--selftest" in argv:
        return selftest()
    prefix = next((a.split("=", 1)[1] for a in argv if a.startswith("--prefix=")), "answers_n")
    opt = dict(a[2:].split("=", 1) for a in argv if a.startswith("--") and "=" in a)
    if "merge" in opt:
        dirs = [a for a in argv if not a.startswith("--")]
        print("merged %d judges into %s" % (merge(opt["merge"], opt["key"], dirs, prefix), opt["merge"]))
        return 0
    packs = []
    for a in argv:
        if a.startswith("--"):
            continue
        p, _, label = a.partition("=")
        packs.append((p, label or Path(p).name))
    print(table(packs, prefix))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
