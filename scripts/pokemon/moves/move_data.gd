@tool
class_name MoveData
extends Resource

@export_group("Identidad")
@export var moveID: MoveID.ID = MoveID.ID.MOVE_NONE
@export var moveName: String = ""
@export_multiline var description: String = ""

@export_group("Combate")
@export var type: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NORMAL
@export var category: MoveEnums.Category = MoveEnums.Category.NONE
@export var power: int = 0
@export_range(0, 100) var accuracy: int = 100 ## 0 = nunca falla
@export var pp: int = 35
@export_range(-7, 5) var priority: int = 0
@export var target: MoveEnums.Target = MoveEnums.Target.SELECTED
@export var effect: MoveEnums.BattleEffect = MoveEnums.BattleEffect.EFFECT_HIT
@export var additionalEffects: Array[MoveAdditionalEffect] = []
@export_range(0, 4) var criticalHitStage: int = 0
@export var multiHitType: MoveEnums.MultiHitType = MoveEnums.MultiHitType.SINGLE
@export var strikeCount: int = 1
@export var alwaysCriticalHit: bool = false
@export var explosion: bool = false
@export var zMovePower: int = 0
@export var zMoveEffect: MoveEnums.ZEffectID = MoveEnums.ZEffectID.Z_EFFECT_NONE
@export var dynamaxPower: int = 0

@export_group("Argumento del efecto")
## Union argument de MoveInfo. Rellena solo el caso que use el effect.
@export var statusArg: PokemonEnums.StatusID = PokemonEnums.StatusID.STATUS_NONE
@export var tipoArg: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var climaArg: MoveEnums.BattleWeather = MoveEnums.BattleWeather.BATTLE_WEATHER_NONE
@export var terrenoArg: MoveEnums.BattleTerrain = MoveEnums.BattleTerrain.B_TERRAIN_NONE
@export var chequeoSuelo: MoveEnums.TerrainGroundCheck = MoveEnums.TerrainGroundCheck.NONE
@export var golpeaAmbosRivales: bool = false
@export var semiInvulnerable: MoveEnums.SemiInvulnerable = MoveEnums.SemiInvulnerable.NONE
@export var especieOverride: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE
@export var poderOverride: int = 0
@export var golpesOverride: int = 0
@export_range(0, 100) var porcentajeDano: int = 0
@export_range(0, 100) var porcentajeRecoil: int = 0
@export var danoFijo: int = 0
@export var moveCombo: MoveID.ID = MoveID.ID.MOVE_NONE
@export var moveResultado: MoveID.ID = MoveID.ID.MOVE_NONE
@export var habilidadOverride: AbilityID.ID = AbilityID.ID.ABILITY_NONE
@export var holdEffectArg: ItemEnums.HoldEffectID = ItemEnums.HoldEffectID.HOLD_EFFECT_NONE
@export var categoriasDano: int = 0
@export var idTexto: int = 0

@export_group("Banderas de Contacto y Proteccion")
@export var makesContact: bool = false
@export var protectAffected: bool = true
@export var magicCoatAffected: bool = false
@export var snatchAffected: bool = false
@export var mirrorMoveAffected: bool = true
@export var kingsRockAffected: bool = false
@export var ignoresSubstitute: bool = false

@export_group("Banderas de Tipo y Efecto")
@export var healingMove: bool = false
@export var minimizeDoubleDamage: bool = false
@export var thawUser: bool = false
@export var cantUseTwice: bool = false
@export var ignoresTargetAbility: bool = false
@export var ignoresTargetDefenseEvasionStages: bool = false
@export var soundMove: bool = false
@export var punchMove: bool = false
@export var biteMove: bool = false
@export var pulseMove: bool = false
@export var ballisticMove: bool = false
@export var powderMove: bool = false
@export var danceMove: bool = false
@export var windMove: bool = false
@export var slicingMove: bool = false

@export_group("Banderas de Alcance y Restricciones")
@export var damagesUnderground: bool = false
@export var damagesUnderwater: bool = false
@export var damagesAirborne: bool = false
@export var damagesAirborneDoubleDamage: bool = false
@export var ignoreTypeIfFlyingAndUngrounded: bool = false
@export var gravityBanned: bool = false
@export var meFirstBanned: bool = false
@export var mimicBanned: bool = false
@export var metronomeBanned: bool = false
@export var copycatBanned: bool = false
@export var assistBanned: bool = false
@export var sleepTalkBanned: bool = false
@export var instructBanned: bool = false
@export var encoreBanned: bool = false
@export var parentalBondBanned: bool = false
@export var skyBattleBanned: bool = false
@export var sketchBanned: bool = false
@export var forcePressure: bool = false
@export var alwaysHitsInRain: bool = false
@export var accuracy50InSun: bool = false
@export var alwaysHitsInHailSnow: bool = false
@export var alwaysHitsOnSameType: bool = false
@export var noAffectOnSameTypeTarget: bool = false
@export var accDecreaseIfUserNotSameType: bool = false
@export var dampBanned: bool = false
@export var validApprenticeMove: bool = false

@export_group("Animacion Batalla")
@export var battleAnimScript: GDScript
