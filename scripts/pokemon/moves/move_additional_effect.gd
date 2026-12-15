@tool
class_name MoveAdditionalEffect
extends Resource

@export var moveEffect: MoveEnums.SecondaryEffect = MoveEnums.SecondaryEffect.MOVE_EFFECT_NONE
@export_range(0, 100) var chance: int = 100
@export var selfTarget: bool = false
@export var onlyIfTargetRaisedStats: bool = false
@export var onChargeTurnOnly: bool = false
## Si true, Sheer Force no ignora este efecto adicional (sheerForceOverride en expansion).
@export var sheerForceOverride: bool = false
