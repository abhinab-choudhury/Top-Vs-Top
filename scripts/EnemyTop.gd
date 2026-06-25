extends RigidBody2D

@export var spin_decay: float = 12.0
@export var move_force: float = 220.0
@export var chase_range: float = 400.0

var spin_speed: float = 480.0
var is_dead: bool = false
var target: Node2D = null

@onready var top_visual = $Sprite2D
@onready var trail = $Trail

signal enemy_died

func _ready():
	_setup_trail()
	target = get_tree().get_first_node_in_group("player")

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
	mat.color = Color(1.0, 0.4, 0.4, 0.6)
	return mat

func _physics_process(delta):
	if is_dead or target == null:
		return
	_chase_player()
	_decay_spin(delta)
	_rotate_visual(delta)
	_check_death()

func _chase_player():
	var dist = position.distance_to(target.position)
	if dist < chase_range:
		var dir = (target.position - position).normalized()
		apply_central_force(dir * move_force)

func _decay_spin(delta):
	spin_speed -= spin_decay * delta
	spin_speed = max(spin_speed, 0)

func _rotate_visual(delta):
	var visual_speed = 90.0 + spin_speed * 1.5
	top_visual.rotation += deg_to_rad(visual_speed) * delta

func _check_death():
	if spin_speed <= 0:
		_die()

func _die():
	if is_dead:
		return
	is_dead = true
	_explode()
	trail.emitting = false
	emit_signal("enemy_died")
	var tween = create_tween()
	tween.tween_property(top_visual, "modulate", Color.RED, 0.15)
	tween.tween_property(top_visual, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)

func _on_body_entered(body):
	if body.is_in_group("player"):
		var knock_dir = (position - body.position).normalized()
		apply_central_impulse(knock_dir * 500)
		apply_torque_impulse(randf_range(-3000, 3000))
		spin_speed -= 50
		_hit_flash()
	elif body.is_in_group("tops"):
		var knock_dir = (position - body.position).normalized()
		apply_central_impulse(knock_dir * 300)
		apply_torque_impulse(randf_range(-1500, 1500))
		spin_speed -= 20
		_hit_flash()

func _hit_flash():
	var tween = create_tween()
	tween.tween_property(top_visual, "modulate", Color(3, 3, 3), 0.0)
	tween.tween_property(top_visual, "modulate", Color.WHITE, 0.05)

func _explode():
	var explosion = CPUParticles2D.new()
	explosion.amount = 20
	explosion.lifetime = 0.5
	explosion.one_shot = true
	explosion.explosiveness = 1.0
	explosion.initial_velocity_min = 100.0
	explosion.initial_velocity_max = 200.0
	explosion.gravity = Vector2.ZERO
	explosion.color = Color(1.0, 0.4, 0.4)
	explosion.scale_amount_min = 4.0
	explosion.scale_amount_max = 8.0
	explosion.position = position
	get_parent().add_child(explosion)
	explosion.emitting = true
