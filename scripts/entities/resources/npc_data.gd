@tool
class_name NpcData
extends CharacterGame

@export var npcBehaviour: ObjEventMovement.MovementTypeID = ObjEventMovement.MovementTypeID.NONE
@export var RangoMovimiento: Vector2i = Vector2i(1, 1)

@export_group("Flags")
@export var flagOcultar: FlagsID.ID = FlagsID.ID.FLAG_NONE
@export var flagMostrar: FlagsID.ID = FlagsID.ID.FLAG_NONE
