#!/usr/bin/env python3
"""Generate top-down spinning top SVG sprites with blade protrusions."""

import math

SVG_TPL = '''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-32 -32 64 64" width="64" height="64">
  <defs>
    {defs}
  </defs>
  {elements}
</svg>'''

R = 22  # base radius
BLADE_LEN = 10  # how far blades extend past the circle
BLADE_W = 7   # half-width of each blade at the tip


def blade_path(cx, cy, angle):
    """One triangular blade centered at `angle` degrees, radiating outward."""
    a = math.radians(angle)
    # base: two points on the circle
    spread = 0.35  # angular half-spread at base (radians)
    bx1 = cx + R * math.cos(a - spread)
    by1 = cy + R * math.sin(a - spread)
    bx2 = cx + R * math.cos(a + spread)
    by2 = cy + R * math.sin(a + spread)
    # tip
    tx = cx + (R + BLADE_LEN) * math.cos(a)
    ty = cy + (R + BLADE_LEN) * math.sin(a)
    # inset toward center for a sharper look
    inset = 0.85
    return f"M {bx1:.1f} {by1:.1f} L {tx:.1f} {ty:.1f} L {bx2:.1f} {by2:.1f} Z"


def make_top(name, blade_count, body_color, blade_color, accent_color):
    cx, cy = 0, 0
    elements = []

    # --- outer glow ring (subtle) ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R + BLADE_LEN + 2}" '
        f'fill="none" stroke="{accent_color}" stroke-width="0.8" opacity="0.3"/>'
    )

    # --- blades ---
    gap = 360.0 / blade_count
    for i in range(blade_count):
        angle = gap * i - 45  # offset so blades align nicely
        d = blade_path(cx, cy, angle)
        elements.append(
            f'  <path d="{d}" fill="{blade_color}" stroke="{body_color}" stroke-width="0.5"/>'
        )

    # --- main body (circle) ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R}" fill="{body_color}" '
        f'stroke="{blade_color}" stroke-width="1.0"/>'
    )

    # --- inner ring groove ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.55}" fill="none" '
        f'stroke="{accent_color}" stroke-width="1.2" opacity="0.7"/>'
    )

    # --- center hub ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.3}" fill="{accent_color}" '
        f'stroke="{blade_color}" stroke-width="0.8"/>'
    )

    # --- center dot (spindle) ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.12}" fill="#ffffff" opacity="0.8"/>'
    )

    # --- spin marker: small notch on outer ring edge ---
    for i in range(blade_count):
        angle = math.radians(gap * i)
        nx = (R + 1) * math.cos(angle)
        ny = (R + 1) * math.sin(angle)
        elements.append(
            f'  <circle cx="{nx:.1f}" cy="{ny:.1f}" r="1.5" fill="{accent_color}" opacity="0.9"/>'
        )

    return SVG_TPL.format(defs='', elements='\n  '.join(elements))


def main():
    # Player: cool blue
    svg_player = make_top(
        name="player", blade_count=4,
        body_color="#1a4a7a",
        blade_color="#4499ff",
        accent_color="#88ddff",
    )
    with open("top_player.svg", "w") as f:
        f.write(svg_player)
    print("Generated top_player.svg")

    # Enemy: aggressive red
    svg_enemy = make_top(
        name="enemy", blade_count=4,
        body_color="#7a1a1a",
        blade_color="#ff4444",
        accent_color="#ff8844",
    )
    with open("top_enemy.svg", "w") as f:
        f.write(svg_enemy)
    print("Generated top_enemy.svg")


if __name__ == "__main__":
    main()
