extends Control

var qteEscena: PackedScene = preload("res://Escenas/control.tscn")

var juegoActual: Minijuego = null
var pausaBase: float = 1
var velocidad: float = 1

@onready var contenedor: Node = $Contenedor

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	empezar_siguiente_minijuego()
	
func empezar_siguiente_minijuego() -> void:
	juegoActual = qteEscena.instantiate()
	juegoActual.velocidad = velocidad
	juegoActual.terminado.connect(_on_minigame_finished)
	contenedor.add_child(juegoActual)
	
func _on_minigame_finished(success: bool) -> void:
	print("Resultado: ", success)
	
	juegoActual.queue_free()
	juegoActual = null
	
	await get_tree().create_timer(pausaBase/velocidad).timeout
	
	empezar_siguiente_minijuego()


#await get_tree().create_timer(0.5).timeout

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
