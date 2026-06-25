extends Node2D

const SavePath = "user://highscore.cfg"

func _ready():
	$PlayButton.pressed.connect(_on_play)
	var hs = _load_high_score()
	if hs > 0:
		$HighScoreLabel.text = "Best: %d" % hs

func _load_high_score() -> int:
	var cfg = ConfigFile.new()
	if cfg.load(SavePath) == OK:
		return cfg.get_value("score", "high", 0)
	return 0

func _on_play():
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
