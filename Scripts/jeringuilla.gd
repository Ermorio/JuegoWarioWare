extends Minijuego

const PULSACIONES_BASE: int = 6
const TIEMPO_BASE: float = 4
const MAX_PULSACIONES: int = 20

var acciones: Array = ["teclaA","teclaD"]

var letras: Dictionary = {
	"teclaA": "A",
	"teclaD": "D"
}

var accion

var necesarias: int
var pulsadas: int = 0
var isDone: bool = false

@onready var label: Label = $Label
@onready var barra_tiempo: ProgressBar = $BarraTiempo
@onready var barra_progreso: ProgressBar = $BarraProgreso
@onready var timer: Timer = $Timer

func calcular_pulsaciones() -> int:
	return clampi(PULSACIONES_BASE + int((velocidad - 1) * 3), PULSACIONES_BASE, MAX_PULSACIONES)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	accion = acciones.pick_random()
	necesarias = calcular_pulsaciones()
	
	timer.wait_time = (0.14 * necesarias) + (TIEMPO_BASE/velocidad)
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	barra_tiempo.max_value = timer.wait_time
	barra_progreso.max_value = necesarias
	
	actualizar_texto()
	
func actualizar_texto() -> void:
	label.text = letras[accion]+"! x "+ str(necesarias - pulsadas)

func _process(_delta: float) -> void:
	barra_tiempo.value = timer.time_left

func _on_timer_timeout() -> void:
	_end(false)

func _unhandled_input(event: InputEvent) -> void:
	if isDone:
		return
	if event.is_action_pressed(accion) and not event.is_echo():
		pulsadas += 1
		barra_progreso.value = pulsadas
		actualizar_texto()
		if pulsadas >= necesarias:
			_end(true)

func _end(success: bool) -> void:
	if isDone:
		return
	print(isDone)
	isDone = true
	timer.stop()
	terminado.emit(success)
# Called every frame. 'delta' is the elapsed time since the previous frame.
