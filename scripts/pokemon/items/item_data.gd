@tool
class_name ItemData
extends Resource

enum PocketID {
	POCKET_ITEMS = 0,
	POCKET_MEDICINE = 1,
	POCKET_POKE_BALLS = 2,
	POCKET_TM_HM = 3,
	POCKET_BERRIES = 4,
	POCKET_BATTLE_ITEMS = 5,
	POCKET_KEY_ITEMS = 6,
}

@export_group("Identidad")
@export var itemID: ItemID.ID = ItemID.ID.ITEM_NONE
@export var itemName: String = ""
@export var pluralName: String = ""
@export_multiline var description: String = ""
@export var iconSprite: Texture2D

@export_group("Economía y Bolsillo")
@export var price: int = 0
@export var pocket: PocketID = PocketID.POCKET_ITEMS
@export var importance: int = 0 # > 0 para objetos clave (no se pueden tirar ni vender)
@export var consumable: bool = true

@export_group("Efectos en Combate / Campo")
@export var holdEffect: int = 0
@export var holdEffectParam: int = 0
@export var secondaryId: int = 0
