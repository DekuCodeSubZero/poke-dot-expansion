extends "res://scripts/editor/db_editor.gd"

func _init() -> void:
	IDs = MoveID.ID
	Tipo = MoveData
	Carpeta = "moves"
	Prefijo = "MOVE_"
	CampoNombre = "moveName"
	Acento = Color("fb923c")
