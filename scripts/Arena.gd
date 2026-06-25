extends StaticBody2D

@export var radius: float = 300.0
@export var segments: int = 64

var outer_ring: Polygon2D

func _ready() -> void:
	_build_arena()
	_animate_glow()

func _build_arena():
	var points = PackedVector2Array()
	for i in range(segments):
		var a = (2 * PI * i) / segments
		points.append(Vector2(cos(a), sin(a)) * radius)

	# Arena floor
	var poly = $Polygon2D
	poly.polygon = points
	poly.color = Color(0.2, 0.25, 0.45)

	# Floor grid — concentric rings
	for r in [60, 120, 180, 240]:
		var ring_points = PackedVector2Array()
		var s = 24 if r < 180 else 48
		for i in range(s):
			var a = (2 * PI * i) / s
			ring_points.append(Vector2(cos(a), sin(a)) * r)
		var ring = Polygon2D.new()
		ring.polygon = ring_points
		ring.color = Color(0.3, 0.35, 0.55, 0.15)
		add_child(ring)

	# Outer glow ring (pulsing)
	outer_ring = Polygon2D.new()
	var outer_points = PackedVector2Array()
	for i in range(segments):
		var a = (2 * PI * i) / segments
		outer_points.append(Vector2(cos(a), sin(a)) * (radius + 8))
	outer_ring.polygon = outer_points
	outer_ring.color = Color(0.3, 0.6, 1.0, 0.4)
	add_child(outer_ring)

	# Collision wall
	var col = $CollisionPolygon2D
	col.polygon = points
	col.build_mode = CollisionPolygon2D.BUILD_SEGMENTS

func _animate_glow():
	var tween = create_tween().set_loops()
	tween.tween_method(_set_glow_alpha, 0.2, 0.5, 1.5)
	tween.tween_method(_set_glow_alpha, 0.5, 0.2, 1.5)

func _set_glow_alpha(a: float):
	if outer_ring:
		var c = outer_ring.color
		c.a = a
		outer_ring.color = c
