extends Minijuego

var acciones: Array = ["teclaW","teclaA","teclaS","teclaD"] #Las 4 acciones

#Para que en la pantalla no salga teclaW cffff
var letras: Dictionary = {
	"teclaW": "W",
	"teclaA": "A",
	"teclaS": "S",
	"teclaD": "D"
}

var accionActual: String = ""
var isDone: bool = false

@onready var label: Label = $Label
@onready var timer: Timer = $Timer
@onready var progress_bar: ProgressBar = $ProgressBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	accionActual = acciones.pick_random()
	label.text = letras[accionActual]
	
	timer.wait_time = 4/velocidad
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	progress_bar.max_value = timer.wait_time


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	progress_bar.value = timer.time_left
	
func _unhandled_input(event: InputEvent) -> void: #La parte de pulsar la tecla
	if isDone: #Si ya a acabado no hace nada y sale del bucle
		return
		
	if event.is_action_pressed(accionActual): #Si pulsa la tecla buena sale del bucle
		_end(true)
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
