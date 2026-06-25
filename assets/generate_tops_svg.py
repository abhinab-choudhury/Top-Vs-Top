#!/usr/bin/env python3
"""Generate spinning top SVGs that look like they're spinning very fast.

Uses motion-blur ghost blades, speed arcs, and a sharp center hub."""

import math

SVG_TPL = '''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-32 -32 64 64" width="64" height="64">
  {elements}
</svg>'''

R = 22
BLADE_LEN = 10


def blade_path(cx, cy, angle_deg, r=R, blade_len=BLADE_LEN):
    a = math.radians(angle_deg)
    spread = 0.35
    bx1 = cx + r * math.cos(a - spread)
    by1 = cy + r * math.sin(a - spread)
    bx2 = cx + r * math.cos(a + spread)
    by2 = cy + r * math.sin(a + spread)
    tx = cx + (r + blade_len) * math.cos(a)
    ty = cy + (r + blade_len) * math.sin(a)
    return f"M {bx1:.1f} {by1:.1f} L {tx:.1f} {ty:.1f} L {bx2:.1f} {by2:.1f} Z"


def make_top(blade_count, body_color, blade_color, accent_color):
    elements = []
    gap = 360.0 / blade_count

    # --- speed rings (motion arcs around the edge) ---
    for radius in [R + BLADE_LEN + 1, R + BLADE_LEN + 4]:
        dash_arcs = []
        for i in range(12):
            a0 = math.radians(i * 30 + 4)
            a1 = math.radians(i * 30 + 24)
            large = 1 if a1 - a0 > math.pi else 0
            x0 = radius * math.cos(a0)
            y0 = radius * math.sin(a0)
            x1 = radius * math.cos(a1)
            y1 = radius * math.sin(a1)
            dash_arcs.append(
                f'M {x0:.1f} {y0:.1f} A {radius} {radius} 0 {large} 1 {x1:.1f} {y1:.1f}'
            )
        elements.append(
            f'  <path d="{" ".join(dash_arcs)}" fill="none" '
            f'stroke="{accent_color}" stroke-width="0.6" opacity="0.25"/>'
        )

    # --- ghost blades (motion blur - trailing copies) ---
    # 3 ghost layers at increasing offsets and decreasing opacity
    ghost_offsets = [(6, 0.18), (12, 0.10), (18, 0.05), (-6, 0.12), (-12, 0.06)]
    for offset, opac in ghost_offsets:
        for i in range(blade_count):
            angle = gap * i + offset
            d = blade_path(0, 0, angle)
            elements.append(
                f'  <path d="{d}" fill="{blade_color}" opacity="{opac}" '
                f'stroke="none"/>'
            )

    # --- main blades (slightly transparent to blend with ghosts) ---
    for i in range(blade_count):
        angle = gap * i
        d = blade_path(0, 0, angle)
        elements.append(
            f'  <path d="{d}" fill="{blade_color}" opacity="0.85" '
            f'stroke="{body_color}" stroke-width="0.6"/>'
        )

    # --- main body circle (slightly blurred edge) ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R}" fill="{body_color}" '
        f'stroke="{blade_color}" stroke-width="0.8" opacity="0.95"/>'
    )

    # --- blur ring around body ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R + 2}" fill="none" '
        f'stroke="{blade_color}" stroke-width="0.8" opacity="0.15"/>'
    )

    # --- inner groove ring (sharp) ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.55}" fill="none" '
        f'stroke="{accent_color}" stroke-width="1.0" opacity="0.5"/>'
    )

    # --- center hub (sharpest part) ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.28}" fill="{accent_color}" '
        f'stroke="{blade_color}" stroke-width="0.6"/>'
    )

    # --- center spindle dot ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.10}" fill="#ffffff" opacity="0.9"/>'
    )

    return SVG_TPL.format(elements='\n  '.join(elements))


def main():
    svg_player = make_top(
        blade_count=4,
        body_color="#1a4a7a",
        blade_color="#4499ff",
        accent_color="#88ddff",
    )
    with open("top_player.svg", "w") as f:
        f.write(svg_player)
    print("Generated top_player.svg")

    svg_enemy = make_top(
        blade_count=4,
        body_color="#7a1a1a",
        blade_color="#ff4444",
        accent_color="#ff8844",
    )
    with open("top_enemy.svg", "w") as f:
        f.write(svg_enemy)
    print("Generated top_enemy.svg")


if __name__ == "__main__":
    main()
