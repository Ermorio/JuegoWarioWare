extends Control

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	resized.connect(colocar_sprite)
	sprite.play("Sano")
	colocar_sprite.call_deferred()
	
func colocar_sprite() -> void:
	if size.y <=0:
		return
	sprite.position = size / 2.0
	var textura = sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
	var factor: float = size.y / textura.get_height()
	sprite.scale = Vector2(factor, factor) * 1.3
	#print("size: ", size, " factor ", factor)

func perder() -> void:
	sprite.play("Daño")
	await get_tree().create_timer(0.4).timeout
	sprite.play("Bucle")
