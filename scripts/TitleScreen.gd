extends Node2D

func _ready():
	$PlayButton.pressed.connect(_on_play)

func _on_play():
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
