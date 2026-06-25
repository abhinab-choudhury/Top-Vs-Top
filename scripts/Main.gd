extends Node2D

const PlayerScene = preload("res://scenes/PlayerTop.tscn")
const EnemyScene = preload("res://scenes/EnemyTop.tscn")
const PickupScene = preload("res://scenes/SpinPickup.tscn")

@onready var spin_bar = $UI/SpinBar
@onready var score_label = $UI/ScoreLabel
@onready var wave_label = $UI/WaveLabel
@onready var wave_notification = $UI/WaveNotification
@onready var game_over_screen = $UI/GameOverScreen
@onready var game_over_label = $UI/GameOverScreen/GameOverLabel
@onready var restart_button = $UI/GameOverScreen/RestartButton
@onready var game_layer = $GameLayer
@onready var camera = $Camera2D
@onready var low_health_vignette = $UI/LowHealthVignette
var sound: Node = null

var score: int = 0
var wave: int = 1
var enemies_alive: int = 0
var player: Node2D = null
var arena_center = Vector2(0, 0)
var arena_radius = 260.0
var spin_bar_pulse_tween: Tween = null

func _ready():
	game_over_screen.visible = false
	wave_notification.visible = false
	var sg = preload("res://scripts/SoundGenerator.gd").new()
	sg.name = "SoundGenerator"
	add_child(sg)
	sound = sg
	_spawn_ambient_particles()
	_start_wave()

func _process(_delta):
	_update_ui()

func _update_ui():
	if player and is_instance_valid(player):
		spin_bar.value = player.spin_speed
		if player.spin_speed < 150:
			spin_bar.modulate = Color.RED
			_start_spin_bar_pulse()
			_show_vignette()
			sound.set_low_spin_warning(true)
		elif player.spin_speed < 300:
			spin_bar.modulate = Color.YELLOW
			_stop_spin_bar_pulse()
			_hide_vignette()
			sound.set_low_spin_warning(false)
		else:
			spin_bar.modulate = Color.GREEN
			_stop_spin_bar_pulse()
			_hide_vignette()
			sound.set_low_spin_warning(false)
	score_label.text = "Score: %d" % score
	wave_label.text = "Wave %d" % wave

func _show_vignette():
	if low_health_vignette.modulate.a < 0.3:
		var tween = create_tween()
		tween.tween_property(low_health_vignette, "modulate", Color(0.8, 0.0, 0.0, 0.35), 0.3)

func _hide_vignette():
	if low_health_vignette.modulate.a > 0:
		var tween = create_tween()
		tween.tween_property(low_health_vignette, "modulate", Color(0.8, 0.0, 0.0, 0.0), 0.3)

func _start_spin_bar_pulse():
	if spin_bar_pulse_tween and spin_bar_pulse_tween.is_running():
		return
	spin_bar_pulse_tween = create_tween().set_loops()
	spin_bar_pulse_tween.tween_property(spin_bar, "scale", Vector2(1.03, 1.03), 0.25)
	spin_bar_pulse_tween.tween_property(spin_bar, "scale", Vector2(1.0, 1.0), 0.25)

func _stop_spin_bar_pulse():
	if spin_bar_pulse_tween and spin_bar_pulse_tween.is_running():
		spin_bar_pulse_tween.kill()
		spin_bar_pulse_tween = null
		spin_bar.scale = Vector2.ONE

func _start_wave():
	sound.play("wave_start")
	wave_label.text = "Wave %d" % wave
	_show_wave_notification("Wave %d" % wave)

	if not player or not is_instance_valid(player):
		player = PlayerScene.instantiate()
		player.position = arena_center
		player.add_to_group("player")
		game_layer.add_child(player)
		player.player_died.connect(_on_player_died)
		player.player_hit.connect(_on_player_hit)
	else:
		player.position = arena_center
		player.spin_speed = player.max_spin
		player.linear_velocity = Vector2.ZERO
		player.angular_velocity = 0

	var enemy_count = wave
	enemies_alive = enemy_count
	for i in range(enemy_count):
		_spawn_enemy()

	for i in range(3):
		_spawn_pickup()

func _on_player_hit():
	_screen_shake(8, 6)
	sound.play("hit")

func _spawn_enemy():
	var enemy = EnemyScene.instantiate()
	var pos: Vector2
	var attempts = 0
	while attempts < 10:
		var angle = randf() * TAU
		var dist = randf_range(100, arena_radius - 40)
		pos = arena_center + Vector2(cos(angle), sin(angle)) * dist
		if not player or pos.distance_to(player.position) > 100:
			break
		attempts += 1
	enemy.position = pos
	game_layer.add_child(enemy)
	enemy.enemy_died.connect(_on_enemy_died.bind(enemy))

func _spawn_pickup():
	var pickup = PickupScene.instantiate()
	var angle = randf() * TAU
	var dist = randf_range(60, arena_radius - 50)
	pickup.position = arena_center + Vector2(cos(angle), sin(angle)) * dist
	game_layer.add_child(pickup)
	pickup.collected.connect(func(): sound.play("pickup"))

func _on_enemy_died(enemy):
	var points = 100 * wave
	score += points
	enemies_alive -= 1
	_show_score_popup(enemy.position, points)
	_show_shockwave(enemy.position)
	sound.play("enemy_death")
	_spawn_pickup()
	if enemies_alive <= 0:
		_next_wave()

func _show_shockwave(pos: Vector2):
	var ring = Polygon2D.new()
	var pts = PackedVector2Array()
	var segs = 32
	for i in range(segs):
		var a = (2 * PI * i) / segs
		pts.append(Vector2(cos(a), sin(a)) * 5)
	ring.polygon = pts
	ring.color = Color(1.0, 1.0, 1.0, 0.6)
	ring.position = pos
	game_layer.add_child(ring)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(ring, "scale", Vector2(8, 8), 0.4)
	tween.tween_property(ring, "modulate:a", 0.0, 0.4)
	tween.tween_callback(ring.queue_free)

func _next_wave():
	sound.play("wave_clear")
	_show_wave_notification("WAVE CLEAR!")
	await get_tree().create_timer(1.5).timeout
	wave += 1
	_show_wave_notification("WAVE %d INCOMING!" % wave)
	await get_tree().create_timer(1.0).timeout
	_clear_all_enemies()
	_clear_pickups()
	_start_wave()

func _clear_all_enemies():
	for child in game_layer.get_children():
		if child.is_in_group("tops") and child != player:
			child.queue_free()

func _clear_pickups():
	for child in game_layer.get_children():
		if child.is_in_group("pickup"):
			child.queue_free()

func _on_player_died():
	sound.play("player_death")
	_show_game_over()

func _show_game_over():
	game_over_screen.visible = true
	game_over_label.text = "GAME OVER\nScore: %d\nWave: %d" % [score, wave]
	_screen_shake(15, 10)

func _screen_shake(intensity: float = 15.0, frames: int = 10):
	var tween = create_tween()
	for i in range(frames):
		tween.tween_property(camera, "offset",
			Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity)), 0.05)
	tween.tween_property(camera, "offset", Vector2.ZERO, 0.1)

func _show_score_popup(pos: Vector2, amount: int):
	var label = Label.new()
	label.text = "+%d" % amount
	label.modulate = Color(1.0, 0.85, 0.1)
	label.position = pos - Vector2(20, 0)
	game_layer.add_child(label)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(label, "position", label.position + Vector2(0, -60), 0.6)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)

func _show_wave_notification(text: String):
	wave_notification.text = text
	wave_notification.visible = true
	var nc = wave_notification.modulate
	nc.a = 1.0
	wave_notification.modulate = nc
	var tween = create_tween()
	tween.tween_property(wave_notification, "modulate:a", 0.0, 1.5)
	tween.tween_callback(func(): wave_notification.visible = false)

func _spawn_ambient_particles():
	var particles = GPUParticles2D.new()
	particles.amount = 60
	particles.lifetime = 6.0
	particles.one_shot = false
	particles.explosiveness = 0.0
	particles.position = arena_center
	particles.process_material = _make_ambient_material()
	add_child(particles)
	particles.emitting = true

func _make_ambient_material():
	var mat = ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = 280.0
	mat.initial_velocity_min = 2.0
	mat.initial_velocity_max = 8.0
	mat.gravity = Vector3.ZERO
	mat.scale_min = 0.5
	mat.scale_max = 1.5
	mat.color = Color(0.5, 0.7, 1.0, 0.3)
	mat.lifetime_randomness = 0.8
	return mat

func _on_restart_button_pressed():
	get_tree().reload_current_scene()
