extends CanvasLayer

signal TextoTerminado

const VELOCIDAD_TEXTO: float = 45.0
const VELOCIDAD_RAPIDA: float = 110.0

@onready var Caja: NinePatchRect = $NinePatchRect
@onready var TextoLabel: Label = $NinePatchRect/Text
@onready var Flecha: Sprite2D = $NinePatchRect/Arrow
@onready var CajaNombre: NinePatchRect = $BoxName
@onready var NombreLabel: Label = $BoxName/Text
var _Activo: bool = false
var _EsperandoConfirmacion: bool = false
var _TiempoFlecha: float = 0.0

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	Flecha.visible = false
	if CajaNombre != null:
		CajaNombre.visible = false
	if NombreLabel != null:
		NombreLabel.autowrap_mode = TextServer.AUTOWRAP_OFF

func EstaActivo() -> bool:
	return _Activo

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

func MostrarDialogo(Mensajes: Variant, NombreHablante: String = "", AutoCerrar: bool = false, MantenerAbierto: bool = false) -> void:
	var Lista: Array[String] = []
	if Mensajes is String:
		Lista.append(Mensajes)
	elif Mensajes is Array:
		for m in Mensajes:
			Lista.append(str(m))
	if Lista.is_empty():
		return
	_ConfigurarNombre(NombreHablante)
	_Activo = true
	visible = true
	for i: int in range(Lista.size()):
		var EsUltima: bool = (i == Lista.size() - 1)
		var EsperarTecla: bool = not ((AutoCerrar or MantenerAbierto) and EsUltima)
		await _EscribirPagina(Lista[i], EsperarTecla)
	if not MantenerAbierto:
		# Con await: si no, _Activo se apagaría un frame DESPUÉS de que el siguiente msgbox
		# del mismo evento ya lo hubiera encendido, y ese segundo cuadro no aceptaría teclas.
		await CerrarCaja()

func _ConfigurarNombre(Nombre: String) -> void:
	if CajaNombre == null or NombreLabel == null:
		return
	var Limpio: String = Nombre.strip_edges()
	if Limpio.is_empty():
		CajaNombre.visible = false
		return
	NombreLabel.text = Limpio
	CajaNombre.visible = true
	var Fuente: Font = NombreLabel.get_theme_font("font")
	var TamFuente: int = NombreLabel.get_theme_font_size("font_size")
	if NombreLabel.label_settings != null:
		if NombreLabel.label_settings.font != null:
			Fuente = NombreLabel.label_settings.font
		TamFuente = NombreLabel.label_settings.font_size
	var AnchoTexto: float = NombreLabel.get_theme_font("font").get_string_size(Limpio, HORIZONTAL_ALIGNMENT_LEFT, -1, NombreLabel.get_theme_font_size("font_size")).x
	var MargenHorizontal: float = CajaNombre.patch_margin_left + CajaNombre.patch_margin_right + 12.0
	CajaNombre.size.x = maxf(64.0, AnchoTexto + MargenHorizontal)

func _EscribirPagina(Texto: String, EsperarConfirmacion: bool = true) -> void:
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
	if EsperarConfirmacion:
		_EsperandoConfirmacion = true
		await  TextoTerminado

func CerrarCaja() -> void:
	visible = false
	if CajaNombre != null:
		CajaNombre.visible = false
	await get_tree().physics_frame
	_Activo = false
