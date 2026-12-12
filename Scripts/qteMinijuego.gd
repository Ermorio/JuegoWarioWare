extends Minijuego

var acciones: Array = ["teclaW","teclaA","teclaS","teclaD"] #Las 4 acciones

#Para que en la pantalla no salga teclaW cffff
var letras: Dictionary = {
	"teclaW": "W",
	"teclaA": "A",
	"teclaS": "S",
	"teclaD": "D"
}

var frames: Dictionary = {
	"teclaW": 2,
	"teclaA": 1,
	"teclaS": 3,
	"teclaD": 4
}

const TIEMPO_POR_TECLA: float = 0.2
const TIEMPO_BASE: float = 30.5

var secuencia: Array[String] = []
var indice: int = 0
var isDone: bool = false
var pulsada: String

@onready var label: Label = $Label
@onready var timer: Timer = $Timer
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var animacion: AnimatedSprite2D = $Animacion
@onready var boton: AnimatedSprite2D = $Boton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	velocidad = 4
	for i in calcular_cantidad():
		secuencia.append(acciones.pick_random())
	
	timer.wait_time = (TIEMPO_POR_TECLA * secuencia.size()) + (TIEMPO_BASE/velocidad)
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	progress_bar.max_value = timer.wait_time
	
	actualizar_texto()
	
	animacion.position = Vector2(size.x/2,size.y/2)
	
	var tamañoTex = animacion.sprite_frames.get_frame_texture(animacion.animation, animacion.frame)
	var tamañoTotal: float = (size.y / tamañoTex.get_size().y)
	
	animacion.scale = Vector2(tamañoTotal, tamañoTotal)
	
	boton.position = Vector2((size.x/4)*3.4,(size.y/4))
	
	var tamañoTexboton = boton.sprite_frames.get_frame_texture(boton.animation, boton.frame)
	var tamañoTotalboton: float = ((size.y / tamañoTexboton.get_size().y)/4)
	
	boton.scale = Vector2(tamañoTotalboton, tamañoTotalboton)
	
	boton.frame = frames[secuencia[indice]] - 1

func calcular_cantidad() -> int:
	return clampi(1 + int((velocidad - 1) * 2), 1, 5)
	
func actualizar_texto() -> void:
	
	#boton.frame = frames[acciones]
	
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
		
	if event.is_action_pressed(secuencia[indice]):
		pulsada = secuencia[indice]
		animacion.frame = frames[pulsada]
		indice += 1
	if indice >= secuencia.size():
		_end(true)
	else:
		boton.frame = frames[secuencia[indice]] - 1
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
	await get_tree().create_timer(0.5).timeout
	animacion.frame = 5
	await get_tree().create_timer(0.5).timeout
	terminado.emit(success)
