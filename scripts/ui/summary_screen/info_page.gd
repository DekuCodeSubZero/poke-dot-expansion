class_name InfoPage
extends SummaryPage

const TEXT_PAGE_NAME_M: Texture2D = preload("res://graphics/ui/summary_screen/info_page/info_page.png")
const TEXT_PAGE_BOX_M: Texture2D = preload("res://graphics/ui/summary_screen/info_page/info_box.png")
const TEXT_PAGE_NAME_F: Texture2D = preload("res://graphics/ui/summary_screen/info_page/info_page_f.png")
const TEXT_PAGE_BOX_F: Texture2D = preload("res://graphics/ui/summary_screen/info_page/info_box_f.png")

@onready var PageName: Sprite2D = $PageName
@onready var InfoBox: Sprite2D = $InfoBox
@onready var DexNumber: Label = $InfoBox/DexNumber
@onready var SpeciesName: Label = $InfoBox/SpecieName
@onready var Type1: Sprite2D = $InfoBox/Type1
@onready var Type2: Sprite2D = $InfoBox/Type2
@onready var TeraType: Sprite2D = $InfoBox/TeraType
@onready var OTname: Label = $InfoBox/OTname
@onready var IDnumber: Label = $InfoBox/IDnumber
@onready var ItemName: Label = $InfoBox/ItemName
@onready var NvOrigin: Label = $InfoBox/NvOrigin
@onready var MapNameOrigin: Label = $InfoBox/MapNameOrigin
@onready var AbilityName: Label = $InfoBox/AbilityName
@onready var AbilityDesc: Label = $InfoBox/AbilityDescription
@onready var IconItem: Sprite2D = $IconItem

func AplicarTemaJugador() -> void:
	PageName.texture = GameData.TexturaPorGenero(TEXT_PAGE_NAME_M, TEXT_PAGE_NAME_F)
	InfoBox.texture = GameData.TexturaPorGenero(TEXT_PAGE_BOX_M, TEXT_PAGE_BOX_F)
	GameData.AplicarSombraTema([AbilityName], false)

func MostrarDatos(Mon: Pokemon) -> void:
	var Datos: SpeciesData = Mon.ObtenerEspecieData()
	if Datos != null:
		DexNumber.text = "%04d" % Datos.natDexNum
		SpeciesName.text = Datos.speciesName
		Type1.texture = _CargarTexturaTipo(Datos.types[0])
		Type1.visible = (Type1.texture != null)
		if Datos.types[1] != PokemonEnums.TypeID.TYPE_NONE and Datos.types[1] != Datos.types[0]:
			Type2.texture = _CargarTexturaTipo(Datos.types[1])
			Type2.visible = (Type2.texture != null)
		else:
			Type2.visible = false
	else:
		DexNumber.text = "0000"
		SpeciesName.text = "???"
		Type1.visible = false
		Type2.visible = false
	var TipoTera: PokemonEnums.TypeID = Datos.types[0] if Datos != null else PokemonEnums.TypeID.TYPE_NORMAL
	TeraType.texture = _CargarTexturaTera(TipoTera)
	TeraType.visible = (TeraType.texture != null)
	if GameData != null and GameData.JugadorData != null:
		OTname.text = GameData.JugadorData.charName
		IDnumber.text = "%06d" % (GameData.JugadorData.PlayerID % 1000000)
	else:
		OTname.text = "Kael"
		IDnumber.text = "000000"
	if Mon.heldItem != ItemID.ID.ITEM_NONE:
		var ItemInfo: ItemData = ItemDT.ObtenerDatos(Mon.heldItem)
		ItemName.text = ItemInfo.itemName if ItemInfo != null else "Objeto"
		IconItem.texture = ItemInfo.iconPic if ItemInfo != null else null
		IconItem.visible = (IconItem.texture != null)
	else:
		ItemName.text = "Ninguno"
		IconItem.visible = false
	NvOrigin.text = "Nv. %d" % Mon.level
	MapNameOrigin.text = "De Prado Natal"
	var HabID: AbilityID.ID = Mon.ObtenerHabilidad()
	var HabInfo: AbilityData = AbilityDT.ObtenerDatos(HabID)
	if HabInfo != null:
		AbilityName.text = HabInfo.abilityName
		AbilityDesc.text = HabInfo.description
	else:
		AbilityName.text = "---"
		AbilityDesc.text = ""

func _CargarTexturaTipo(Tipo: PokemonEnums.TypeID) -> Texture2D:
	if Tipo == PokemonEnums.TypeID.TYPE_NONE:
		return null
	var NombreTipo: String = str(PokemonEnums.TypeID.find_key(Tipo)).replace("TYPE_", "").to_lower()
	var Ruta: String = "res://graphics/ui/types/%s.png" % NombreTipo
	return load(Ruta) if ResourceLoader.exists(Ruta) else null

func _CargarTexturaTera(Tipo: PokemonEnums.TypeID) -> Texture2D:
	if Tipo == PokemonEnums.TypeID.TYPE_NONE:
		return null
	var NombreTipo: String = str(PokemonEnums.TypeID.find_key(Tipo)).replace("TYPE_", "").to_lower()
	var Ruta: String = "res://graphics/ui/types/tera/%s.png" % NombreTipo
	return load(Ruta) if ResourceLoader.exists(Ruta) else null
