@tool
class_name CharacterGame
extends Resource

@export var charID: int = 0
@export var charName: String = ""
@export var charMoney: float = 0.0

@export var charGraphic: ObjEvents.owID = ObjEvents.owID.OBJ_NONE:
	set(value):
		if charGraphic == value:
			return
		charGraphic = value
		emit_changed()
@export var charShadowGraphic: ObjEvents.owShadowID = ObjEvents.owShadowID.NONE:
	set(value):
		if charShadowGraphic == value:
			return
		charShadowGraphic = value
		emit_changed()
@export var charShadowPos: Vector2 = Vector2 (-0.5, 11):
	set(value):
		if charShadowPos == value:
			return
		charShadowPos = value
		emit_changed()
@export var walkSpeed: float = 3.0
@export var runSpeed: float = 6.0
@export var charParty: Array
