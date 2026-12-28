extends "res://scripts/editor/db_editor.gd"

func _init() -> void:
	IDs = ItemID.ID
	Tipo = ItemData
	Carpeta = "items"
	Prefijo = "ITEM_"
	CampoNombre = "itemName"
	Acento = Color("60a5fa")
