extends Minijuego

var terminado_ya = false

@onready var label = $Label
@onready var barra_tiempo = $BarraTiempo
@onready var timer = $Timer

func _ready():
	label.text = "CAUTION"
	
	timer.wait_time = 3.0 + velocidad
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
func _process(_delta):
	barra_tiempo.value = timer.time_left
	
func _unhandled_input(event):
	if terminado_ya:
		return
	if event.is_pressed() and not event.is_echo():
		terminar(false)
	
func _on_timer_timeout():
	terminar(true)
	
func terminar(exito):
	if terminado_ya:
		return
	terminado_ya = true
	timer.stop()
	terminado.emit(exito)
