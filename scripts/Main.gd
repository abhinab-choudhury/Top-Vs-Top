extends Node2D

const PlayerScene = preload("res://scenes/PlayerTop.tscn")
const EnemyScene = preload("res://scenes/EnemyTop.tscn")
const PickupScene = preload("res://scenes/SpinPickup.tscn")
const SavePath = "user://highscore.cfg"

@onready var spin_label = $UI/SpinLabel
@onready var score_label = $UI/ScoreLabel
@onready var high_score_label = $UI/HighScoreLabel
@onready var wave_label = $UI/WaveLabel
@onready var wave_notification = $UI/WaveNotification
@onready var game_over_screen = $UI/GameOverScreen
@onready var game_over_label = $UI/GameOverScreen/GameOverLabel
@onready var restart_button = $UI/GameOverScreen/RestartButton
@onready var title_button = $UI/GameOverScreen/TitleButton
@onready var game_layer = $GameLayer
@onready var camera = $Camera2D
@onready var low_health_vignette = $UI/LowHealthVignette
@onready var enemy_stats_container = $UI/EnemyStats

var score: int = 0
var high_score: int = 0
var wave: int = 1
var enemies_alive: int = 0
var enemy_index: int = 0
var player: Node2D = null
var arena_center = Vector2(0, 0)
var arena_radius = 260.0
var spin_label_pulse_tween: Tween = null

var sounds: Dictionary = {}
var bgm_player: AudioStreamPlayer = null
var enemy_stat_labels: Dictionary = {}

func _ready():
	game_over_screen.visible = false
	wave_notification.visible = false
	_load_high_score()
	high_score_label.text = "BEST: %d" % high_score
	_init_sounds()
	_spawn_ambient_particles()
	_start_wave()
	bgm_player.play()

func _init_sounds():
	for name in ["hit", "pickup", "player_death", "enemy_death", "low_spin", "wave_clear", "wave_start"]:
		var p = AudioStreamPlayer.new()
		p.name = name
		p.stream = load("res://assets/" + name + ".wav")
		p.bus = &"Master"
		add_child(p)
		sounds[name] = p

	bgm_player = AudioStreamPlayer.new()
	bgm_player.name = "BGM"
	bgm_player.stream = load("res://assets/bgm.wav")
	bgm_player.bus = &"Master"
	add_child(bgm_player)

func play_sfx(name: String):
	var p = sounds.get(name) as AudioStreamPlayer
	if p:
		p.pitch_scale = randf_range(0.9, 1.1)
		p.play()

func _process(_delta):
	_update_ui()

func _update_ui():
	if player and is_instance_valid(player) and not player.is_dead:
		var sp = int(player.spin_speed)
		spin_label.text = "SPIN: %d" % sp
		if player.spin_speed < 150:
			spin_label.modulate = Color.RED
			_start_spin_label_pulse()
			_show_vignette()
			_start_low_spin_loop()
		elif player.spin_speed < 300:
			spin_label.modulate = Color.YELLOW
			_stop_spin_label_pulse()
			_hide_vignette()
			_stop_low_spin_loop()
		else:
			spin_label.modulate = Color.GREEN
			_stop_spin_label_pulse()
			_hide_vignette()
			_stop_low_spin_loop()
	score_label.text = "Score: %d" % score
	wave_label.text = "Wave %d" % wave
	_update_enemy_stats()

func _start_low_spin_loop():
	var p = sounds.get("low_spin") as AudioStreamPlayer
	if p and not p.playing:
		p.play()

func _stop_low_spin_loop():
	var p = sounds.get("low_spin") as AudioStreamPlayer
	if p and p.playing:
		p.stop()

func _show_vignette():
	if low_health_vignette.modulate.a < 0.3:
		var tween = create_tween()
		tween.tween_property(low_health_vignette, "modulate", Color(0.8, 0.0, 0.0, 0.35), 0.3)

func _hide_vignette():
	if low_health_vignette.modulate.a > 0:
		var tween = create_tween()
		tween.tween_property(low_health_vignette, "modulate", Color(0.8, 0.0, 0.0, 0.0), 0.3)

func _start_spin_label_pulse():
	if spin_label_pulse_tween and spin_label_pulse_tween.is_running():
		return
	spin_label_pulse_tween = create_tween().set_loops()
	spin_label_pulse_tween.tween_property(spin_label, "scale", Vector2(1.05, 1.05), 0.25)
	spin_label_pulse_tween.tween_property(spin_label, "scale", Vector2(1.0, 1.0), 0.25)

func _stop_spin_label_pulse():
	if spin_label_pulse_tween and spin_label_pulse_tween.is_running():
		spin_label_pulse_tween.kill()
		spin_label_pulse_tween = null
		spin_label.scale = Vector2.ONE

func _update_enemy_stats():
	for enemy in enemy_stat_labels:
		if is_instance_valid(enemy):
			var sp = int(enemy.spin_speed)
			var label = enemy_stat_labels[enemy] as Label
			var max_sp = enemy.get_meta("spawn_spin", 480)
			label.text = "E%d: %d / %d" % [enemy.get_meta("spawn_idx", 0), sp, max_sp]
			if sp < max_sp * 0.3:
				label.modulate = Color.RED
			elif sp < max_sp * 0.6:
				label.modulate = Color.YELLOW
			else:
				label.modulate = Color.WHITE

func _load_high_score():
	var cfg = ConfigFile.new()
	if cfg.load(SavePath) == OK:
		high_score = cfg.get_value("score", "high", 0)

func _save_high_score():
	if score > high_score:
		high_score = score
		var cfg = ConfigFile.new()
		cfg.set_value("score", "high", high_score)
		cfg.save(SavePath)

func _start_wave():
	play_sfx("wave_start")
	wave_label.text = "Wave %d" % wave
	_show_wave_notification("Wave %d" % wave)

	var recovery = max(0.3, 1.0 - (wave - 1) * 0.1)
	var enemy_count = 1 + floori((wave - 1) / 2)
	var enemy_spin = 480.0 + (wave - 1) * 40.0
	var enemy_force = 350.0 + (wave - 1) * 25.0
	var enemy_decay = max(6.0, 12.0 - (wave - 1) * 1.0)

	if not player or not is_instance_valid(player):
		player = PlayerScene.instantiate()
		player.position = arena_center
		player.add_to_group("player")
		game_layer.add_child(player)
		player.player_died.connect(_on_player_died)
		player.player_hit.connect(_on_player_hit)
		player.spin_speed = 0
		_animate_spin_recovery(player.max_spin)
	else:
		player.position = arena_center
		player.linear_velocity = Vector2.ZERO
		player.angular_velocity = 0
		_animate_spin_recovery(player.max_spin * recovery)

	var wave_str = "Wave " + str(wave) + " ("
	if recovery < 1.0:
		wave_str += str(int(recovery * 100)) + "% spin | "
	wave_str += str(enemy_count) + " enemies)"
	wave_label.text = wave_str

	enemies_alive = enemy_count
	for i in range(enemy_count):
		_spawn_enemy(enemy_spin, enemy_force, enemy_decay)

	for i in range(3):
		_spawn_pickup()

func _animate_spin_recovery(target: float):
	var start_spin = player.spin_speed
	var diff = target - start_spin
	if diff <= 0:
		player.spin_speed = target
		return
	var tween = create_tween().set_parallel(true)
	tween.tween_method(func(v): player.spin_speed = v, start_spin, target, 0.6).set_ease(Tween.EASE_OUT)
	_show_spin_popup(arena_center + Vector2(0, -40), int(diff))

func _show_spin_popup(pos: Vector2, amount: int):
	var label = Label.new()
	label.text = "+%d SPIN" % amount
	label.modulate = Color(0.3, 1.0, 0.7)
	label.position = pos - Vector2(40, 0)
	game_layer.add_child(label)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(label, "position", label.position + Vector2(0, -60), 0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.8)
	tween.tween_callback(label.queue_free)

func _on_player_hit():
	_screen_shake(8, 6)
	play_sfx("hit")

func _spawn_enemy(enemy_spin: float, enemy_force: float, enemy_decay: float):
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
	enemy.spin_speed = enemy_spin
	enemy.move_force = enemy_force
	enemy.spin_decay = enemy_decay
	enemy.set_meta("spawn_spin", enemy_spin)
	enemy_index += 1
	enemy.set_meta("spawn_idx", enemy_index)
	game_layer.add_child(enemy)
	enemy.enemy_died.connect(_on_enemy_died.bind(enemy))
	var label = Label.new()
	label.text = "E%d: %d" % [enemy_index, int(enemy_spin)]
	enemy_stats_container.add_child(label)
	enemy_stat_labels[enemy] = label

func _spawn_pickup():
	var pickup = PickupScene.instantiate()
	var angle = randf() * TAU
	var dist = randf_range(60, arena_radius - 50)
	pickup.position = arena_center + Vector2(cos(angle), sin(angle)) * dist
	game_layer.add_child(pickup)
	pickup.collected.connect(func(): play_sfx("pickup"))

func _on_enemy_died(enemy):
	var points = 100 * wave
	score += points
	enemies_alive -= 1
	_show_score_popup(enemy.position, points)
	_show_shockwave(enemy.position)
	play_sfx("enemy_death")
	if enemy_stat_labels.has(enemy):
		enemy_stat_labels[enemy].queue_free()
		enemy_stat_labels.erase(enemy)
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
	play_sfx("wave_clear")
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
	for label in enemy_stat_labels.values():
		label.queue_free()
	enemy_stat_labels.clear()

func _clear_pickups():
	for child in game_layer.get_children():
		if child.is_in_group("pickup"):
			child.queue_free()

func _on_player_died():
	spin_label.text = "SPIN: 0"
	play_sfx("player_death")
	_save_high_score()
	_show_game_over()

func _show_game_over():
	game_over_screen.visible = true
	_stop_low_spin_loop()
	bgm_player.stop()
	var best = max(score, high_score)
	game_over_label.text = "GAME OVER\nScore: %d\nWave: %d\nBest: %d" % [score, wave, best]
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

func _on_title_button_pressed():
	get_tree().change_scene_to_file("res://scenes/TitleScene.tscn")
