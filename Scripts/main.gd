extends Control

var minijuegos: Array[PackedScene] = [
	preload("res://Escenas/control.tscn"),
	preload("res://Escenas/jeringuilla.tscn"),
	preload("uid://dc4ivfmt1iai7")
	]
	

const VIDAS_INICIALES: int = 4
const PULSO_INICIAL: int = 60
const PULSO_POR_VICTORIA: int = 40

var ultimaEscena: PackedScene = null

var vidas: int
var pulso: int

var juegoActual: Minijuego = null
var pausaBase: float = 1

@onready var contenedor: Node = $Contenedor
@onready var etiqueta_hud: Label = $EtiquetaHUD

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	vidas = VIDAS_INICIALES
	pulso = PULSO_INICIAL
	actualizarHUD()
	empezar_siguiente_minijuego()
	
func obtener_velocidad() -> float:
	return clampf(float(pulso) / PULSO_INICIAL / 4, 0.5, 5.0)
	
func actualizarHUD() -> void:
	etiqueta_hud.text = "Vidas: %d\nPulso: %d" % [vidas, pulso]

func empezar_siguiente_minijuego() -> void:
	print("Pulso: ", pulso, " | Velocidad: ", obtener_velocidad())
	var escena: PackedScene = minijuegos.pick_random()
	while escena == ultimaEscena and minijuegos.size() > 1:
		escena = minijuegos.pick_random()
	ultimaEscena = escena
	juegoActual = escena.instantiate()
	juegoActual.velocidad = obtener_velocidad()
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
	
	actualizarHUD()
	
	await get_tree().create_timer(pausaBase/obtener_velocidad()).timeout
	
	empezar_siguiente_minijuego()

func game_over() -> void:
	print("GAME OVER. Pulso final: ", pulso)
