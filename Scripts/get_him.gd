extends Minijuego

const VEL_JERINGA: float = 400 # px/s
const TIEMPO_BASE: float = 3
const TOLERANCIA_A_FALLO: float = 100
const MARGEN: float = 0.15

const ALTO_JERINGA: float = 0.4
const ALTO_PERSONA_INICIAL: float = 0.2
const ALTO_PERSONA_FINAL: float = 1

var isDone: bool = false

@onready var jeringuilla: Sprite2D = $Jeringuilla
@onready var pompis: Sprite2D = $Pompis
@onready var timer: Timer = $Timer
@onready var barra_tiempo: ProgressBar = $BarraTiempo



func _ready() -> void:
	print(TIEMPO_BASE)
	
	resized.connect(colocar_sprites)
	
	timer.wait_time = clampf(TIEMPO_BASE / velocidad + 0.15, 1, 3)
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	barra_tiempo.max_value = timer.wait_time
	
	colocar_sprites()

func colocar_sprites() -> void:
	var x_min: float = size.x * MARGEN
	var x_max: float = size.x * (1 - MARGEN)
	pompis.position.x = randf_range(x_min, x_max)
	pompis.position.y = size.y * 0.4
	pompis.scale = escala_para(pompis, ALTO_PERSONA_INICIAL)
	
	jeringuilla.position.x = size.x * 0.5
	jeringuilla.position.y = size.y * 0.65
	jeringuilla.scale = escala_para(jeringuilla, ALTO_JERINGA)

func _process(delta) -> void:
	if isDone:
		return

	var direccion: int = Input.get_axis("teclaA","teclaD")
	jeringuilla.position.x += direccion * VEL_JERINGA * delta * 2
	jeringuilla.position.x = clampf(jeringuilla.position.x, 0, size.x)
	
	var progreso: float = 1 - timer.time_left / timer.wait_time
	
	var fraccion: float = lerpf(ALTO_PERSONA_INICIAL, ALTO_PERSONA_FINAL, progreso)
	pompis.scale = escala_para(pompis, fraccion)
	
	barra_tiempo.value = timer.time_left
	

func _on_timer_timeout() -> void:
	var distancia: float = absf(jeringuilla.position.x - pompis.position.x)
	print("distancia: ", distancia, " | tolerancia: ", TOLERANCIA_A_FALLO, " | size.x: ", size.x)
	_end(distancia <= TOLERANCIA_A_FALLO)

func escala_para(sprite: Sprite2D, fraccion_alto: float) -> Vector2:
	var alto_textura: float = sprite.texture.get_height()
	return Vector2(1,1) * (fraccion_alto * size.y / alto_textura)

func _end(success: bool) -> void:
	if isDone:
		return
	isDone = true
	print(success)
	timer.stop()
	terminado.emit(success)
