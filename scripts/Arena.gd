extends StaticBody2D

@export var radius: float = 220.0
@export var segments: int = 64

func _ready() -> void:
	_build_arena()

func _build_arena():
	var points = PackedVector2Array()
	for i in range(segments):
		var angle = (2 * PI * i) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)

	# Arena floor — visible mid-blue
	var poly = $Polygon2D
	poly.polygon = points
	poly.color = Color(0.25, 0.3, 0.5)

	# Glowing boundary ring
	var ring = Polygon2D.new()
	var ring_points = PackedVector2Array()
	for i in range(segments):
		var angle = (2 * PI * i) / segments
		ring_points.append(Vector2(cos(angle), sin(angle)) * (radius + 6))
	ring.polygon = ring_points
	ring.color = Color(0.3, 0.5, 1.0, 0.35)
	add_child(ring)

	# Inner glow ring
	var inner_ring = Polygon2D.new()
	var inner_points = PackedVector2Array()
	for i in range(segments):
		var angle = (2 * PI * i) / segments
		inner_points.append(Vector2(cos(angle), sin(angle)) * (radius - 4))
	inner_ring.polygon = inner_points
	inner_ring.color = Color(0.2, 0.4, 0.8, 0.15)
	add_child(inner_ring)

	# Collision wall
	var col = $CollisionPolygon2D
	col.polygon = points
	col.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
