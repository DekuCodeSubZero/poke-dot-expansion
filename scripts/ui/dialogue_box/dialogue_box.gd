extends CanvasLayer

signal TextoTerminado

const VELOCIDAD_TEXTO: float = 45.0
const VELOCIDAD_RAPIDA: float = 110.0

@onready var Caja: NinePatchRect = $NinePatchRect
@onready var TextoLabel: Label = $NinePatchRect/Text
@onready var Flecha: Sprite2D = $NinePatchRect/Arrow
var _Activo: bool = false
var _EsperandoConfirmacion: bool = false
var _TiempoFlecha: float = 0.0

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	Flecha.visible = false

func _process(delta: float) -> void:
	if not _Activo:
		return
	if _EsperandoConfirmacion:
		Flecha.visible = true
		_TiempoFlecha += delta * 8.0
		Flecha.frame = int(_TiempoFlecha) % Flecha.hframes
		if Input.is_action_just_pressed("buttonA") or Input.is_action_just_pressed("buttonB"):
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
			_EsperandoConfirmacion = false
			Flecha.visible = false
			TextoTerminado.emit() 

func MostrarDialogo(Mensajes: Variant) -> void:
	var Lista: Array[String] = []
	if Mensajes is String:
		Lista.append(Mensajes)
	elif Mensajes is Array:
		for m in Mensajes:
			Lista.append(str(m))
	if Lista.is_empty():
		return
	_Activo = true
	visible = true
	for Linea: String in Lista:
		await _EscribirPagina(Linea)
	visible = false
	await get_tree().physics_frame
	_Activo = false

func _EscribirPagina(Texto: String) -> void:
	TextoLabel.text = Texto
	TextoLabel.visible_characters = 0
	Flecha.visible = false
	_EsperandoConfirmacion = false
	var TotalChar: int = TextoLabel.get_total_character_count()
	var CharsMostradas: float = 0.0
	await  get_tree().process_frame
	while int(CharsMostradas) < TotalChar:
		var Velocidad: float = VELOCIDAD_RAPIDA if (Input.is_action_pressed("buttonA") or Input.is_action_pressed("buttonB")) else  VELOCIDAD_TEXTO
		CharsMostradas += Velocidad * get_process_delta_time()
		TextoLabel.visible_characters = mini(int(CharsMostradas), TotalChar)
		await  get_tree().process_frame
	TextoLabel.visible_characters = -1
	_EsperandoConfirmacion = true
	await  TextoTerminado
