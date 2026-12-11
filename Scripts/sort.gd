extends Minijuego

const pastilla = 1
const jarabe = 0

var cola: Array = []
var posicion = 0
var terminado_ya = false

@onready var label = $Label
@onready var barra_tiempo = $BarraTiempo
@onready var timer = $Timer

func _ready():
	var cantidad = clampi(5 + int(velocidad * 2), 5, 20)
	for i in cantidad:
		cola.append(randi() % 2)
	var tiempo_por_elemento = clampf(1.5 / velocidad, 0.45, 3.0)
	timer.wait_time = cantidad * tiempo_por_elemento
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
func mostrar_actual():
	label.text = str(cola[posicion])
func _process(_delta):
	barra_tiempo.value = timer.time_left
func _unhandled_input(event):
	if terminado_ya:
		return
	if event.is_echo():
		return
#Seguir con las variables

func _on_timer_timeout():
	terminar(false)
