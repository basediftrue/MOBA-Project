"""Close forest gaps and bake art/sight.bin.

Warcraft 3 trees block movement and line of sight. Units can see a tree but
not past it. The original map's tree lines are one 64-unit cell thick and
have small breaks, so this tool makes forests solid in two passes:

1. Thicket. A walkable run of one or two cells between a tree and another
   wall, a corner-to-corner break in a diagonal tree line, and a small
   walkable pocket enclosed by trees all become forest. New trees are stored
   in tools/valley.json under "fill" (forge.py draws them) and the cells are
   closed in art/walk.bin. A fill is undone if it would cut off any part of
   the map that was reachable before or any neutral camp spot, so paths and
   jungle clearings keep their shape. Wider paths (three cells, 192 units,
   or more) are never touched.
2. Sight. Cells covered by a tree canopy, closed gaps, and small unwalkable
   holes inside a forest block sight.

The grid matches art/walk.bin: 384 x 384 cells starting at (-14336, -12288).
Running it again changes nothing once the gaps are closed.
Run from the project folder with Python 3.10+: python tools/sight.py
Then run tools/forge.py and tools/chart.py to redraw the map.
"""
import json
import re
from collections import deque
from pathlib import Path

root = Path(__file__).resolve().parents[1]
N = 384
TREES = ['LTlt', 'ATtr', 'VTlt', 'LTrc', 'LTw2']   # The types forge.py draws as trees.
layout_path = root / 'tools/valley.json'
layout = json.loads(layout_path.read_text())
layout.setdefault('fill', [])
walk = bytearray((root / 'art/walk.bin').read_bytes())


def cell_of(x, z):
    return int((x + 14336) // 64), int((z + 12288) // 64)


def trees():
    return [t for t in layout['trees'] + layout['fill'] if t[3] in TREES]


def tree_cells(radius):
    """Unwalkable cells within radius * scale of a tree center."""
    cells = bytearray(N * N)
    for x, z, s, kind in trees():
        reach = radius * s
        cx, cy = (x + 14336) / 64, (z + 12288) / 64
        for gy in range(int(cy) - 3, int(cy) + 4):
            for gx in range(int(cx) - 3, int(cx) + 4):
                if 0 <= gx < N and 0 <= gy < N and not walk[gy * N + gx]:
                    dx, dy = (gx + 0.5 - cx) * 64, (gy + 0.5 - cy) * 64
                    if dx * dx + dy * dy <= reach * reach:
                        cells[gy * N + gx] = 1
    return cells


def components(open_cells):
    label = [-1] * (N * N)
    sizes = []
    for start in range(N * N):
        if open_cells[start] and label[start] < 0:
            label[start] = len(sizes)
            queue = deque([start])
            size = 0
            while queue:
                c = queue.popleft()
                size += 1
                x, y = c % N, c // N
                for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= a < N and 0 <= b < N and open_cells[b * N + a] and label[b * N + a] < 0:
                        label[b * N + a] = len(sizes)
                        queue.append(b * N + a)
            sizes.append(size)
    return label, sizes


# Neutral camp spots must stay open and reachable.
rules = (root / 'scripts/rules.gd').read_text()
camp_block = rules[rules.index('const CAMP_SPOTS'):]
camp_block = camp_block[:camp_block.index('\n]') + 2]
camps = set()
for x, z in re.findall(r'\[\d+,(-?[\d.]+),(-?[\d.]+),', camp_block):
    cx, cy = cell_of(float(x), float(z))
    if walk[cy * N + cx]:   # Sealed spawns stay as the map has them.
        camps.add(cy * N + cx)


def gaps(tree):
    def open_(x, y):
        return 0 <= x < N and 0 <= y < N and walk[y * N + x]

    def is_tree(x, y):
        return 0 <= x < N and 0 <= y < N and tree[y * N + x]

    found = set()
    for y in range(N):
        for x in range(N):
            if not walk[y * N + x]:
                continue
            for dx, dy in ((1, 0), (0, 1)):
                a = 0
                while a < 3 and open_(x - dx * (a + 1), y - dy * (a + 1)):
                    a += 1
                b = 0
                while b < 3 and open_(x + dx * (b + 1), y + dy * (b + 1)):
                    b += 1
                if a + b + 1 <= 2:
                    e1 = (x - dx * (a + 1), y - dy * (a + 1))
                    e2 = (x + dx * (b + 1), y + dy * (b + 1))
                    if is_tree(*e1) or is_tree(*e2):
                        found.add(y * N + x)
            for dx, dy in ((1, 1), (1, -1)):
                if is_tree(x - dx, y - dy) and is_tree(x + dx, y + dy):
                    found.add(y * N + x)
    return found - camps


# Pass 1: thicket.
before_label, before_sizes = components(walk)
closed = set()
for rounds in range(20):
    tree = tree_cells(64)
    for c in closed:
        tree[c] = 1
    new = gaps(tree)
    if not new:
        break
    trial = bytearray(walk)
    for c in new:
        trial[c] = 0
    label, sizes = components(trial)
    # Each old region keeps its largest piece. A small cut-off pocket walled
    # by forest becomes forest. A bigger cut means the fill blocked a real
    # path, so the fills around it are undone.
    region_main = {}
    for c in range(N * N):
        if trial[c]:
            old = before_label[c]
            if sizes[label[c]] > region_main.get(old, (0, -1))[0]:
                region_main[old] = (sizes[label[c]], label[c])
    keep = set(new)
    pockets = {}
    for c in range(N * N):
        if trial[c] and label[c] != region_main[before_label[c]][1]:
            pockets.setdefault(label[c], []).append(c)
    for cells in pockets.values():
        if len(cells) <= 40 and not camps.intersection(cells):
            keep.update(cells)
        else:
            near = set()
            for c in cells:
                x, y = c % N, c // N
                for a in range(-2, 3):
                    for b in range(-2, 3):
                        near.add((y + b) * N + x + a)
            keep -= near
    if not keep:
        break
    for c in keep:
        walk[c] = 0
    closed |= keep

# Every closed cell gets a tree unless one already covers it.
planted = 0
for c in sorted(closed):
    x, y = c % N, c // N
    wx, wz = x * 64 - 14336 + 32, y * 64 - 12288 + 32
    if all((wx - t[0]) ** 2 + (wz - t[1]) ** 2 > 72 ** 2 for t in trees()):
        layout['fill'].append([wx, wz, 0.8, 'LTlt'])
        planted += 1

# Nothing that was reachable may be cut off.
after_label, after_sizes = components(walk)
for c in camps:
    assert walk[c], 'A camp spot was closed'
pieces = {}
for c in range(N * N):
    if walk[c]:
        pieces.setdefault(before_label[c], set()).add(after_label[c])
for old, parts in pieces.items():
    assert len(parts) == 1, 'A region was split'

# Pass 2: sight. Canopies block sight, and so do small unwalkable holes
# inside a forest that no tree covers exactly.
sight = tree_cells(96)
for c in closed:
    sight[c] = 1
hole_label, hole_sizes = components(bytearray(0 if walk[c] or sight[c] else 1 for c in range(N * N)))
touch = set()
for c in range(N * N):
    if hole_label[c] >= 0:
        x, y = c % N, c // N
        for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= a < N and 0 <= b < N and sight[b * N + a]:
                touch.add(hole_label[c])
for c in range(N * N):
    if hole_label[c] >= 0 and hole_label[c] in touch and hole_sizes[hole_label[c]] <= 30:
        sight[c] = 1

(root / 'art/walk.bin').write_bytes(bytes(walk))
(root / 'art/sight.bin').write_bytes(bytes(sight))
layout_path.write_text(json.dumps(layout, separators=(',', ':')))
print(len(closed), 'gap cells closed,', planted, 'trees planted,', sum(sight), 'cells block sight')
