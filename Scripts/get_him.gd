extends Minijuego

const VEL_JERINGA: float = 400 # px/s
const TIEMPO_BASE: float = 3
const ESCALA_INICIAL: float = 0.3
const ESCALA_FINAL: float = 4.5
const TOLERANCIA_A_FALLO: float = 65
const MARGEN: float = 0.15

var isDone: bool = false

var posicionPompis: float

@onready var jeringuilla: Sprite2D = $Jeringuilla
@onready var pompis: Sprite2D = $Pompis
@onready var timer: Timer = $Timer
@onready var barra_tiempo: ProgressBar = $BarraTiempo



func _ready() -> void:
	print(TIEMPO_BASE)
	var x_min: float = size.x * MARGEN
	var x_max: float = size.x * (1 - MARGEN)
	pompis.position.x = randf_range(x_min, x_max)
	pompis.position.y = size.y * 0.4
	
	posicionPompis = pompis.position.x - 95
	
	print(pompis.position.x," ",posicionPompis)

	jeringuilla.position.x = size.x * 0.5
	jeringuilla.position.y = size.y * 0.65
	
	pompis.scale = Vector2(1,1) * ESCALA_INICIAL
	
	timer.wait_time = clampf(TIEMPO_BASE / velocidad + 0.15, 0.9, 3)
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	barra_tiempo.max_value = timer.wait_time

func _process(delta) -> void:
	if isDone:
		return
	
	var direccion: int = Input.get_axis("teclaA","teclaD")
	jeringuilla.position.x += direccion * VEL_JERINGA * delta * 2
	jeringuilla.position.x = clampf(jeringuilla.position.x, 0, size.x)
	
	var progreso: float = 1 - timer.time_left / timer.wait_time
	pompis.scale = Vector2(1,1) * lerpf(ESCALA_INICIAL, ESCALA_FINAL, progreso)
	barra_tiempo.value = timer.time_left

func _on_timer_timeout() -> void:
	var distancia: float = absf(jeringuilla.position.x - posicionPompis)
	print("distancia: ", distancia, " | tolerancia: ", TOLERANCIA_A_FALLO, " | size.x: ", size.x)
	_end(distancia <= TOLERANCIA_A_FALLO)
	
func _end(success: bool) -> void:
	if isDone:
		return
	isDone = true
	print(success)
	timer.stop()
	terminado.emit(success)
