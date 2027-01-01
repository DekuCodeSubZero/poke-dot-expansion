@tool
class_name Pokemon
extends Resource

const MAPA_STATUS_PNG: Dictionary = {
	PokemonEnums.StatusID.STATUS_BURN: preload("res://graphics/ui/status/burn.png"),
	PokemonEnums.StatusID.STATUS_FREEZE: preload("res://graphics/ui/status/freeze.png"),
	PokemonEnums.StatusID.STATUS_PARALYSIS: preload("res://graphics/ui/status/paralysis.png"),
	PokemonEnums.StatusID.STATUS_POISON: preload("res://graphics/ui/status/poison.png"),
	PokemonEnums.StatusID.STATUS_TOXIC: preload("res://graphics/ui/status/badly_poisoned.png"),
	PokemonEnums.StatusID.STATUS_SLEEP: preload("res://graphics/ui/status/sleep.png"),
}

@export_group("Identidad")
@export var speciesID: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE
@export var nickname: String = ""
@export_range(1, 100) var level: int = 5
@export var exp: int = 0
@export var nature: PokemonEnums.NatureID = PokemonEnums.NatureID.NATURE_HARDY
@export var gender: int = PokemonEnums.MON_MALE
@export var isShiny: bool = false
@export var isEgg: bool = false
@export var abilityIndex: int = 0
@export var heldItem: ItemID.ID = ItemID.ID.ITEM_NONE
@export var ball: ItemID.ID = ItemID.ID.ITEM_POKE_BALL
@export_range(0, 255) var friendship: int = 50

@export_group("IVs y EVs")
@export_range(0, 31) var ivHP: int = 0
@export_range(0, 31) var ivAtk: int = 0
@export_range(0, 31) var ivDef: int = 0
@export_range(0, 31) var ivSpAtk: int = 0
@export_range(0, 31) var ivSpDef: int = 0
@export_range(0, 31) var ivSpeed: int = 0

@export_range(0, 252) var evHP: int = 0
@export_range(0, 252) var evAtk: int = 0
@export_range(0, 252) var evDef: int = 0
@export_range(0, 252) var evSpAtk: int = 0
@export_range(0, 252) var evSpDef: int = 0
@export_range(0, 252) var evSpeed: int = 0

@export_group("Combate y Estado")
@export var currentHP: int = 0
@export var status: PokemonEnums.StatusID = PokemonEnums.StatusID.STATUS_NONE
@export var statusTurns: int = 0
@export var moves: Array[MoveID.ID] = [
	MoveID.ID.MOVE_NONE,
	MoveID.ID.MOVE_NONE,
	MoveID.ID.MOVE_NONE,
	MoveID.ID.MOVE_NONE
]
@export var pp: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
@export var ppBonuses: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])

var maxHP: int = 1
var attack: int = 1
var defense: int = 1
var spAttack: int = 1
var spDefense: int = 1
var speed: int = 1

static func Crear(Especie: SpeciesID.ID, Nivel: int, EsShinyForzado: bool = false) -> Pokemon:
	var Mon: Pokemon = Pokemon.new()
	Mon.speciesID = Especie
	Mon.level = clampi(Nivel, 1, 100)
	var Datos: SpeciesData = Mon.ObtenerEspecieData()
	if Datos != null:
		Mon.exp = ExperienceTables.ExpParaNivel(Datos.growthRate, Mon.level)
		Mon.friendship = Datos.friendship
		Mon._GenerarGenero(Datos.genderRatio)
		Mon._AsignarMovimientosPorNivel(Datos)
	Mon.nature = (randi() % 25) as PokemonEnums.NatureID
	Mon.abilityIndex = randi() % 2
	Mon.isShiny = EsShinyForzado or (randi() % 4096 == 0)
	Mon.ivHP = randi() % 32
	Mon.ivAtk = randi() % 32
	Mon.ivDef = randi() % 32
	Mon.ivSpAtk = randi() % 32
	Mon.ivSpDef = randi() % 32
	Mon.ivSpeed = randi() % 32
	Mon.RecalcularStats(true)
	return Mon

func ObtenerEspecieData() -> SpeciesData:
	return SpeciesDT.ObtenerDatos(speciesID)

func ObtenerNombreVisible() -> String:
	if isEgg:
		return "Huevo"
	if not nickname.strip_edges().is_empty():
		return nickname
	var Datos: SpeciesData = ObtenerEspecieData()
	return Datos.speciesName if Datos != null else "???"

func ObtenerHabilidad() -> AbilityID.ID:
	var Datos: SpeciesData = ObtenerEspecieData()
	if Datos == null or Datos.abilities.is_empty():
		return AbilityID.ID.ABILITY_NONE
	var idx: int = clampi(abilityIndex, 0, Datos.abilities.size() - 1)
	var hab: AbilityID.ID = Datos.abilities[idx]
	if hab == AbilityID.ID.ABILITY_NONE:
		return Datos.abilities[0]
	return hab

func RecalcularStats(CurarAlMaximo: bool = false) -> void:
	var Datos: SpeciesData = ObtenerEspecieData()
	if Datos == null:
		return
	var ViejoMaxHP: int = maxHP
	if speciesID == SpeciesID.ID.SPECIES_SHEDINJA:
		maxHP = 1
	else:
		@warning_ignore("integer_division")
		maxHP = int(((2 * Datos.baseHP + ivHP + int(evHP / 4)) * level) / 100) + level + 10
	attack = _CalcularStat(Datos.baseAttack, ivAtk, evAtk, PokemonEnums.statID.STAT_ATK)
	defense = _CalcularStat(Datos.baseDefense, ivDef, evDef, PokemonEnums.statID.STAT_DEF)
	spAttack = _CalcularStat(Datos.baseSpAttack, ivSpAtk, evSpAtk, PokemonEnums.statID.STAT_SPATK)
	spDefense = _CalcularStat(Datos.baseSpDefense, ivSpDef, evSpDef, PokemonEnums.statID.STAT_SPDEF)
	speed = _CalcularStat(Datos.baseSpeed, ivSpeed, evSpeed, PokemonEnums.statID.STAT_SPEED)
	if CurarAlMaximo:
		currentHP = maxHP
	# ViejoMaxHP == 1: stats aún sin calcular (Pokémon cargado o duplicado), no es una subida de nivel.
	elif ViejoMaxHP > 1 and maxHP > ViejoMaxHP and currentHP > 0:
		currentHP = mini(maxHP, currentHP + (maxHP - ViejoMaxHP))
	else:
		currentHP = clampi(currentHP, 0, maxHP)

func _CalcularStat(Base: int, IV: int, EV: int, Stat: PokemonEnums.statID) -> int:
	@warning_ignore("integer_division")
	var Val: int = int(((2 * Base + IV + int(EV / 4)) * level) / 100) + 5
	return int(Val * NatureModifiers.Multiplicador(nature, Stat))

func _GenerarGenero(Ratio: int) -> void:
	if Ratio == PokemonEnums.MON_MALE:
		gender = PokemonEnums.MON_MALE
	elif Ratio == PokemonEnums.MON_FEMALE:
		gender = PokemonEnums.MON_FEMALE
	elif Ratio == PokemonEnums.MON_GENDERLESS:
		gender = PokemonEnums.MON_GENDERLESS
	else:
		gender = PokemonEnums.MON_FEMALE if (randi() % 256) < Ratio else PokemonEnums.MON_MALE

func _AsignarMovimientosPorNivel(Datos: SpeciesData) -> void:
	moves = [MoveID.ID.MOVE_NONE, MoveID.ID.MOVE_NONE, MoveID.ID.MOVE_NONE, MoveID.ID.MOVE_NONE]
	pp = PackedInt32Array([0, 0, 0, 0])
	var Aprendibles: Array[MoveID.ID] = []
	for Entrada: LearnsetEntry in Datos.levelUpLearnset:
		if Entrada != null and Entrada.nivel <= level and Entrada.moveID != MoveID.ID.MOVE_NONE:
			if not Aprendibles.has(Entrada.moveID):
				Aprendibles.append(Entrada.moveID)
	var Inicio: int = maxi(0, Aprendibles.size() - 4)
	for i in range(Inicio, Aprendibles.size()):
		var SlotIdx: int = i - Inicio
		var MoveId: MoveID.ID = Aprendibles[i]
		moves[SlotIdx] = MoveId
		var MoveInfo: MoveData = MoveDT.ObtenerDato(MoveId)
		pp[SlotIdx] = MoveInfo.pp if MoveInfo != null else 5

func EstaDebilitado() -> bool:
	return not isEgg and currentHP <= 0

func CurarCompleto() -> void:
	RecalcularStats(true)
	status = PokemonEnums.StatusID.STATUS_NONE
	statusTurns = 0
	for i in range(4):
		if moves[i] != MoveID.ID.MOVE_NONE:
			var MoveInfo: MoveData = MoveDT.ObtenerDato(moves[i])
			if MoveInfo != null:
				@warning_ignore("integer_division")
				pp[i] = MoveInfo.pp + int((MoveInfo.pp * ppBonuses[i]) / 5)
## Graficos
func ObtenerTexturaFrontal() -> Texture2D:
	if isEgg:
		return null
	var Datos: SpeciesData = ObtenerEspecieData()
	if Datos == null:
		return null
	if gender == PokemonEnums.MON_FEMALE:
		if isShiny:
			return Datos.frontShinyFem if Datos.frontShinyFem != null else Datos.frontShiny
		return Datos.frontNormalFem if Datos.frontNormalFem != null else Datos.frontNormal
	return Datos.frontShiny if  isShiny else Datos.frontNormal

func ObtenerTexturaTrasera() -> Texture2D:
	if isEgg:
		return null
	var Datos: SpeciesData = ObtenerEspecieData()
	if Datos == null:
		return null
	if gender == PokemonEnums.MON_FEMALE:
		if isShiny:
			return Datos.backShinyFem if Datos.backShinyFem != null else Datos.backShiny
		return Datos.backNormalFem if Datos.backNormalFem != null else Datos.backNormal
	return Datos.backShiny if isShiny else Datos.backNormal

func ObtenerIcono() -> Texture2D:
	if isEgg:
		return null
	var Datos: SpeciesData = ObtenerEspecieData()
	if Datos == null:
		return null
	if gender == PokemonEnums.MON_FEMALE and Datos.iconFem != null:
		return Datos.iconFem
	return Datos.icon

func AplicarGeneroALabel(Lbl: Label) -> void:
	if Lbl == null:
		return
	if Lbl.label_settings != null:
		Lbl.label_settings = Lbl.label_settings.duplicate()
	Lbl.modulate = Color.WHITE
	if isEgg:
		Lbl.text = ""
	elif gender == PokemonEnums.MON_FEMALE:
		Lbl.text = "♀"
		if Lbl.label_settings != null:
			Lbl.label_settings.font_color = Color(1.0, 0.35, 0.45, 1.0)
	elif gender == PokemonEnums.MON_MALE:
		Lbl.text = "♂"
		if Lbl.label_settings != null:
			Lbl.label_settings.font_color = Color(0.25, 0.55, 1.0, 1.0)
	else:
		Lbl.text = ""

func AplicarStatusASprite(Sprite: Sprite2D) -> void:
	if Sprite == null:
		return
	if MAPA_STATUS_PNG.has(status) and not isEgg:
		Sprite.texture = MAPA_STATUS_PNG[status]
		Sprite.visible = true
	else:
		Sprite.visible = false
