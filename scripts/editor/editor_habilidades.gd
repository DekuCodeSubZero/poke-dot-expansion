extends "res://scripts/editor/db_editor.gd"

func _init() -> void:
	IDs = AbilityID.ID
	Tipo = AbilityData
	Carpeta = "abilities"
	Prefijo = "ABILITY_"
	CampoNombre = "abilityName"
	Acento = Color("a78bfa")
	CampoID = "abilityID"
