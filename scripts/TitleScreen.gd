extends Node2D

const SavePath = "user://highscore.cfg"

func _ready():
	$UI/PlayButton.pressed.connect(_on_play)
	var hs = _load_high_score()
	if hs > 0:
		$UI/HighScoreLabel.text = "Best: %d" % hs

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and Input.is_key_pressed(KEY_ALT)):
			_toggle_fullscreen()

func _toggle_fullscreen():
	var mode = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _load_high_score() -> int:
	var cfg = ConfigFile.new()
	if cfg.load(SavePath) == OK:
		return cfg.get_value("score", "high", 0)
	return 0

func _on_play():
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
