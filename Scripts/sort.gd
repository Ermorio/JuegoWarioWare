extends Minijuego

const PASTILLA: int = 1
const JARABE: int = 0

var cola: Array[int] = []
var posicion: int = 0
var isDone: bool = false

@onready var label = $Label
@onready var barra_tiempo = $BarraTiempo
@onready var timer = $Timer

func _ready():
	var cantidad = clampi(5 + int(velocidad * 2), 5, 20)
	for i in cantidad:
		cola.append(randi_range(0, 1))
	var tiempo = (15 + 2*cantidad)
	print(cantidad)
	
	timer.wait_time = tiempo/velocidad
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	mostrar_actual()

func mostrar_actual():
	if cola[posicion] == 0:
		label.text = "PASTILLA"
	else:
		label.text = "JARABE"

func _process(_delta):
	barra_tiempo.value = timer.time_left

func _unhandled_input(event):
	if isDone or event.is_echo():
		return
	
	if event.is_action_pressed("teclaA"):
		responder(0)
	elif event.is_action_pressed("teclaD"):
		responder(1)
#Seguir con las variables

func responder(tipo: int) -> void:
	if tipo != cola[posicion]:
		_end(false)
		return
	posicion += 1
	if posicion == cola.size():
		_end(true)
	else:
		mostrar_actual()

func _on_timer_timeout():
	_end(false)

func _end(exito):
	label.text = "bien hecho"
	if isDone:
		return
	isDone = true
	terminado.emit(exito)
