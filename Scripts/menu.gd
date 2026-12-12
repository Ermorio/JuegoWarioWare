extends Control

@onready var button: Button = $Button
@onready var musica: AudioStreamPlayer = $AudioStreamPlayer
@onready var logo: Sprite2D = $Sprite2D

func _ready() -> void:
	button.pressed.connect(_iniciar_partida)
	logo.position.x = size.x/2
	var yLogo: float = logo.position.y
	var tween: Tween = create_tween().set_loops()
	tween.tween_property(logo, "position:y", yLogo-5.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(logo, "position:y", yLogo+5.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("PantallaCompleta"):
		var modo := DisplayServer.window_get_mode()
		if modo == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _iniciar_partida() -> void:
	get_tree().change_scene_to_file("res://Escenas/main.tscn")
	
func _process(_delta: float) -> void:
	if musica.playing and musica.get_playback_position() >= 19.2:
		musica.seek(0)
