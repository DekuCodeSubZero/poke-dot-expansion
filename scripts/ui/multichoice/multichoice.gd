extends CanvasLayer

signal OpcionElegida(Indice: int)

const MARGEN_IZQ_LISTA: float = 28.0
const MARGEN_SUP_LISTA: float = 12.0
const MARGEN_DER_MARCO: float = 18.0
const MARGEN_INF_MARCO: float = 12.0

@onready var Marco: NinePatchRect = $Marco
@onready var Lista: VBoxContainer = $Marco/Lista
@onready var Cursor: Sprite2D = $Marco/Cursor

var _Activo: bool = false
var _IndiceActual: int = 0
var _TotalOpciones: int = 0
var _PermiteCancelar: bool = true
var _Labels: Array[Label] = []

func _ready() -> void:
	layer = 105
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	Lista.position = Vector2(MARGEN_IZQ_LISTA, MARGEN_SUP_LISTA)

func _process(_delta: float) -> void:
	if not _Activo:
		return
	if Input.is_action_just_pressed("buttonUp"):
		_IndiceActual = posmod(_IndiceActual - 1, _TotalOpciones)
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_ActualizarCursor()
	elif Input.is_action_just_pressed("buttonDown"):
		_IndiceActual = posmod(_IndiceActual + 1, _TotalOpciones)
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_ActualizarCursor()
	elif Input.is_action_just_pressed("buttonA"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
		_Cerrar(_IndiceActual) # <-- Devuelve el índice seleccionado, no -1
	elif _PermiteCancelar and Input.is_action_just_pressed("buttonB"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		_Cerrar(-1)

func MostrarOpciones(Opciones: Array, PermitirCancelar: bool = true, IndiceInicial: int = 0) -> int:
	return await MostrarOpcionesEn(Opciones, Vector2(-1, -1), PermitirCancelar, IndiceInicial)

func MostrarOpcionesEn(Opciones: Array, Posicion: Vector2, PermitirCancelar: bool = true, IndiceInicial: int = 0) -> int:
	if Opciones.is_empty():
		return -1
	for Lbl: Label in _Labels:
		Lista.remove_child(Lbl)
		Lbl.queue_free()
	_Labels.clear()
	Lista.size = Vector2.ZERO
	Lista.position = Vector2(MARGEN_IZQ_LISTA, MARGEN_SUP_LISTA)
	_TotalOpciones = Opciones.size()
	for Op in Opciones:
		var Lbl: Label = Label.new()
		Lbl.text = str(Op)
		if DialogueBox != null and DialogueBox.TextoLabel != null:
			Lbl.label_settings = DialogueBox.TextoLabel.label_settings
		Lista.add_child(Lbl)
		_Labels.append(Lbl)
	await get_tree().process_frame
	visible = true
	var TamLista: Vector2 = Lista.get_combined_minimum_size()
	var AnchoMarco: float = maxf(64.0, MARGEN_IZQ_LISTA + TamLista.x + MARGEN_DER_MARCO)
	var AltoMarco: float = maxf(40.0, MARGEN_SUP_LISTA + TamLista.y + MARGEN_INF_MARCO)
	Marco.size = Vector2(AnchoMarco, AltoMarco)
	if Posicion != Vector2(-1, -1):
		Marco.position = Posicion
	else:
		Marco.position = Vector2(480.0 - AnchoMarco, 232.0 - AltoMarco + 4.0)
	_IndiceActual = clampi(IndiceInicial, 0, _TotalOpciones - 1)
	_PermiteCancelar = PermitirCancelar
	_ActualizarCursor()
	_Activo = true
	var Resultado: int = await OpcionElegida
	await get_tree().physics_frame
	return Resultado

func _ActualizarCursor() -> void:
	if Cursor == null or _IndiceActual < 0 or _IndiceActual >= _Labels.size():
		return
	var Objetivo: Label = _Labels[_IndiceActual]
	Cursor.position = Vector2(18.0, Lista.position.y + Objetivo.position.y + Objetivo.size.y * 0.5)

func _Cerrar(Resultado: int) -> void:
	_Activo = false
	visible = false
	OpcionElegida.emit(Resultado)
