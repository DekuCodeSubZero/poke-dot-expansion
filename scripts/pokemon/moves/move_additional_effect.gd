@tool
class_name MoveAdditionalEffect
extends Resource

@export var moveEffect: MoveEnums.SecondaryEffect = MoveEnums.SecondaryEffect.MOVE_EFFECT_NONE
@export_range(0, 100) var chance: int = 0

@export_group("Banderas")
@export var selfTarget: bool = false
@export var onlyIfTargetRaisedStats: bool = false
@export var onChargeTurnOnly: bool = false
@export var sheerForceOverride: bool = false
@export var preAttackEffect: bool = false
@export var onSide: bool = false
@export var pledgeCombo: bool = false

@export_group("Argumento")
## Stages de -6 a +6. El que no aplique se deja en 0.
@export_range(-6, 6) var stageAtk: int = 0
@export_range(-6, 6) var stageDef: int = 0
@export_range(-6, 6) var stageSpAtk: int = 0
@export_range(-6, 6) var stageSpDef: int = 0
@export_range(-6, 6) var stageSpeed: int = 0
@export_range(-6, 6) var stageAccuracy: int = 0
@export_range(-6, 6) var stageEvasion: int = 0
## Absorb, drenaje, fraccion de PS.
@export_range(0, 100) var porcentaje: int = 0
@export var tipo: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var habilidad: AbilityID.ID = AbilityID.ID.ABILITY_NONE
@export var sala: MoveEnums.BattleRoom = MoveEnums.BattleRoom.B_ROOM_TRICK
## MOVE_EFFECT_RANDOM_FROM_LIST. Maximo 3 en expansion.
@export var efectosAleatorios: Array[MoveEnums.SecondaryEffect] = []
