extends Minijuego

var isDone = false

@onready var label = $Label
@onready var barra_tiempo = $BarraTiempo
@onready var timer = $Timer

func _ready():
	label.text = "CAUTION"
	
	timer.wait_time = 2.0
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
func _process(_delta):
	barra_tiempo.value = timer.time_left
	
func _unhandled_input(event):
	if isDone:
		return
	if event.is_pressed() and not event.is_echo():
		_end(false)
	
func _on_timer_timeout():
	_end(true)
	
func _end(exito):
	if isDone:
		return
	isDone = true
	timer.stop()
	terminado.emit(exito)
