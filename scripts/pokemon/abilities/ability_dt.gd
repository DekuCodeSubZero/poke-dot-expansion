class_name AbilityDT
extends RefCounted

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: AbilityID.ID) -> AbilityData:
	if ID == AbilityID.ID.ABILITY_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID]
	var Ruta: String = _RutaDesdeID(ID)
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("AbilityDT: no existe recurso para habilidad ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: AbilityData = load(Ruta) as AbilityData
	if Datos:
		_Cache[ID] = Datos
	return Datos

static func _RutaDesdeID(ID: AbilityID.ID) -> String:
	var nombre: String = AbilityID.ID.find_key(ID)
	nombre = nombre.trim_prefix("ABILITY_").to_lower()
	var dir: String = "res://data/resources/pokemon/abilities/%s.tres" % nombre
	return dir

static func LimpiarCache() -> void:
	_Cache.clear()
