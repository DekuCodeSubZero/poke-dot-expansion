@tool
class_name LearnsetEntry
extends Resource

@export_range(0, 100) var nivel: int = 1 ## 0 = movimiento inicial recordable, 1 = al nacer 
@export var moveID: MoveID.ID = MoveID.ID.MOVE_NONE
