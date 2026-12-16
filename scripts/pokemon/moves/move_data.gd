@tool
class_name MoveData
extends Resource

@export var id: MoveID.ID = MoveID.ID.MOVE_NONE
@export var moveName: String = ""
@export_multiline var description: String = ""
@export var effect: MoveEnums.BattleEffect = MoveEnums.BattleEffect.EFFECT_HIT
@export var type: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var category: MoveEnums.Category = MoveEnums.Category.PHYSICAL
@export_range(0, 511) var power: int = 0
@export_range(0, 100) var accuracy: int = 100
@export var target: MoveEnums.Target = MoveEnums.Target.SELECTED
@export_range(0, 64) var pp: int = 5
@export var zMoveValue: int = 0 # MoveEnums.ZEffectID (estado) o potencia Z (ofensivo)
@export_range(-8, 7) var priority: int = 0
@export_range(1, 15) var strikeCount: int = 1
@export var multiHit: bool = false
@export var explosion: bool = false
@export_range(0, 3) var criticalHitStage: int = 0
@export var alwaysCriticalHit: bool = false

@export_group("Banderas")
@export var makesContact: bool = false
@export var ignoresProtect: bool = false
@export var magicCoatAffected: bool = false
@export var snatchAffected: bool = false
@export var ignoresKingsRock: bool = false
@export var punchingMove: bool = false
@export var bitingMove: bool = false
@export var pulseMove: bool = false
@export var soundMove: bool = false
@export var ballisticMove: bool = false
@export var powderMove: bool = false
@export var danceMove: bool = false
@export var windMove: bool = false
@export var slicingMove: bool = false
@export var healingMove: bool = false
@export var minimizeDoubleDamage: bool = false
@export var ignoresTargetAbility: bool = false
@export var ignoresTargetDefenseEvasionStages: bool = false
@export var damagesUnderground: bool = false
@export var damagesUnderwater: bool = false
@export var damagesAirborne: bool = false
@export var damagesAirborneDoubleDamage: bool = false
@export var ignoreTypeIfFlyingAndUngrounded: bool = false
@export var thawsUser: bool = false
@export var ignoresSubstitute: bool = false
@export var forcePressure: bool = false
@export var cantUseTwice: bool = false
@export var alwaysHitsInRain: bool = false
@export var accuracy50InSun: bool = false
@export var alwaysHitsInHailSnow: bool = false
@export var alwaysHitsOnSameType: bool = false
@export var noAffectOnSameTypeTarget: bool = false
@export var accDecreaseIfUserNotSameType: bool = false

@export_group("Banderas de Restriccion")
@export var gravityBanned: bool = false
@export var mirrorMoveBanned: bool = false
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
@export var dampBanned: bool = false
@export var validApprenticeMove: bool = false

@export_group("Argumento")
## Ataques de 2 turnos (Vuelo, Excavar, Rayo Solar, Geocontrol)
@export var twoTurnStringId: int = 0
@export var semiInvulnerableState: MoveEnums.SemiInvulnerable = MoveEnums.SemiInvulnerable.NONE
@export var twoTurnWeather: MoveEnums.BattleWeather = MoveEnums.BattleWeather.BATTLE_WEATHER_NONE

## Cambio de potencia por especie (ej. Shuriken de Agua con Greninja Ash)
@export var overrideSpecies: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE
@export_range(0, 511) var overridePower: int = 0
@export_range(0, 15) var overrideNumOfHits: int = 0

## Reflejo de dano (Contraataque, Manto Espejo, Represion Metal)
@export var reflectDamagePercent: int = 0
@export_flags("Fisico", "Especial", "Estado") var reflectDamageCategories: int = 0

## Potenciacion por campo (Vasta Fuerza, Bruma Explosiva, Alto Voltaje)
@export var boostTerrain: MoveEnums.BattleTerrain = MoveEnums.BattleTerrain.B_TERRAIN_NONE
@export var terrainBoostPercent: int = 0
@export var terrainGroundCheck: MoveEnums.TerrainGroundCheck = MoveEnums.TerrainGroundCheck.NONE
@export var terrainHitsBothFoes: bool = false

## Votos (Voto Fuego, Voto Planta, Voto Agua)
@export var pledgeComboMove: MoveID.ID = MoveID.ID.MOVE_NONE
@export var pledgeResultMove: MoveID.ID = MoveID.ID.MOVE_NONE

## Valores simples del union argument (se usa el que corresponda al 'effect')
@export var protectMethod: MoveEnums.ProtectMethod = MoveEnums.ProtectMethod.PROTECT_NONE
@export var argStatus: int = 0
@export var moveProperty: int = 0
@export var holdEffect: ItemEnums.HoldEffectID = ItemEnums.HoldEffectID.HOLD_EFFECT_NONE
@export var argType: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var fixedDamage: int = 0
@export var damagePercentage: int = 0
@export var recoilPercentage: int = 0
@export var secondaryEffectChance: int = 0
@export var nonVolatileStatus: MoveEnums.SecondaryEffect = MoveEnums.SecondaryEffect.MOVE_EFFECT_NONE
@export var overwriteAbility: AbilityID.ID = AbilityID.ID.ABILITY_NONE
@export var weatherType: MoveEnums.BattleWeather = MoveEnums.BattleWeather.BATTLE_WEATHER_NONE
@export var terrainType: MoveEnums.BattleTerrain = MoveEnums.BattleTerrain.B_TERRAIN_NONE

@export_group("Efectos Secundarios y Animacion")
@export var additionalEffects: Array[MoveAdditionalEffect]
@export var battleAnimScript: GDScript
