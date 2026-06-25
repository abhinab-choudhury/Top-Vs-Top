extends StaticBody2D

@export var radius: float = 300.0
@export var segments: int = 64

func _ready() -> void:
	_build_arena()

func _build_arena():
	var points = PackedVector2Array()
	for i in range(segments):
		var angle = (2 * PI * i) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)

	# Visual circle
	var poly = $Polygon2D
	poly.polygon = points
	poly.color = Color(0.15, 0.15, 0.25)

	# Collision (inward wall — flip the polygon)
	var col = $CollisionPolygon2D
	col.polygon = points
	col.build_mode = CollisionPolygon2D.BUILD_SOLIDS
