"""CAD-free geometry verification for build_drawings.lsp.

Independently computes the exact areas of both mechanical drawings from the
coordinates and arc radii used in build_drawings.lsp and checks them against
the expected reference values.
"""

from __future__ import annotations

import math
import sys

DRAWING_1_PTS = [
    (0, 0), (20, 0), (20, 10), (60, 10), (60, 0), (110, 0),
    (110, 30), (80, 30), (80, 45), (110, 45), (110, 65),
    (80, 90), (60, 90), (70, 75), (20, 75), (30, 90), (0, 90),
]

EXPECTED_D1_AREA = 8075.0000
EXPECTED_D2_OUTER = 4125.7522
EXPECTED_D2_HOLES = 603.1858
EXPECTED_D2_NET = 3522.5664


def shoelace(points: list[tuple[float, float]]) -> float:
    n = len(points)
    return abs(
        sum(points[i][0] * points[(i + 1) % n][1] - points[(i + 1) % n][0] * points[i][1] for i in range(n))
    ) / 2.0


def arc_points(cx: float, cy: float, r: float, a0: float, a1: float, steps: int = 2000) -> list[tuple[float, float]]:
    return [
        (cx + r * math.cos(a0 + (a1 - a0) * i / steps), cy + r * math.sin(a0 + (a1 - a0) * i / steps))
        for i in range(steps + 1)
    ]


def verify() -> int:
    d1_area = shoelace(DRAWING_1_PTS)

    poly2: list[tuple[float, float]] = [(14, 0), (42, 0)]
    poly2.extend(arc_points(42, 14, 14, -math.pi / 2, 0)[1:])
    poly2.extend([(56, 28), (38, 58), (38, 67)])
    poly2.extend(arc_points(33, 67, 5, 0, math.pi / 2)[1:])
    poly2.extend(arc_points(33, 77, 5, -math.pi / 2, -math.pi)[1:])
    poly2.append((28, 86))
    poly2.extend(arc_points(14, 86, 14, 0, math.pi)[1:])
    poly2.append((0, 14))
    poly2.extend(arc_points(14, 14, 14, math.pi, 3 * math.pi / 2)[1:])

    d2_outer = shoelace(poly2)
    d2_holes = 3 * math.pi * (8.0 ** 2)
    d2_net = d2_outer - d2_holes

    checks = [
        ("Drawing 1 Area", d1_area, EXPECTED_D1_AREA, 1e-4),
        ("Drawing 2 Outer", d2_outer, EXPECTED_D2_OUTER, 1e-3),
        ("Drawing 2 Holes", d2_holes, EXPECTED_D2_HOLES, 1e-3),
        ("Drawing 2 Net", d2_net, EXPECTED_D2_NET, 1e-3),
    ]

    ok = True
    for label, actual, expected, tol in checks:
        passed = abs(actual - expected) <= tol
        ok = ok and passed
        status = "PASS" if passed else "FAIL"
        print(f"[{status}] {label:16s}: {actual:9.4f} mm^2 (expected {expected:9.4f})")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(verify())
