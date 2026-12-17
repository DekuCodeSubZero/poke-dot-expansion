@tool
class_name SpeciesData
extends Resource

@export var id: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE
@export_range(0, 255) var baseHP: int = 0
@export_range(0, 255) var baseAttack: int = 0
@export_range(0, 255) var baseDefense: int = 0
@export_range(0, 255) var baseSpeed: int = 0
@export_range(0, 255) var baseSpAttack: int = 0
@export_range(0, 255) var baseSpDefense: int = 0
@export var types: Array[PokemonEnums.TypeID]
@export_range(0, 255) var catchRate: int = 255
@export var forceTeraType: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var expYield: int = 0
@export_range(0, 3) var evYieldHP: int = 0
@export_range(0, 3) var evYieldAttack: int = 0
@export_range(0, 3) var evYieldDefense: int = 0
@export_range(0, 3) var evYieldSpeed: int = 0
@export_range(0, 3) var evYieldSpAttack: int = 0
@export_range(0, 3) var evYieldSpDefense: int = 0
@export var itemCommon: ItemID.ID = ItemID.ID.ITEM_NONE
@export var itemRare: ItemID.ID = ItemID.ID.ITEM_NONE
@export_range(0, 255) var genderRatio: int = 0
@export_range(0, 255) var eggCycles: int = 0
@export_range(0, 255) var friendship: int = 50
@export var growthRate: PokemonEnums.GrowthRateID = PokemonEnums.GrowthRateID.GROWTH_MEDIUM_SLOW
@export var eggGroups: Array[PokemonEnums.EggGroupID]
@export var abilities: Array[AbilityID.ID]
@export_range(0, 255) var safariZoneFleetRate: int = 0
@export var categoryName: String = ""
@export var speciesName: String = ""
@export var cryID: AudioStream
@export var natDexNum: int = 0
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var height: float = 0.0
@export_custom(PROPERTY_HINT_NONE, "suffix:kg") var weight: float = 0.0
@export_multiline var description: String = ""
@export var bodyColor: PokemonEnums.BodyColor = PokemonEnums.BodyColor.BODY_COLOR_RED
@export var frontNormal: Texture2D
@export var frontShiny: Texture2D
@export var backNormal: Texture2D
@export var backShiny: Texture2D
@export var icon: Texture2D
@export var footprint: Texture2D ##Opcional
@export var overworld: SpeciesOwGraphics.ID = SpeciesOwGraphics.ID.OBJ_NONE
@export var frontPicYOffset: int = 0
@export var backPicYOffset: int = 0
@export var pokemonJumpType: PokemonEnums.JumpType = PokemonEnums.JumpType.PKMN_JUMP_TYPE_NONE
@export var enemyMonElevation: int = 0
@export var enemyMonOffset: Vector2i
@export var enemyMonShadow: PokemonEnums.EnemyMonShadow = PokemonEnums.EnemyMonShadow.S
@export var eggID: PokemonEnums.EggID = PokemonEnums.EggID.EGG_NONE
@export var levelUpLearnset: Array[LearnsetEntry]
@export var teachableLearnset: Array[MoveID.ID]
@export var eggMoveLearnset: Array[MoveID.ID]
@export var evolutions: Array[EvolutionEntry]
@export var formSpeciesIDTable: Array[SpeciesID.ID]
@export var formChangeTable: Array[FormChangeEntry]

@export_group("Graficos Femeninos")
@export var frontNormalFem: Texture2D
@export var frontShinyFem: Texture2D
@export var backNormalFem: Texture2D
@export var backShinyFem: Texture2D
@export var iconFem: Texture2D
@export var footprintFem: Texture2D ##Opcional
@export var overworldFem: SpeciesOwGraphics.ID = SpeciesOwGraphics.ID.OBJ_NONE 

@export_group("Flags")
@export var isRestrictedLegendary: bool = false
@export var isSubLegendary: bool = false
@export var isMythical: bool = false
@export var isUltraBeast: bool = false
@export var isParadox: bool = false
@export var isTotem: bool = false
@export var isMegaEvolution: bool = false
@export var isPrimalReversion: bool = false
@export var isUltraBurst: bool = false
@export var isGigantamax: bool = false
@export var isTeraForm: bool = false
@export var isAlolanForm: bool = false
@export var isGalarianForm: bool = false
@export var isHisuianForm: bool = false
@export var isPaldeanForm: bool = false
@export var cannotBeTraded: bool = false
@export_range(0, 3) var perfectIVCount: int = 0
@export var dexForceRequired: bool = false
@export var teachingType: Array[PokemonEnums.TypeID]
@export var isFrontierBanned: bool = false
@export var isSkyBattleBanned: bool = false
@export var isTelekinesisBanned: bool = false
@export var isDynamaxBanned: bool = false

func _init() -> void:
	if types.is_empty():
		types = [PokemonEnums.TypeID.TYPE_NONE, PokemonEnums.TypeID.TYPE_NONE]
	if eggGroups.is_empty():
		eggGroups = [PokemonEnums.EggGroupID.EGG_GROUP_NONE, PokemonEnums.EggGroupID.EGG_GROUP_NONE]
	if abilities.is_empty():
		abilities = [AbilityID.ID.ABILITY_NONE, AbilityID.ID.ABILITY_NONE, AbilityID.ID.ABILITY_NONE]

static func PercentFemale(percent: int) -> int:
	if percent != PokemonEnums.MON_FEMALE and percent != PokemonEnums.MON_GENDERLESS and percent != PokemonEnums.MON_MALE:
		return mini(254, (percent * 255) / 100)
	return percent
