import json, sys, math
from pathlib import Path
from collections import defaultdict
root = Path(__file__).parent
def wilson(k, n, z=1.96):
    if n == 0: return (0, 0)
    p = k / n; d = 1 + z*z/n; c = p + z*z/(2*n); h = z*math.sqrt(p*(1-p)/n + z*z/(4*n*n))
    return ((c-h)/d, (c+h)/d)
for roster in sys.argv[1:]:
    right = defaultdict(lambda: defaultdict(int)); n = defaultdict(int); swaps = defaultdict(lambda: defaultdict(int))
    for f in sorted((root/'answers').glob(f'{roster}_j*.json')):
        j = f.stem.split('_')[1]; model = f.stem.split('_')[2]
        key = {e['img']: e['kind'] for e in json.load(open(root/roster/j/'key.json'))}
        ans = json.load(open(f))
        for img, kind in key.items():
            n[kind] += 1
            if ans.get(img) == kind: right[kind][model] += 1
            else: swaps[kind][ans.get(img)] += 1
    print(f'## {roster}: {len(list((root/"answers").glob(roster+"_j*.json")))} judges')
    print('| kind | sonnet | opus | all | Wilson 95 % | named as instead |')
    print('|---|---|---|---|---|---|')
    for kind in sorted(n, key=lambda k: -sum(right[k].values())):
        k = sum(right[kind].values()); lo, hi = wilson(k, n[kind])
        sw = ', '.join(f'{a} {c}' for a, c in sorted(swaps[kind].items(), key=lambda x: -x[1]))
        print(f"| {kind} | {right[kind]['sonnet']} | {right[kind]['opus']} | {k}/{n[kind]} | {lo:.2f}-{hi:.2f} | {sw} |")
