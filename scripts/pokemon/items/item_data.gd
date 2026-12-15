@tool
class_name ItemData
extends Resource

@export_group("Identidad")
@export var itemID: ItemID.ID = ItemID.ID.ITEM_NONE
@export var itemName: String = ""
@export var pluralName: String = ""
@export_multiline var description: String = ""
@export var iconSprite: Texture2D

@export_group("Economía y Bolsillo")
@export var price: int = 0
@export var pocket: ItemEnums.PocketID = ItemEnums.PocketID.POCKET_ITEMS
@export var itemType: int = 0 # Subtipo interno dentro del bolsillo
@export var sortType: int = 0 # Prioridad de ordenamiento automático
@export var importance: int = 0 # > 0 para objetos clave (no se pueden tirar ni vender)
@export var notConsumed: bool = true

@export_group("Efectos en Combate / Campo")
@export var holdEffect: ItemEnums.HoldEffectID = ItemEnums.HoldEffectID.HOLD_EFFECT_NONE
@export var holdEffectParam: int = 0
@export var secondaryMove: MoveID.ID = MoveID.ID.MOVE_NONE
@export var secondaryId: int = 0 ## Ball, ratio u otro id que no es un movimiento.
@export var flingPower: int = 0 # Potencia al lanzarse con Fling
@export var fieldUseType: ItemEnums.FieldUseType = ItemEnums.FieldUseType.NONE
@export var battleUseType: ItemEnums.BattleUseType = ItemEnums.BattleUseType.NONE
