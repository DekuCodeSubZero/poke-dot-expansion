class_name AbilityDT
extends RefCounted

const ABILITY_DATA_PATH: Dictionary = {
	AbilityID.ID.ABILITY_NONE: "",
	AbilityID.ID.ABILITY_OVERGROW: "res://data/resources/pokemon/abilities/overgrow.tres",
	AbilityID.ID.ABILITY_CHLOROPHYLL: "res://data/resources/pokemon/abilities/chlorophyll.tres",
}

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: AbilityID.ID) -> AbilityData:
	if ID == AbilityID.ID.ABILITY_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID] as AbilityData
	var Ruta: String = ABILITY_DATA_PATH.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("AbilityDT: no existe recurso para habilidad ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: AbilityData = load(Ruta) as AbilityData
	if Datos != null:
		_Cache[ID] = Datos
	return Datos

static func LimpiarCache() -> void:
	_Cache.clear()
