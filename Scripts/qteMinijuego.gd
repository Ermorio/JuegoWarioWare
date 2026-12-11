extends Minijuego

var acciones: Array = ["teclaW","teclaA","teclaS","teclaD"] #Las 4 acciones

#Para que en la pantalla no salga teclaW cffff
var letras: Dictionary = {
	"teclaW": "W",
	"teclaA": "A",
	"teclaS": "S",
	"teclaD": "D"
}

const TIEMPO_POR_TECLA: float = 0.2
const TIEMPO_BASE: float = 3.5

var secuencia: Array[String] = []
var indice: int = 0
var isDone: bool = false

@onready var label: Label = $Label
@onready var timer: Timer = $Timer
@onready var progress_bar: ProgressBar = $ProgressBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in calcular_cantidad():
		secuencia.append(acciones.pick_random())
	
	timer.wait_time = (TIEMPO_POR_TECLA * secuencia.size()) + (TIEMPO_BASE/velocidad)
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	progress_bar.max_value = timer.wait_time
	
	actualizar_texto()

func calcular_cantidad() -> int:
	return clampi(1 + int((velocidad - 1) * 2), 1, 5)
	
func actualizar_texto() -> void:
	var texto := ""
	for i in secuencia.size():
		if i < indice:
			texto += "_ "
		else:
			texto += letras[secuencia[i]] + " "
	label.text = texto

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	progress_bar.value = timer.time_left
	
func _unhandled_input(event: InputEvent) -> void: #La parte de pulsar la tecla
	if isDone: #Si ya a acabado no hace nada y sale del bucle
		return
		
	if event.is_action_pressed(secuencia[indice]): #Si pulsa la tecla buena sale del bucle
		indice += 1
		if indice >= secuencia.size():
			_end(true)
		else:
			actualizar_texto()
		return
	
	for accion in acciones: #Si pulsa cualquier otra tecla (por que si hubiese pulsado la buena ya habria salido)
		if event.is_action_pressed(accion):
			_end(false)
			return
			
func _on_timer_timeout() -> void:
	_end(false)
	
func _end(success: bool) -> void:
	if isDone:
		return
	isDone = true
	print(velocidad)
	timer.stop()
	terminado.emit(success)
