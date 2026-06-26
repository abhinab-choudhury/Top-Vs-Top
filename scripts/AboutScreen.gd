extends Node2D

const ClickSfx = preload("res://assets/wav/click.wav")

func _ready():
	$UI/BackButton.pressed.connect(_on_back)
	$UI/ContentPanel/VBox/TitleLabel.text = "ABOUT"
	$UI/ContentPanel/VBox/SectionGame.text = "> ABOUT THE GAME\n"
	$UI/ContentPanel/VBox/BodyGame.text = "Top Vs Top Arena is a fast-paced spinning top battle game. Survive waves of enemy tops in a circular arena. Keep your spin alive to stay in the fight!"
	$UI/ContentPanel/VBox/SectionControls.text = "\n> HOW TO PLAY\n"
	$UI/ContentPanel/VBox/BodyControls.text = "W / UP    - Move Up\nS / DOWN  - Move Down\nA / LEFT  - Move Left\nD / RIGHT - Move Right\nF11 / ALT+ENTER - Toggle Fullscreen"
	$UI/ContentPanel/VBox/SectionTips.text = "\n> TIPS\n"
	$UI/ContentPanel/VBox/BodyTips.text = "- Spin pickups vanish after 8 seconds — grab them fast!\n- Avoid enemy contact — it drains spin\n- Survive each wave to face tougher foes\n- Watch your SPIN meter at the bottom!"
	$UI/ContentPanel/VBox/SectionCreator.text = "\n> CREATOR\n"
	$UI/ContentPanel/VBox/BodyCreator.text = "Made by Abhinab Choudhury\nBuilt with Godot 4.6\n@github.com/abhinab-choudhury"

func _play_click():
	var p = AudioStreamPlayer.new()
	p.stream = ClickSfx
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _on_back():
	_play_click()
	get_tree().change_scene_to_file("res://scenes/TitleScene.tscn")
