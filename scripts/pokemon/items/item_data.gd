@tool
class_name ItemData
extends Resource

@export var id: ItemID.ID = ItemID.ID.ITEM_NONE
@export var price: int = 0
## ID secundario segun el tipo: MoveID (si es MT/MO), BerryID (si es baya), BallID (si es Poke Ball), etc.
@export var secondaryId: int = 0
## Reemplaza el puntero fieldUseFunc de C
@export var fieldUseType: ItemEnums.FieldUseType = ItemEnums.FieldUseType.NONE
@export_multiline var description: String = ""
## En expansion guarda un arreglo de parametros de curacion/efecto (ej. puntos de PS/PP restaurados, EVs, etc.)
@export var effectParams: PackedInt32Array
@export var itemName: String = ""
@export var pluralName: String = ""
@export var holdEffect: ItemEnums.HoldEffectID = ItemEnums.HoldEffectID.HOLD_EFFECT_NONE
@export_range(0, 255) var holdEffectParam: int = 0
@export_range(0, 3) var importance: int = 0
@export var notConsumed: bool = false
@export var pocket: ItemEnums.PocketID = ItemEnums.PocketID.POCKET_ITEMS
@export var sortType: ItemEnums.SortType = ItemEnums.SortType.ITEM_TYPE_UNCATEGORIZED
@export_range(0, 255) var type: int = 0
## Reemplaza battleUsage (u8) usando enum BattleUseType
@export var battleUsage: ItemEnums.BattleUseType = ItemEnums.BattleUseType.NONE
@export_range(0, 255) var flingPower: int = 0
@export var iconPic: Texture2D
## Opcional: reemplaza shopCriteriaFunc (ej. nombre de condicion o flag requerido para aparecer en tienda)
@export var shopCriteriaFlag: String = ""
