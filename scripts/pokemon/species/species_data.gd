@tool
class_name SpeciesData
extends Resource

@export_group("Identidad")
@export var speciesID: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE
@export var baseSpecies: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE
@export var nationalDexNum: int = 0
@export var speciesName: String = ""
@export var categoryName: String = ""
@export_multiline var description: String = ""
@export var heightDecimeters: int = 7
@export var weightHectograms: int = 69

@export_group("Tipos y Habilidades")
@export var type1: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var type2: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var forceTeraType: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
## [Habilidad 1, Habilidad 2, Habilidad Oculta] (AbilityID.ID)
@export var abilities: Array[AbilityID.ID] = [AbilityID.ID.ABILITY_NONE, AbilityID.ID.ABILITY_NONE, AbilityID.ID.ABILITY_NONE]

@export_group("Estadísticas Base")
@export_range(1, 255) var baseHP: int = 1
@export_range(1, 255) var baseAttack: int = 1
@export_range(1, 255) var baseDefense: int = 1
@export_range(1, 255) var baseSpeed: int = 1
@export_range(1, 255) var baseSpAttack: int = 1
@export_range(1, 255) var baseSpDefense: int = 1

@export_group("EVs al Derrotar")
@export_range(0, 3) var evYieldHP: int = 0
@export_range(0, 3) var evYieldAttack: int = 0
@export_range(0, 3) var evYieldDefense: int = 0
@export_range(0, 3) var evYieldSpeed: int = 0
@export_range(0, 3) var evYieldSpAttack: int = 0
@export_range(0, 3) var evYieldSpDefense: int = 0

@export_group("Captura, Crianza y Crecimiento")
@export_range(0, 255) var catchRate: int = 45
@export var expYield: int = 64
@export var growthRate: PokemonEnums.GrowthRateID = PokemonEnums.GrowthRateID.GROWTH_MEDIUM_SLOW
@export_range(0, 255) var genderRatio: int = 31
@export var eggCycles: int = 20
@export_range(0, 255) var friendship: int = 50
@export var eggGroup1: PokemonEnums.EggGroupID = PokemonEnums.EggGroupID.EGG_GROUP_MONSTER
@export var eggGroup2: PokemonEnums.EggGroupID = PokemonEnums.EggGroupID.EGG_GROUP_GRASS
@export var itemCommon: ItemID.ID = ItemID.ID.ITEM_NONE
@export var itemRare: ItemID.ID = ItemID.ID.ITEM_NONE
@export_range(0, 6) var perfectIVCount: int = 0
@export_range(0, 255) var safariZoneFleeRate: int = 0
@export var bodyColor: PokemonEnums.BodyColor = PokemonEnums.BodyColor.BODY_COLOR_RED
@export var noFlip: bool = false
@export var jumpType: PokemonEnums.JumpType = PokemonEnums.JumpType.PKMN_JUMP_TYPE_NONE
@export var enemyMonElevation: int = 0
@export var eggGraphic: PokemonEnums.EggID = PokemonEnums.EggID.EGG_NORMAL


@export_group("Clasificacion y Formas")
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
@export var dexForceRequired: bool = false
@export var isFrontierBanned: bool = false
@export var isSkyBattleBanned: bool = false
@export var isTelekinesisBanned: bool = false
@export var isDynamaxBanned: bool = false
@export var formSpeciesIdTable: Array[SpeciesID.ID] = []
@export var formChangeTable: Array[FormChangeEntry] = []

@export_group("Movimientos y Evolución")
@export var levelUpLearnset: Array[LearnsetEntry] = []
@export var teachableLearnset: Array[MoveID.ID] = []
@export var eggMoves: Array[MoveID.ID] = []
@export var evolutions: Array[EvolutionEntry] = []

@export_group("Gráficos y Audio")
@export var frontSprite: Texture2D
@export var backSprite: Texture2D
@export var frontShinySprite: Texture2D
@export var backShinySprite: Texture2D
@export var iconSprite: Texture2D
@export var footprintSprite: Texture2D
@export var overworldSprite: SpeciesOwGraphics.ID = SpeciesOwGraphics.ID.OBJ_NONE
@export var cryAudio: AudioStream
@export var frontAnimYOffset: int = 0

@export_group("Coordenadas Graficos")
@export var front: Vector2i = Vector2i(0, 0)
@export var altura: Vector2i = Vector2i(0, 0) ## Solo para el front
@export var back: Vector2i = Vector2i(0, 0)
