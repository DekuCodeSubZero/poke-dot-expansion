@tool
class_name SpeciesData
extends Resource

@export_group("Identidad")
@export var speciesID: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE
@export var nationalDexNum: int = 0
@export var speciesName: String = ""
@export var categoryName: String = ""
@export_multiline var description: String = ""
@export var heightDecimeters: int = 7
@export var weightHectograms: int = 69

@export_group("Tipos y Habilidades")
@export var type1: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var type2: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var abilities: Array[int] = [0, 0, 0]

@export_group("Estadisticas Base")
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
@export var itemCommon: int = 0 # ItemID (50% probabilidad salvaje)
@export var itemRare: int = 0 # ItemID (5% probabilidad salvaje)

@export_group("Clasificación Especial")
@export var isLegendary: bool = false
@export var isMythical: bool = false
@export var isUltraBeast: bool = false
@export var isParadox: bool = false
@export var isMegaEvolution: bool = false
@export var isRegionalForm: bool = false
@export var cannotBeTraded: bool = false

@export_group("Movimientos y Evolución")
@export var levelUpLearnset: Array[LearnsetEntry] = []
@export var teachableLearnset: Array[MoveID.ID] = [] # Lista de MoveID que aprende por MT/Tutor
@export var eggMoves: Array[MoveID.ID] = [] # Lista de MoveID huevo
@export var evolutions: Array[EvolutionEntry] = []

@export_group("Gráficos y Audio")
@export var frontSprite: Texture2D
@export var backSprite: Texture2D
@export var frontShinySprite: Texture2D
@export var backShinySprite: Texture2D
@export var iconSprite: Texture2D
@export var cryAudio: AudioStream
@export var frontAnimYOffset: int = 0 ## no se usara de momento.
