extends Minijuego

var isDone = false
var pasoActual: int = 0
var xInicio: float = 0
var xFinal: float = 0

@onready var label = $Label
@onready var barra_tiempo = $BarraTiempo
@onready var timer = $Timer
@onready var paciente: AnimatedSprite2D = $Paciente
@onready var doctor: AnimatedSprite2D = $Doctor

func _ready():
	colocar_sprites()
	paciente.frame = 0
	label.text = "CAUTION"
	
	timer.wait_time = 2.0
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	

func colocar_sprites() -> void:
	paciente.position = Vector2(size.x/2,size.y/2)
	doctor.position = Vector2(size.x/4,size.y/4)
	xInicio = doctor.position.x
	xFinal = doctor.position.x * 2
	
	var tamañoTexPaciente = paciente.sprite_frames.get_frame_texture(paciente.animation, paciente.frame)
	var tamañoTotalPaciente: float = (size.y / tamañoTexPaciente.get_size().y) * 0.6
	var tamañoTexDoctor = doctor.sprite_frames.get_frame_texture(doctor.animation, doctor.frame)
	var tamañoTotalDoctor: float = (size.y / tamañoTexDoctor.get_size().y) * 0.3
	
	paciente.scale = Vector2(tamañoTotalPaciente, tamañoTotalPaciente)
	doctor.scale = Vector2(tamañoTotalDoctor, tamañoTotalDoctor)

func _process(_delta):
	barra_tiempo.value = timer.time_left
	var progreso: float = 1 - timer.time_left / timer.wait_time
	var paso: int = mini(int(progreso * 4), 4)
	if pasoActual != paso:
		pasoActual = paso
		avanzar_doctor()
	
func avanzar_doctor() -> void:
	doctor.frame = pasoActual
	doctor.position.x = xInicio + (xFinal - xInicio) * pasoActual / 4

func _unhandled_input(event):
	if isDone:
		return
	if event.is_pressed() and not event.is_echo():
		_end(false)
		paciente.frame = 1
	
func _on_timer_timeout():
	_end(true)
	
func _end(exito):
	if isDone:
		return
	isDone = true
	timer.stop()
	await get_tree().create_timer(1).timeout
	terminado.emit(exito)
