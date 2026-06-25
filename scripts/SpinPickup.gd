extends Area2D

signal collected

@onready var visual = $Polygon2D

func _ready():
	_draw_star()
	_animate()
	# Connect signal
	body_entered.connect(_on_body_entered)

func _draw_star():
	var points = PackedVector2Array()
	var num_points = 5
	for i in range(num_points * 2):
		var angle = (PI * i) / num_points - PI / 2
		var r = 18.0 if i % 2 == 0 else 8.0
		points.append(Vector2(cos(angle), sin(angle)) * r)
	visual.polygon = points
	visual.color = Color(1.0, 0.85, 0.1)  # gold star

func _animate():
	# Gentle bobbing rotation
	var tween = create_tween().set_loops()
	tween.tween_property(self, "rotation_degrees", 360, 2.0)

func _on_body_entered(body):
	if body.has_method("boost_spin"):
		body.boost_spin()
		collected.emit()
		# Flash effect
		var tween = create_tween()
		tween.tween_property(visual, "scale", Vector2(2, 2), 0.1)
		tween.tween_callback(queue_free)
