extends Control

var qteEscena: PackedScene = preload("res://Escenas/control.tscn")

const VIDAS_INICIALES: int = 4
const PULSO_INICIAL: int = 20
const PULSO_POR_VICTORIA: int = 5

var vidas: int
var pulso: int

var juegoActual: Minijuego = null
var pausaBase: float = 1
var velocidad: float = 1

@onready var contenedor: Node = $Contenedor

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	vidas = VIDAS_INICIALES
	pulso = PULSO_INICIAL
	empezar_siguiente_minijuego()
	
func empezar_siguiente_minijuego() -> void:
	juegoActual = qteEscena.instantiate()
	juegoActual.velocidad = velocidad
	juegoActual.terminado.connect(_minijuego_finalizado)
	contenedor.add_child(juegoActual)
	
func _minijuego_finalizado(success: bool) -> void:
	
	if success:
		pulso += PULSO_POR_VICTORIA
	else:
		vidas -= 1
	
	print("Resultado: ", success, " ", pulso, " ", vidas)
	
	juegoActual.queue_free()
	juegoActual = null
	
	if vidas <= 0:
		game_over()
		return
	
	await get_tree().create_timer(pausaBase/velocidad).timeout
	
	empezar_siguiente_minijuego()

func game_over() -> void:
	print("GAME OVER. Pulso final: ", pulso)

#await get_tree().create_timer(0.5).timeout

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
