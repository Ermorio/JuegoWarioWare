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
@onready var pinchazo: AnimatedSprite2D = $Pinchazo

func calcular_pulsaciones() -> int:
	return clampi(PULSACIONES_BASE + int((velocidad - 1) * 3), PULSACIONES_BASE, MAX_PULSACIONES)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	accion = acciones.pick_random()
	necesarias = calcular_pulsaciones()
	
	resized.connect(colocar_sprite)
	
	pinchazo.animation_finished.connect(_on_pinchazo_animation_finish)
	
	timer.wait_time = (0.14 * necesarias) + (TIEMPO_BASE/velocidad)
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	barra_tiempo.max_value = timer.wait_time
	barra_progreso.max_value = necesarias
	
	actualizar_texto()
	
	colocar_sprite()
	
	pinchazo.stop()
	pinchazo.frame = 0

func actualizar_texto() -> void:
	label.text = letras[accion]+"! x "+ str(necesarias - pulsadas)

func _process(_delta: float) -> void:
	barra_tiempo.value = timer.time_left

func colocar_sprite() -> void:
	pinchazo.position = Vector2(size.x/2,size.y/2)
	
	var tamañoTex = pinchazo.sprite_frames.get_frame_texture(pinchazo.animation, pinchazo.frame)
	var tamañoTotal: float = size.y / tamañoTex.get_size().y
	
	pinchazo.scale = Vector2(tamañoTotal, tamañoTotal)
	
	if (accion == "teclaA"):
		pinchazo.flip_h = true
	else:
		pinchazo.flip_h = false

func _on_timer_timeout() -> void:
	_end(false)

func _on_pinchazo_animation_finish() -> void:
	pinchazo.stop()
	pinchazo.frame = 0

func _unhandled_input(event: InputEvent) -> void:
	if isDone:
		return
	if event.is_action_pressed(accion) and not event.is_echo():
		pinchazo_anim()
		pulsadas += 1
		barra_progreso.value = pulsadas
		
		pinchazo.stop()
		pinchazo.frame = 0
		pinchazo.play("default")
		
		if pulsadas >= necesarias:
			_end(true)

func pinchazo_anim() -> void:
	pinchazo.play()

func _end(success: bool) -> void:
	if isDone:
		return
	print(isDone)
	isDone = true
	timer.stop()
	terminado.emit(success)
# Called every frame. 'delta' is the elapsed time since the previous frame.
