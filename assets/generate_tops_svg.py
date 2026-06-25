#!/usr/bin/env python3
"""Generate smooth circular spinning top SVGs (no blade spikes)."""

SVG_TPL = '''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-32 -32 64 64" width="64" height="64">
  {elements}
</svg>'''

R = 24


def make_top(body_color, ring_color, accent_color):
    elements = []

    # --- main body ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R}" fill="{body_color}" '
        f'stroke="{ring_color}" stroke-width="0.8"/>'
    )

    # --- subtle outer glow ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R + 3}" fill="none" '
        f'stroke="{accent_color}" stroke-width="0.5" opacity="0.15"/>'
    )

    # --- outer groove ring ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.75}" fill="none" '
        f'stroke="{ring_color}" stroke-width="1.0" opacity="0.4"/>'
    )

    # --- inner groove ring ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.45}" fill="none" '
        f'stroke="{accent_color}" stroke-width="1.2" opacity="0.6"/>'
    )

    # --- center hub ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.25}" fill="{accent_color}" '
        f'stroke="{ring_color}" stroke-width="0.6"/>'
    )

    # --- center spindle dot ---
    elements.append(
        f'  <circle cx="0" cy="0" r="{R * 0.1}" fill="#ffffff" opacity="0.85"/>'
    )

    return SVG_TPL.format(elements='\n  '.join(elements))


def main():
    # Player: blue
    svg_player = make_top(
        body_color="#1a4a7a",
        ring_color="#4499ff",
        accent_color="#88ddff",
    )
    with open("top_player.svg", "w") as f:
        f.write(svg_player)
    print("Generated top_player.svg")

    # Enemy: red
    svg_enemy = make_top(
        body_color="#7a1a1a",
        ring_color="#ff4444",
        accent_color="#ff8844",
    )
    with open("top_enemy.svg", "w") as f:
        f.write(svg_enemy)
    print("Generated top_enemy.svg")


if __name__ == "__main__":
    main()
