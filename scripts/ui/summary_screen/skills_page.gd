class_name SkillsPage
extends SummaryPage

const TEXT_PAGE_NAME_M: Texture2D = preload("res://graphics/ui/summary_screen/skills_page/skills_page.png")
const TEXT_PAGE_BOX_M: Texture2D = preload("res://graphics/ui/summary_screen/skills_page/skills_box.png")
const TEXT_PAGE_NAME_F: Texture2D = preload("res://graphics/ui/summary_screen/skills_page/skills_page_f.png")
const TEXT_PAGE_BOX_F: Texture2D = preload("res://graphics/ui/summary_screen/skills_page/skills_box_f.png")
const TEXT_PAGE_HIDDEN_POWER_M: Texture2D = preload("res://graphics/ui/summary_screen/skills_page/skills_hidden_power.png")
const TEXT_PAGE_HIDDEN_POWER_F: Texture2D = preload("res://graphics/ui/summary_screen/skills_page/skills_hidden_power_f.png")

const HPBAR_X: float = -35.0
const EXPBAR_X: float = -35.0

@onready var PageName: Sprite2D = $PageName
@onready var SkillsBox: Sprite2D = $SkillsBox
@onready var SkillsHiddenPower: Sprite2D = $SkillsHiddenPower
@onready var HPbar: Sprite2D = $SkillsBox/HPbar
@onready var HPnumber: Label = $SkillsBox/HPnumber
@onready var AtkNumber: Label = $SkillsBox/AtkNumber
@onready var DefNumber: Label = $SkillsBox/DefNumber
@onready var AtkSpNumber: Label = $SkillsBox/AtkSpNumber
@onready var DefSpNumber: Label = $SkillsBox/DefSpNumber
@onready var SpeedNumber: Label = $SkillsBox/SpeedNumber
@onready var ExpNumber: Label = $SkillsBox/ExpNumber
@onready var ExpBar: Sprite2D = $SkillsBox/ExpBar
@onready var ExpNextNv: Label = $SkillsBox/ExpNextNv
@onready var TypeHidden: Sprite2D = $SkillsHiddenPower/TypeHidden

func AplicarTemaJugador() -> void:
	PageName.texture = GameData.TexturaPorGenero(TEXT_PAGE_NAME_M, TEXT_PAGE_NAME_F)
	SkillsBox.texture = GameData.TexturaPorGenero(TEXT_PAGE_BOX_M, TEXT_PAGE_BOX_F)
	SkillsHiddenPower.texture = GameData.TexturaPorGenero(TEXT_PAGE_HIDDEN_POWER_M, TEXT_PAGE_HIDDEN_POWER_F)

func MostrarDatos(Mon: Pokemon) -> void:
	Mon.RecalcularStats(false)
	HPnumber.text = "%d/%d" % [Mon.currentHP, Mon.maxHP]
	AtkNumber.text = str(Mon.attack)
	DefNumber.text = str(Mon.defense)
	AtkSpNumber.text = str(Mon.spAttack)
	DefSpNumber.text = str(Mon.spDefense)
	SpeedNumber.text = str(Mon.speed)
	ExpNumber.text = _FormatearMiles(Mon.exp)
	var RatioHP: float = float(Mon.currentHP) / float(maxi(1, Mon.maxHP))
	_AjustarBarraCentrada(HPbar, HPBAR_X, RatioHP)
	HPbar.frame = 0 if RatioHP > 0.5 else (1 if RatioHP > 0.2 else 2)
	var Datos: SpeciesData = Mon.ObtenerEspecieData()
	if Datos != null and Mon.level < 100:
		var ExpNivelActual: int = ExperienceTables.ExpParaNivel(Datos.growthRate, Mon.level)
		var ExpSiguiente: int = ExperienceTables.ExpParaNivel(Datos.growthRate, Mon.level + 1)
		var Faltante: int = maxi(0, ExpSiguiente - Mon.exp)
		var RangoNivel: int = maxi(1, ExpSiguiente - ExpNivelActual)
		var ProgresoExp: float = float(Mon.exp - ExpNivelActual) / float(RangoNivel)
		ExpNextNv.text = str(Faltante)
		_AjustarBarraCentrada(ExpBar, EXPBAR_X, ProgresoExp)
	else:
		ExpNextNv.text = "0"
		_AjustarBarraCentrada(ExpBar, EXPBAR_X, 0.0)
	var TipoPO: PokemonEnums.TypeID = _CalcularTipoPoderOculto(Mon)
	var NombreTipo: String = str(PokemonEnums.TypeID.find_key(TipoPO)).replace("TYPE_", "").to_lower()
	var RutaTipo: String = "res://graphics/ui/types/%s.png" % NombreTipo
	if ResourceLoader.exists(RutaTipo):
		TypeHidden.texture = load(RutaTipo)

func _AjustarBarraCentrada(Barra: Sprite2D, PosXBase: float, Ratio: float) -> void:
	if Barra == null or Barra.texture == null:
		return
	var Ancho: float = float(Barra.texture.get_width()) / Barra.hframes
	var R: float = clampf(Ratio, 0.0, 1.0)
	if R > 0.0:
		R = maxf(R, 1.0 / Ancho)
	Barra.scale.x = R
	Barra.position.x = PosXBase - Ancho * (1.0 - R) * 0.5

func _CalcularTipoPoderOculto(Mon: Pokemon) -> PokemonEnums.TypeID:
	const TIPOS_PO: Array[PokemonEnums.TypeID] = [
		PokemonEnums.TypeID.TYPE_FIGHTING, PokemonEnums.TypeID.TYPE_FLYING,
		PokemonEnums.TypeID.TYPE_POISON, PokemonEnums.TypeID.TYPE_GROUND,
		PokemonEnums.TypeID.TYPE_ROCK, PokemonEnums.TypeID.TYPE_BUG,
		PokemonEnums.TypeID.TYPE_GHOST, PokemonEnums.TypeID.TYPE_STEEL,
		PokemonEnums.TypeID.TYPE_FIRE, PokemonEnums.TypeID.TYPE_WATER,
		PokemonEnums.TypeID.TYPE_GRASS, PokemonEnums.TypeID.TYPE_ELECTRIC,
		PokemonEnums.TypeID.TYPE_PSYCHIC, PokemonEnums.TypeID.TYPE_ICE,
		PokemonEnums.TypeID.TYPE_DRAGON, PokemonEnums.TypeID.TYPE_DARK,
	]
	var Bits: int = (
		(Mon.ivHP & 1)
		+ ((Mon.ivAtk & 1) * 2)
		+ ((Mon.ivDef & 1) * 4)
		+ ((Mon.ivSpeed & 1) * 8)
		+ ((Mon.ivSpAtk & 1) * 16)
		+ ((Mon.ivSpDef & 1) * 32)
	)
	@warning_ignore("integer_division")
	var Indice: int = int((Bits * 15) / 63)
	return TIPOS_PO[clampi(Indice, 0, TIPOS_PO.size() - 1)]

func _FormatearMiles(Valor: int) -> String:
	var Txt: String = str(Valor)
	var Resultado: String = ""
	var Contador: int = 0
	for i in range(Txt.length() - 1, -1, -1):
		if Contador > 0 and Contador % 3 == 0:
			Resultado = "," + Resultado
		Resultado = Txt[i] + Resultado
		Contador += 1
	return Resultado
