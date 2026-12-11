extends CanvasLayer

signal OpcionElegida(Indice: int)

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

func _process(delta: float) -> void:
	if not _Activo:
		return
	if Input.is_action_just_pressed("buttonUp"):
		_IndiceActual = posmod(_IndiceActual -1, _TotalOpciones)
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_ActualizarCursor()
	elif Input.is_action_just_pressed("buttonDown"):
		_IndiceActual = posmod(_IndiceActual + 1, _TotalOpciones)
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_ActualizarCursor()
	elif Input.is_action_just_pressed("buttonA"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
		_Cerrar(-1)

func MostrarOpciones(Opciones: Array, PermitirCancelar: bool = true, IndiceInicial: int = 0) -> int:
	if Opciones.is_empty():
		return -1
	for Lbl: Label in _Labels:
		Lbl.queue_free()
	_Labels.clear()
	_TotalOpciones = Opciones.size()
	for Op in Opciones:
		var Lbl: Label = Label.new()
		Lbl.text = str(Op)
		if DialogueBox != null and DialogueBox.TextoLabel != null:
			Lbl.label_settings = DialogueBox.TextoLabel.label_settings
		Lista.add_child(Lbl)
		_Labels.append(Lbl)
	visible = true
	await get_tree().process_frame
	var MargenH: float = Marco.patch_margin_left + Marco.patch_margin_right + 28.0
	var MargenV: float = Marco.patch_margin_top + Marco.patch_margin_bottom + 8.0
	Marco.size = Vector2(Lista.size.x + MargenH, Lista.size.y + MargenV)
	Marco.position = Vector2(480.0 - Marco.size.x, 232.0 - Marco.size.y + 4.0)
	_IndiceActual = clampi(IndiceInicial, 0, _TotalOpciones -1)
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
