extends RigidBody2D

@export var max_spin: float = 600.0
@export var spin_decay: float = 12.0
@export var move_force: float = 400.0
@export var boost_amount: float = 120.0
@export var move_spin_cost: float = 10.0

var spin_speed: float = 500.0
var is_dead: bool = false
var original_color: Color

@onready var trail = $Trail
@onready var top_visual = $Polygon2D

signal player_died
signal player_hit

func _ready():
	_draw_top_shape()
	_setup_trail()

func _draw_top_shape():
	var points = PackedVector2Array()
	var steps = 24
	for i in range(steps):
		var a = (2.0 * PI * i) / steps
		points.append(Vector2(cos(a), sin(a)) * 24.0)
	top_visual.polygon = points
	original_color = Color(0.2, 0.6, 1.0)
	top_visual.color = original_color

func _setup_trail():
	trail.emitting = true
	trail.amount = 32
	trail.lifetime = 0.4
	trail.explosiveness = 0.0
	trail.process_material = _make_trail_material()

func _make_trail_material():
	var mat = ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = 20.0
	mat.initial_velocity_min = 10.0
	mat.initial_velocity_max = 30.0
	mat.gravity = Vector3.ZERO
	mat.scale_min = 3.0
	mat.scale_max = 8.0
	mat.color = Color(0.3, 0.7, 1.0, 0.6)
	return mat

func _physics_process(delta):
	if is_dead:
		return
	_handle_movement(delta)
	_decay_spin(delta)
	_rotate_visual(delta)
	_check_death()

func _handle_movement(delta):
	var dir = Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		dir.x += 1
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		dir.x -= 1
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		dir.y += 1
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		dir.y -= 1
	if dir != Vector2.ZERO:
		apply_central_force(dir.normalized() * move_force)
		spin_speed -= move_spin_cost * delta

func _decay_spin(delta):
	spin_speed -= spin_decay * delta
	spin_speed = max(spin_speed, 0)

func _rotate_visual(delta):
	top_visual.rotation += deg_to_rad(spin_speed) * delta

func _check_death():
	if spin_speed <= 0:
		_die()

func _die():
	if is_dead:
		return
	is_dead = true
	_explode()
	trail.emitting = false
	emit_signal("player_died")
	var tween = create_tween()
	tween.tween_property(top_visual, "modulate", Color.RED, 0.15)
	tween.tween_property(top_visual, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)

func boost_spin():
	spin_speed = min(spin_speed + boost_amount, max_spin)

func _on_body_entered(body):
	if body.is_in_group("tops"):
		var knock_dir = (position - body.position).normalized()
		apply_central_impulse(knock_dir * 200)
		spin_speed -= 40
		_hit_flash()
		emit_signal("player_hit")

func _hit_flash():
	var tween = create_tween()
	tween.tween_property(top_visual, "color", Color.WHITE, 0.0)
	tween.tween_property(top_visual, "color", original_color, 0.05)
	_jiggle()

func _jiggle():
	var tween = create_tween()
	tween.tween_property(top_visual, "scale", Vector2(1.3, 0.7), 0.05)
	tween.tween_property(top_visual, "scale", Vector2(0.9, 1.1), 0.05)
	tween.tween_property(top_visual, "scale", Vector2(1.0, 1.0), 0.05)

func _explode():
	var explosion = CPUParticles2D.new()
	explosion.amount = 20
	explosion.lifetime = 0.5
	explosion.one_shot = true
	explosion.explosiveness = 1.0
	explosion.initial_velocity_min = 100.0
	explosion.initial_velocity_max = 200.0
	explosion.gravity = Vector2.ZERO
	explosion.color = Color(0.3, 0.7, 1.0)
	explosion.scale_amount_min = 4.0
	explosion.scale_amount_max = 8.0
	explosion.position = position
	get_parent().add_child(explosion)
	explosion.emitting = true
