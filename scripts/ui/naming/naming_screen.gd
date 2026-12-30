class_name NamingScreen
extends Node2D

const TEX_KAEL: Texture2D = preload("res://graphics/obj_event/kael/normal.png")
const TEX_KAIDA: Texture2D = preload("res://graphics/obj_event/kaida/normal.png")
const COLUMNAS: int = 12
const FILAS_TECLADO: int = 3
const MAX_LETRAS: int = 10

const TABLA_MAYUS: Array[String] = [
	"A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L",
	"M", "N", "Ñ", "O", "P", "Q", "R", "S", "T", "U", "V", "W",
	"X", "Y", "Z", "Á", "É", "Í", "Ó", "Ú", "Ü", " ", "-", "."
]

const TABLA_MINUS: Array[String] = [
	"a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l",
	"m", "n", "ñ", "o", "p", "q", "r", "s", "t", "u", "v", "w",
	"x", "y", "z", "á", "é", "í", "ó", "ú", "ü", " ", "-", "."
]

const TABLA_OTROS: Array[String] = [
	"0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "!", "¡",
	"?", "¿", "(", ")", "/", ":", ";", ",", "'", "\"", "&", "@",
	"#", "%", "+", "-", "*", "=", "<", ">", "♂", "♀", "♥", "★"
]

enum ModoTeclado { MAYUS = 0, MINUS = 1, OTROS = 2 }

@onready var _Ow: AnimatedSprite2D = $Cabecera/Ow
@onready var _IconMon: Sprite2D = $Cabecera/IconMon
@onready var _Pregunta: Label = $Cabecera/Pregunta
@onready var _SlotsNombre: Array[Node] = $Cabecera/Slots.get_children()
@onready var _BotonesInferiores: Array[Node] = $BarraInferior.get_children()
@onready var _Teclas: Array[Node] = $Teclado.get_children()
@onready var _Cursor: Sprite2D = $Cursor

var _ModoActual: ModoTeclado = ModoTeclado.MAYUS
var _Columna: int = 0
var _Fila: int = 0 # 0..2 = Teclado, 3 = BarraInferior
var _TextoEscrito: String = ""
var _NombrePorDefecto: String = "Kael"
var _Confirmado: bool = false

func _ready() -> void:
	_ConfigurarGraficoCabecera()
	_CargarTabla(ModoTeclado.MAYUS)
	_ActualizarSlotsNombre()
	_ActualizarCursor()

func _ConfigurarGraficoCabecera() -> void:
	if GameData.JugadorData != null:
		_NombrePorDefecto = GameData.JugadorData.charName
		if _Ow != null and _Ow.sprite_frames != null:
			var EsChica: bool = (GameData.JugadorData.PlayerGender == PlayerData.PlayerGenderID.FEMALE)
			var TexActual: Texture2D = TEX_KAIDA if EsChica else TEX_KAEL
			var FramesNuevos: SpriteFrames = _Ow.sprite_frames.duplicate(true)
			for AnimName in FramesNuevos.get_animation_names():
				for i in range(FramesNuevos.get_frame_count(AnimName)):
					var Atlas := FramesNuevos.get_frame_texture(AnimName, i) as AtlasTexture
					if Atlas != null:
						var Copia := Atlas.duplicate() as AtlasTexture
						Copia.atlas = TexActual
						FramesNuevos.set_frame(AnimName, i, Copia)
			_Ow.sprite_frames = FramesNuevos
	if _Ow != null:
		_Ow.play("WalkDown")

func _process(_delta: float) -> void:
	if _Confirmado:
		return
	if Input.is_action_just_pressed("buttonLeft"):
		_MoverHorizontal(-1)
	elif Input.is_action_just_pressed("buttonRight"):
		_MoverHorizontal(1)
	elif Input.is_action_just_pressed("buttonUp"):
		_MoverVertical(-1)
	elif Input.is_action_just_pressed("buttonDown"):
		_MoverVertical(1)
	elif Input.is_action_just_pressed("buttonA"):
		_PresionarAceptar()
	elif Input.is_action_just_pressed("buttonB"):
		_BorrarCaracter()
	elif Input.is_action_just_pressed("buttonSelect"):
		_CiclarModo()
	elif Input.is_action_just_pressed("buttonStart"):
		_Fila = FILAS_TECLADO
		_Columna = 4
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_ActualizarCursor()

func _MoverHorizontal(dir: int) -> void:
	var MaxCols: int = _BotonesInferiores.size() if _Fila == FILAS_TECLADO else COLUMNAS
	_Columna = wrapi(_Columna + dir, 0, MaxCols)
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
	_ActualizarCursor()

func _MoverVertical(dir: int) -> void:
	var FilaAnterior: int = _Fila
	_Fila = wrapi(_Fila + dir, 0, FILAS_TECLADO + 1)
	if _Fila == FILAS_TECLADO and FilaAnterior != FILAS_TECLADO:
		_Columna = clampi(int(round(float(_Columna) / float(COLUMNAS - 1) * float(_BotonesInferiores.size() - 1))), 0, _BotonesInferiores.size() - 1)
	elif _Fila != FILAS_TECLADO and FilaAnterior == FILAS_TECLADO:
		_Columna = clampi(int(round(float(_Columna) / float(_BotonesInferiores.size() - 1) * float(COLUMNAS - 1))), 0, COLUMNAS - 1)
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
	_ActualizarCursor()

func _ActualizarCursor() -> void:
	var Objetivo: Node2D = null
	if _Fila == FILAS_TECLADO:
		Objetivo = _BotonesInferiores[_Columna] as Node2D
		_Cursor.visible = false
		for i in range(_BotonesInferiores.size()):
			_BotonesInferiores[i].modulate = Color.WHITE if i == _Columna else Color(0.7, 0.7, 0.7, 1.0)
	else:
		var IndiceTecla: int = _Fila * COLUMNAS + _Columna
		Objetivo = _Teclas[IndiceTecla] as Node2D
		_Cursor.visible = true
		_Cursor.position = Objetivo.position
		for Btn in _BotonesInferiores:
			Btn.modulate = Color.WHITE

func _CargarTabla(NuevoModo: ModoTeclado) -> void:
	_ModoActual = NuevoModo
	var Tabla: Array[String]
	match _ModoActual:
		ModoTeclado.MAYUS: Tabla = TABLA_MAYUS
		ModoTeclado.MINUS: Tabla = TABLA_MINUS
		ModoTeclado.OTROS: Tabla = TABLA_OTROS
	for i in range(_Teclas.size()):
		var Lbl: Label = _Teclas[i].get_node("BG/Label") as Label
		if Lbl != null and i < Tabla.size():
			Lbl.text = Tabla[i]

func _CiclarModo() -> void:
	var Siguiente: ModoTeclado = wrapi(int(_ModoActual) + 1, 0, 3) as ModoTeclado
	_CargarTabla(Siguiente)
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_NAMING_TAB_SWAP_END)

func _PresionarAceptar() -> void:
	if _Fila < FILAS_TECLADO:
		var IndiceTecla: int = _Fila * COLUMNAS + _Columna
		var Lbl: Label = _Teclas[IndiceTecla].get_node("BG/Label") as Label
		_AgregarCaracter(Lbl.text)
		return
	match _Columna:
		0:
			_CargarTabla(ModoTeclado.MAYUS)
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_NAMING_TAB_SWAP_END)
		1:
			_CargarTabla(ModoTeclado.MINUS)
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_NAMING_TAB_SWAP_END)
		2:
			_CargarTabla(ModoTeclado.OTROS)
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_NAMING_TAB_SWAP_END)
		3:
			_BorrarCaracter()
		4:
			_ConfirmarNombre()

func _AgregarCaracter(Caracter: String) -> void:
	if _TextoEscrito.length() >= MAX_LETRAS:
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_BUZZER)
		return
	_TextoEscrito += Caracter
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
	_ActualizarSlotsNombre()
	if _TextoEscrito.length() == 1 and _ModoActual == ModoTeclado.MAYUS:
		_CargarTabla(ModoTeclado.MINUS)

func _BorrarCaracter() -> void:
	if _TextoEscrito.is_empty():
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_BUZZER)
		return
	_TextoEscrito = _TextoEscrito.substr(0, _TextoEscrito.length() - 1)
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
	_ActualizarSlotsNombre()
	if _TextoEscrito.is_empty() and _ModoActual == ModoTeclado.MINUS:
		_CargarTabla(ModoTeclado.MAYUS)

func _ActualizarSlotsNombre() -> void:
	for i in range(_SlotsNombre.size()):
		var Lbl: Label = _SlotsNombre[i].get_node("Slot/Char") as Label
		if Lbl != null:
			Lbl.text = _TextoEscrito[i] if i < _TextoEscrito.length() else ""

func _ConfirmarNombre() -> void:
	_Confirmado = true
	set_process(false)
	var NombreFinal: String = _TextoEscrito.strip_edges()
	if NombreFinal.is_empty():
		NombreFinal = _NombrePorDefecto
	GameData.ConfigurarNombre(NombreFinal)
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_NAMING_CONFIRM)
	FadeScreen.CambiarEscena("res://scenes/game/game_start.tscn", 0.4, Color.WHITE)
