extends Control

var minijuegos: Array[PackedScene] = [
	preload("res://Escenas/control.tscn"),
	preload("res://Escenas/jeringuilla.tscn"),
	preload("res://Escenas/Wake_him_up.tscn"),
	preload("res://Escenas/Caution.tscn"),
	preload("uid://dc4ivfmt1iai7"),
	preload("res://Escenas/Sort.tscn")
	]

signal estado_locura_cambiado(estado: int)

const LOCURA_MAX: float = 100
const LOCURA_POR_SEGUNDO: float = 0.1
const NUM_ESTADOS: int = 6
const REDUCCION_LOCURA: float = 25

const VIDAS_INICIALES: int = 4
const PULSO_INICIAL: int = 60
const PULSO_POR_VICTORIA: int = 100

const VIDA_PACIENTE_INICIAL: int = 100
var vidaPaciente: int

var ultimaEscena: PackedScene = null

var partesCuerpo: Array = ["Dedo","Mano","Brazo","Pierna","Pie","Dedo","Mano","Brazo","Pierna","Pie"]
var parteComida: String

var tweenSacudida: Tween

var valorCuerpo: Dictionary = {
	"Dedo": 5,
	"Mano": 10,
	"Brazo": 20,
	"Pierna": 20,
	"Pie": 10
}

const INICIO_EFECTO: Dictionary = {
	"borroso": 3,
	"filtro": 4,
	"distorsion": 5,
}

var intensidades: Dictionary = {"borroso": 0.0, "filtro": 0.0, "distorsion": 0.0}

var vidas: int
var pulso: int

var juegoActual: Minijuego = null
var pausaBase: float = 1

var locura: float = 0
var estadoLocura: int = 0
var botonPulsado: bool = false
var partidaActiva: bool  = true

@export var imagenesLocura: Array[Texture2D]

@onready var contenedor: Node = %Contenedor
@onready var etiqueta_hud: Label = %EtiquetaHUD
@onready var imagenes_locura: TextureRect = $VBoxContainer/ZonaInferior/ImagenesLocura
@onready var boton_comer: Button = %BotonComer
@onready var medico_de_polla: AnimatedSprite2D = %MedicoDePolla
@onready var hueco_doctor: Control = %HuecoDoctor
#El onready este es para las vidas
@onready var corazones: Array = %Corazones.get_children()
@onready var caja_corazones: Control = %Corazones
@onready var texto_imagenes: Sprite2D = $TextoImagenes
@onready var camara: Camera2D = %Camara
@onready var minijuego: TextureRect = $Minijuego
@onready var pantalla: ColorRect = %Pantalla

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	vidas = VIDAS_INICIALES
	pulso = PULSO_INICIAL
	vidaPaciente = VIDA_PACIENTE_INICIAL
	actualizarHUD()
	empezar_siguiente_minijuego()
	actualizar_imagen_locura()
	boton_comer.pressed.connect(_on_boton_pressed)
	colocar_sprite()
	print(medico_de_polla.sprite_frames.get_animation_names())
	medico_de_polla.play("estado_1")

func sacudir(intensidad: float, duracion: float) -> void:
	if tweenSacudida:
		tweenSacudida.kill()
	tweenSacudida = create_tween()
	var pasos: int = 8
	for i in pasos:
		var fuerza: float = intensidad * (1 - float(i) / pasos)
		var desplazamiento := Vector2(randf_range(-fuerza, fuerza), randf_range(-fuerza, fuerza))
		tweenSacudida.tween_property(camara, "offset", desplazamiento, duracion / pasos)
	tweenSacudida.tween_property(camara, "offset", Vector2.ZERO, 0.05)

func colocar_sprite() -> void:
	medico_de_polla.animation = "estado_1"
	medico_de_polla.position = hueco_doctor.size / 2.0
	var textura: Texture2D = medico_de_polla.sprite_frames.get_frame_texture(medico_de_polla.animation, 0)
	var factor: float = hueco_doctor.size.y / textura.get_height()
	if textura == null:
		push_warning("La animación '%s' no tiene frames" % medico_de_polla.animation)
		return
	medico_de_polla.scale = Vector2(1,1) * factor
	print("hueco size: ", hueco_doctor.size, " | pos: ", medico_de_polla.position, " | scale: ", medico_de_polla.scale, " | visible: ", medico_de_polla.visible, " | anim: ", medico_de_polla.animation)

func parte_cuerpo() -> void:
	parteComida = partesCuerpo.pick_random()
	if vidaPaciente <= 0:
		game_over()

func _on_boton_pressed() -> void:
	if not partidaActiva or botonPulsado:
		return
	botonPulsado = true
	reducir_vida_paciente()
	reducir_locura(-(valorCuerpo[parteComida] * 4))
	partesCuerpo.erase(parteComida)
	boton_comer.text = "Yummy!"

func reducir_vida_paciente() -> void:
	vidaPaciente = vidaPaciente - valorCuerpo[parteComida]
	actualizarHUD()
	if vidaPaciente <= 0:
		game_over()

func reducir_locura(cantidad: float) -> void:
	locura = clampf(locura + cantidad, 0.0, LOCURA_MAX)
	var nuevo: int = mini(int(locura / LOCURA_MAX * NUM_ESTADOS), NUM_ESTADOS - 1)
	if nuevo != estadoLocura:
		estadoLocura = nuevo
		estado_locura_cambiado.emit(estadoLocura)
		actualizar_imagen_locura()
	print(locura," ",cantidad)

func obtener_velocidad() -> float:
	return clampf(float(pulso) / PULSO_INICIAL / 4, 0.5, 5.0)
	
func actualizarHUD() -> void:
	etiqueta_hud.text = "Vidas: %d\nPulso: %d\nVida: %d" % [vidas, pulso, vidaPaciente]

func empezar_siguiente_minijuego() -> void:
	if not partidaActiva:
		return
	print("Pulso: ", pulso, " | Velocidad: ", obtener_velocidad())
	var escena: PackedScene = minijuegos.pick_random()
	while escena == ultimaEscena and minijuegos.size() > 1:
		escena = minijuegos.pick_random()
	ultimaEscena = escena
	juegoActual = escena.instantiate()
	juegoActual.velocidad = obtener_velocidad()
	juegoActual.terminado.connect(_minijuego_finalizado)
	#Para ocultar los corazones
	caja_corazones.visible = false
	contenedor.add_child(juegoActual)
	parte_cuerpo()
	boton_comer.text = parteComida
	botonPulsado = false

func _minijuego_finalizado(success: bool) -> void:
	caja_corazones.visible = true
	if success:
		pulso += PULSO_POR_VICTORIA
	else:
		vidas -= 1
		#Para perder los corazones
		corazones[vidas].perder()
		sacudir(10, 0.4)
	
	print("Resultado: ", success, " ", pulso, " ", vidas)
	
	juegoActual.queue_free()
	juegoActual = null
	
	if vidas <= 0:
		game_over()
		return
	
	actualizarHUD()
	
	await get_tree().create_timer((pausaBase / obtener_velocidad()) + 1).timeout
	
	empezar_siguiente_minijuego()

func game_over() -> void:
	print("GAME OVER. Pulso final: ", pulso)
	partidaActiva = false
	get_tree().change_scene_to_file("res://Escenas/menu.tscn")

func cambiar_locura(cantidad: float) -> void:
	locura = clampf(locura + (cantidad * pulso), 0.0, LOCURA_MAX)
	var nuevo: int = mini(int(locura / LOCURA_MAX * NUM_ESTADOS), NUM_ESTADOS - 1)
	if nuevo != estadoLocura:
		estadoLocura = nuevo
		estado_locura_cambiado.emit(estadoLocura)
		actualizar_imagen_locura()
	#print(locura," ",(cantidad*pulso))

func actualizar_imagen_locura() -> void:
	imagenes_locura.texture = imagenesLocura[estadoLocura]

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("PantallaCompleta"):
		var modo := DisplayServer.window_get_mode()
		if modo == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _process(delta: float) -> void:
	if not partidaActiva:
		return
	for efecto in INICIO_EFECTO:
		var inicio: int = INICIO_EFECTO[efecto]
		var objetivo: float = clampf(float(estadoLocura - inicio + 1) / (NUM_ESTADOS - inicio), 0, 0.5 )
		intensidades[efecto] = lerpf(intensidades[efecto], objetivo, 2 * delta)
		pantalla.material.set_shader_parameter(efecto, intensidades[efecto])
	cambiar_locura(LOCURA_POR_SEGUNDO * delta)
