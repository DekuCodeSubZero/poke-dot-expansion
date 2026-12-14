@tool
class_name MoveAdditionalEffect
extends Resource

@export var moveEffect: int = 0
@export_range(0, 100) var chance: int = 100
@export var selfTarget: bool = false
@export var onlyIfTargetRaisedStats: bool = false
@export var onChargeTurnOnly: bool = false
@export var sheerForceAffected: bool = true
