class_name MovePage
extends SummaryPage

const TEXT_PAGE_NAME_M: Texture2D = preload("res://graphics/ui/summary_screen/move_page/move_page.png")
const TEXT_PAGE_BOX_M: Texture2D = preload("res://graphics/ui/summary_screen/move_page/move_box.png")
const TEXT_PAGE_NAME_F: Texture2D = preload("res://graphics/ui/summary_screen/move_page/move_page_f.png")
const TEXT_PAGE_BOX_F: Texture2D = preload("res://graphics/ui/summary_screen/move_page/move_box_f.png")

const TEX_CAT_PHYSICAL: Texture2D = preload("res://graphics/ui/summary_screen/physical.png")
const TEX_CAT_SPECIAL: Texture2D = preload("res://graphics/ui/summary_screen/special.png")
const TEX_CAT_STATUS: Texture2D = preload("res://graphics/ui/summary_screen/status.png")

const TEX_CAT_BOX_PHYSICAL: Texture2D = preload("res://graphics/ui/summary_screen/move_page/move_physical_box.png")
const TEX_CAT_BOX_SPECIAL: Texture2D = preload("res://graphics/ui/summary_screen/move_page/move_special_box.png")
const TEX_CAT_BOX_STATUS: Texture2D = preload("res://graphics/ui/summary_screen/move_page/move_status_box.png")

@onready var PageName: Sprite2D = $PageName
@onready var MoveBox: Sprite2D = $MoveBox
@onready var MoveSlots: Array[Node2D] = [
	$MoveBox/MoveSlots/Slot1,
	$MoveBox/MoveSlots/Slot2,
	$MoveBox/MoveSlots/Slot3,
	$MoveBox/MoveSlots/Slot4,
]
@onready var CursorSelected: Sprite2D = $MoveBox/CursorSelected
@onready var Cursor: Sprite2D = $MoveBox/Cursor
@onready var MovePower: Label = $MoveBox/MovePower
@onready var MoveAccuracy: Label = $MoveBox/MoveAccuracy
@onready var MoveType: Sprite2D = $MoveBox/MoveType
@onready var MoveCategory: Sprite2D = $MoveBox/MoveCategory
@onready var MonIcon: Sprite2D = $MoveBox/MonIcon
@onready var MoveDescription: Label = $MoveBox/MoveDescription

var _IndiceMove: int = 0
var _IndiceIntercambio: int = -1
var _TotalMoves: int = 0
var _TimerIcono: float = 0.0

func _ready() -> void:
	_OcultarDetallesInspeccion()

func AplicarTemaJugador() -> void:
	PageName.texture = GameData.TexturaPorGenero(TEXT_PAGE_NAME_M, TEXT_PAGE_NAME_F)
	MoveBox.texture = GameData.TexturaPorGenero(TEXT_PAGE_BOX_M, TEXT_PAGE_BOX_F)

func MostrarDatos(Mon: Pokemon) -> void:
	var MovesValidos: Array[MoveID.ID] = []
	var PPsValidos: Array[int] = []
	for i in range(Mon.moves.size()):
		if Mon.moves[i] != MoveID.ID.MOVE_NONE:
			MovesValidos.append(Mon.moves[i])
			PPsValidos.append(Mon.pp[i] if i < Mon.pp.size() else 0)
	for i in range(4):
		if i < MovesValidos.size():
			Mon.moves[i] = MovesValidos[i]
			Mon.pp[i] = PPsValidos[i]
		else:
			Mon.moves[i] = MoveID.ID.MOVE_NONE
			Mon.pp[i] = 0
	_TotalMoves = MovesValidos.size()
	for i in range(MoveSlots.size()):
		var Slot: Node2D = MoveSlots[i]
		if i >= _TotalMoves:
			Slot.visible = false
			continue
		Slot.visible = true
		var MoveId: MoveID.ID = MovesValidos[i]
		var MoveInfo: MoveData = MoveDT.ObtenerDato(MoveId)
		var CatBox: Sprite2D = Slot.get_node("CategoryBox")
		var TypeBox: Sprite2D = Slot.get_node("TypeBox")
		var MoveNameLbl: Label = TypeBox.get_node("MoveName")
		if MoveInfo != null:
			MoveNameLbl.text = MoveInfo.moveName
			CatBox.texture = _ObtenerCajaCategoria(MoveInfo.category)
			var TexTipoCaja: Texture2D = _CargarCajaTipo(MoveInfo.type)
			if TexTipoCaja != null:
				TypeBox.texture = TexTipoCaja
		else:
			MoveNameLbl.text = "---"
	MonIcon.texture = Mon.ObtenerIcono()
	MonIcon.visible = not Mon.isEgg
	_OcultarDetallesInspeccion()

func PuedeInspeccionar() -> bool:
	return _TotalMoves > 0

func EntrarInspeccion(Mon: Pokemon) -> void:
	_IndiceMove = 0
	_IndiceIntercambio = -1
	Cursor.visible = true
	CursorSelected.visible = false
	MonIcon.visible = true
	_MostrarDetalleMovimiento(Mon)

func ProcesarInspeccion(delta: float, Mon: Pokemon) -> bool:
	_TimerIcono += delta
	if _TimerIcono >= 0.1 and MonIcon.vframes > 1:
		_TimerIcono = 0.0
		MonIcon.frame = 1 - MonIcon.frame
	if Input.is_action_just_pressed("buttonUp"):
		_IndiceMove = wrapi(_IndiceMove - 1, 0, _TotalMoves)
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_MostrarDetalleMovimiento(Mon)
	elif Input.is_action_just_pressed("buttonDown"):
		_IndiceMove = wrapi(_IndiceMove + 1, 0, _TotalMoves)
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_MostrarDetalleMovimiento(Mon)
	elif Input.is_action_just_pressed("buttonA"):
		if _IndiceIntercambio == -1:
			if _TotalMoves > 1:
				_IndiceIntercambio = _IndiceMove
				CursorSelected.position = MoveSlots[_IndiceIntercambio].position
				CursorSelected.visible = true
				MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
		else:
			if _IndiceIntercambio != _IndiceMove:
				var TempMove: MoveID.ID = Mon.moves[_IndiceIntercambio]
				Mon.moves[_IndiceIntercambio] = Mon.moves[_IndiceMove]
				Mon.moves[_IndiceMove] = TempMove
				var TempPP: int = Mon.pp[_IndiceIntercambio]
				Mon.pp[_IndiceIntercambio] = Mon.pp[_IndiceMove]
				Mon.pp[_IndiceMove] = TempPP
				MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
			else:
				MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
			_IndiceIntercambio = -1
			CursorSelected.visible = false
			MostrarDatos(Mon)
			Cursor.visible = true
			_MostrarDetalleMovimiento(Mon)
	elif Input.is_action_just_pressed("buttonB"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		if _IndiceIntercambio != -1:
			_IndiceIntercambio = -1
			CursorSelected.visible = false
		else:
			_OcultarDetallesInspeccion()
			return false # Indica a SummaryScreen que salimos de inspección
	return true

func _MostrarDetalleMovimiento(Mon: Pokemon) -> void:
	Cursor.position = MoveSlots[_IndiceMove].position
	var MoveId: MoveID.ID = Mon.moves[_IndiceMove]
	var MoveInfo: MoveData = MoveDT.ObtenerDato(MoveId)
	if MoveInfo == null:
		return
	MovePower.visible = true
	MoveAccuracy.visible = true
	MoveType.visible = true
	MoveCategory.visible = true
	MoveDescription.visible = true
	MovePower.text = str(MoveInfo.power) if MoveInfo.power > 0 else "---"
	MoveAccuracy.text = str(MoveInfo.accuracy) if MoveInfo.accuracy > 0 else "---"
	MoveDescription.text = MoveInfo.description
	MoveCategory.texture = _ObtenerIconoCategoria(MoveInfo.category)
	var NombreTipo: String = str(PokemonEnums.TypeID.find_key(MoveInfo.type)).replace("TYPE_", "").to_lower()
	var RutaTipo: String = "res://graphics/ui/types/%s.png" % NombreTipo
	if ResourceLoader.exists(RutaTipo):
		MoveType.texture = load(RutaTipo)

func _OcultarDetallesInspeccion() -> void:
	Cursor.visible = false
	CursorSelected.visible = false
	MovePower.visible = false
	MoveAccuracy.visible = false
	MoveType.visible = false
	MoveCategory.visible = false
	MoveDescription.visible = false

func _ObtenerCajaCategoria(Cat: MoveEnums.Category) -> Texture2D:
	match Cat:
		MoveEnums.Category.PHYSICAL: return TEX_CAT_BOX_PHYSICAL
		MoveEnums.Category.SPECIAL: return TEX_CAT_BOX_SPECIAL
		_: return TEX_CAT_BOX_STATUS

func _ObtenerIconoCategoria(Cat: MoveEnums.Category) -> Texture2D:
	match Cat:
		MoveEnums.Category.PHYSICAL: return TEX_CAT_PHYSICAL
		MoveEnums.Category.SPECIAL: return TEX_CAT_SPECIAL
		_: return TEX_CAT_STATUS

func _CargarCajaTipo(Tipo: PokemonEnums.TypeID) -> Texture2D:
	var NombreTipo: String = str(PokemonEnums.TypeID.find_key(Tipo)).replace("TYPE_", "").to_lower()
	var Ruta: String = "res://graphics/ui/summary_screen/move_page/move_box_%s.png" % NombreTipo
	return load(Ruta) if ResourceLoader.exists(Ruta) else null
