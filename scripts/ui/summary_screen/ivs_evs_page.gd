class_name IvsEvsPage
extends SummaryPage

const TEXT_PAGE_NAME_M: Texture2D = preload("res://graphics/ui/summary_screen/ivs_evs_page/ivs_evs_page.png")
const TEXT_PAGE_BOX_M: Texture2D = preload("res://graphics/ui/summary_screen/ivs_evs_page/ivs_evs_box.png")
const TEXT_PAGE_NAME_F: Texture2D = preload("res://graphics/ui/summary_screen/ivs_evs_page/ivs_evs_page_f.png")
const TEXT_PAGE_BOX_F: Texture2D = preload("res://graphics/ui/summary_screen/ivs_evs_page/ivs_evs_box_f.png")
const TEXT_PAGE_NATURE_M: Texture2D = preload("res://graphics/ui/summary_screen/ivs_evs_page/ivs_evs_box_nature.png")
const TEXT_PAGE_NATURE_F: Texture2D = preload("res://graphics/ui/summary_screen/ivs_evs_page/ivs_evs_box_nature_f.png")

const NOMBRES_NATURALEZA: Array[String] = [
	"Fuerte", "Huraña", "Audaz", "Agitada", "Pícara",
	"Osada", "Dócil", "Plácida", "Agitada", "Floja",
	"Miedosa", "Activa", "Seria", "Alegre", "Ingenua",
	"Modesta", "Afable", "Mansa", "Tímida", "Alocada",
	"Serena", "Amable", "Grosera", "Cauta", "Rara"
]

const NOMBRES_STAT: Dictionary = {
	PokemonEnums.statID.STAT_ATK: "At",
	PokemonEnums.statID.STAT_DEF: "Def",
	PokemonEnums.statID.STAT_SPATK: "At. Esp",
	PokemonEnums.statID.STAT_SPDEF: "Def. Esp",
	PokemonEnums.statID.STAT_SPEED: "Vel",
}

@onready var PageName: Sprite2D = $PageName
@onready var IvsEvsBox: Sprite2D = $IvsEvsBox
@onready var HpIv: Label = $IvsEvsBox/HpIv
@onready var HpEv: Label = $IvsEvsBox/HpEv
@onready var AtkIv: Label = $IvsEvsBox/AtkIv
@onready var AtkEv: Label = $IvsEvsBox/AtkEv
@onready var DefIv: Label = $IvsEvsBox/DefIv
@onready var DefEv: Label = $IvsEvsBox/DefEv
@onready var SpAtkIv: Label = $IvsEvsBox/SpAtkIv
@onready var SpAtkEv: Label = $IvsEvsBox/SpAtkEv
@onready var SpDefIv: Label = $IvsEvsBox/SpDefIv
@onready var SpDefEv: Label = $IvsEvsBox/SpDefEv
@onready var SpeedIv: Label = $IvsEvsBox/SpeedIv
@onready var SpeedEv: Label = $IvsEvsBox/SpeedEv
@onready var TotalIv: Label = $IvsEvsBox/TotalIv
@onready var TotalEv: Label = $IvsEvsBox/TotalEv
@onready var IvsEvsNatureBox: Sprite2D = $IvsEvsNatureBox
@onready var NatureName: Label = $IvsEvsNatureBox/NatureName
@onready var StatSube: Label = $IvsEvsNatureBox/StatBuff
@onready var StatBaja: Label = $IvsEvsNatureBox/StatNerf

func AplicarTemaJugador() -> void:
	PageName.texture = GameData.TexturaPorGenero(TEXT_PAGE_NAME_M, TEXT_PAGE_NAME_F)
	IvsEvsBox.texture = GameData.TexturaPorGenero(TEXT_PAGE_BOX_M, TEXT_PAGE_BOX_F)
	IvsEvsNatureBox.texture = GameData.TexturaPorGenero(TEXT_PAGE_NATURE_M, TEXT_PAGE_NATURE_F)

func MostrarDatos(Mon: Pokemon) -> void:
	HpIv.text = str(Mon.ivHP)
	HpEv.text = str(Mon.evHP)
	AtkIv.text = str(Mon.ivAtk)
	AtkEv.text = str(Mon.evAtk)
	DefIv.text = str(Mon.ivDef)
	DefEv.text = str(Mon.evDef)
	SpAtkIv.text = str(Mon.ivSpAtk)
	SpAtkEv.text = str(Mon.evSpAtk)
	SpDefIv.text = str(Mon.ivSpDef)
	SpDefEv.text = str(Mon.evSpDef)
	SpeedIv.text = str(Mon.ivSpeed)
	SpeedEv.text = str(Mon.evSpeed)
	var SumaIV: int = Mon.ivHP + Mon.ivAtk + Mon.ivDef + Mon.ivSpAtk + Mon.ivSpDef + Mon.ivSpeed
	var SumaEV: int = Mon.evHP + Mon.evAtk + Mon.evDef + Mon.evSpAtk + Mon.evSpDef + Mon.evSpeed
	TotalIv.text = str(SumaIV)
	TotalEv.text = str(SumaEV)
	var NatIdx: int = clampi(int(Mon.nature), 0, NOMBRES_NATURALEZA.size() - 1)
	NatureName.text = NOMBRES_NATURALEZA[NatIdx]
	var SubeTxt: String = "Neutra"
	var BajaTxt: String = "Neutra"
	for Stat in NOMBRES_STAT.keys():
		var Mult: float = NatureModifiers.Multiplicador(Mon.nature, Stat)
		if Mult > 1.0:
			SubeTxt = "%s: ++" % NOMBRES_STAT[Stat]
		elif Mult < 1.0:
			BajaTxt = "%s: --" % NOMBRES_STAT[Stat]
	StatSube.text = SubeTxt
	StatBaja.text = BajaTxt
