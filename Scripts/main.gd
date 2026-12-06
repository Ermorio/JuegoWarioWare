extends Control

var qteEscena: PackedScene = preload("res://Escenas/control.tscn")

const VIDAS_INICIALES: int = 4
const PULSO_INICIAL: int = 60
const PULSO_POR_VICTORIA: int = 5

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
	return clampf(float(pulso) / PULSO_INICIAL / 2, 0.5, 4.0)
	
func actualizarHUD() -> void:
	etiqueta_hud.text = "Vidas: %d\nPulso: %d" % [vidas, pulso]

func empezar_siguiente_minijuego() -> void:
	print("Pulso: ", pulso, " | Velocidad: ", obtener_velocidad())
	juegoActual = qteEscena.instantiate()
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

#await get_tree().create_timer(0.5).timeout

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
