"""Write the p70 patrol sole dots for cast_sn_film.mjs: python tools/art/cast_sn_soles.py OUT.json."""
import json
import sys
from pathlib import Path

from cast_patrol_soles import VIEW, measure

sheet = VIEW / 'p70/cop_patrol_planted8_armed_walk.png'
grid = measure(sheet, 'walk', 70)
columns = {f'70c{c}': [sole.tolist() for sole, _ in grid[c]] for c in (0, 1, 3, 4)}
Path(sys.argv[1]).write_text(json.dumps({sheet.name: columns}), encoding='utf-8')
