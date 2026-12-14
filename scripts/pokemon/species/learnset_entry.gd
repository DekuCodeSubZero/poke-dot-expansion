@tool
class_name LearnsetEntry
extends Resource

@export_range(0, 100) var nivel: int = 1 ## 0 solo es para movimientos que aprende al evolucionar.
@export var moveID: MoveID.ID = MoveID.ID.MOVE_NONE
