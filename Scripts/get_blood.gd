extends Minijuego

@onready var brazo: AnimatedSprite2D = $Zona/Brazo

func colocar_brazo() -> void:
	# Tamaño real del sprite en pantalla (textura * escala)
	var textura: Texture2D = brazo.sprite_frames.get_frame_texture("normal", 0)
	var tam: Vector2 = textura.get_size() * brazo.scale

	brazo.position = Vector2(
		size.x - tam.x / 2.0 - size.x,
		size.y - tam.y / 2.0 - size.y
	)

func colocar_sprites() -> void:
	brazo.scale = escala_para(brazo, ALTO_BRAZO)
	colocar_brazo()
	
