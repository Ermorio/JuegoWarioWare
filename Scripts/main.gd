extends Control

var qteEscena: PackedScene = preload("res://Escenas/control.tscn")
@onready var contenedor: Node = $Contenedor

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var game: Minijuego = qteEscena.instantiate() #Coge la instancia del minijuego y la carga(?). No estoy muy seguro de como funciona pero funciona
	game.velocidad = 1.0
	game.terminado.connect(_on_minigame_finished)
	contenedor.add_child(game)
	
func _on_minigame_finished(success: bool) -> void:
	if success:
		print("El jugador ha ganado")
	else:
		print("El jugador ha perdido")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
