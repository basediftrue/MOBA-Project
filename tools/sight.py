"""Bake art/sight.bin: one byte per 64-unit cell, 1 where a tree blocks sight.

Warcraft 3 trees block line of sight. Units can see a tree but not past it.
The grid matches art/walk.bin: 384 x 384 cells starting at (-14336, -12288).
Run from the project folder with Python 3.10+: python tools/sight.py
"""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
N = 384
TREES = ['LTlt', 'ATtr', 'VTlt', 'LTrc', 'LTw2']   # The types forge.py draws as trees.
layout = json.loads((root / 'tools/valley.json').read_text())
walk = (root / 'art/walk.bin').read_bytes()   # Never block sight on ground a unit can stand on.
cells = bytearray(N * N)
for x, z, s, kind in layout['trees']:
    if kind not in TREES:
        continue
    reach = 64 * s
    cx, cy = (x + 14336) / 64, (z + 12288) / 64
    for gy in range(int(cy) - 2, int(cy) + 3):
        for gx in range(int(cx) - 2, int(cx) + 3):
            if 0 <= gx < N and 0 <= gy < N:
                dx, dy = (gx + 0.5 - cx) * 64, (gy + 0.5 - cy) * 64
                if dx * dx + dy * dy <= reach * reach and not walk[gy * N + gx]:
                    cells[gy * N + gx] = 1
(root / 'art/sight.bin').write_bytes(bytes(cells))
print(sum(cells), 'blocking cells')
