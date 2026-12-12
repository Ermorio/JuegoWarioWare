extends Minijuego

var tecla_deahora = "teclaA"
var golpes_hecho = 0
var golpes_total = 8
var terminado_ya = false

@onready var label = $Label
@onready var timer = $Timer
@onready var barra_tiempo: ProgressBar = $BarraTiempo
@onready var barra_progreso = $BarraProgreso
@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	barra_progreso.max_value = golpes_total
	label.text = "A"
	timer.wait_time = 8 / velocidad
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	barra_tiempo.max_value = timer.wait_time
	
	animacion.position = Vector2(size.x/2,size.y/2)
	
	var tamañoTex = animacion.sprite_frames.get_frame_texture(animacion.animation, animacion.frame)
	var tamañoTotal: float = (size.y / tamañoTex.get_size().y)
	
	animacion.scale = Vector2(tamañoTotal, tamañoTotal)
	
func _unhandled_input(event):
	if terminado_ya:
		return
	if event.is_action_pressed(tecla_deahora):
		golpes_hecho += 1
		barra_progreso.value = golpes_hecho
		if tecla_deahora == "teclaA":
			tecla_deahora = "teclaD"
			label.text = "D"
			if animacion.frame == 2:
				animacion.frame = 1
			else:
				animacion.frame = 4
		else:
			tecla_deahora = "teclaA"
			label.text = "A"  
			animacion.frame = 2
		if golpes_hecho >= golpes_total:
			terminar(true)
			
func terminar(exito):
	terminado_ya = true
	if terminado_ya:
		animacion.frame = 3
	terminado.emit(exito)
	
func _on_timer_timeout():
	terminar(false)
	
func _process(_delta):
	barra_tiempo.value = timer.time_left
