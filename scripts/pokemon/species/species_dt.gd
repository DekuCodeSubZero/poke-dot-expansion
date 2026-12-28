class_name SpeciesDT
extends RefCounted

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: SpeciesID.ID) -> SpeciesData:
	if ID == SpeciesID.ID.SPECIES_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID]
	var Ruta: String = _RutaDesdeID(ID)
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("SpeciesDT: no existe el recurso para especies ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: SpeciesData = load(Ruta) as SpeciesData
	if Datos:
		_Cache[ID] = Datos
	return Datos

static func _RutaDesdeID(ID: SpeciesID.ID) -> String:
	var nombre: String = SpeciesID.ID.find_key(ID)
	nombre = nombre.trim_prefix("SPECIES_").to_lower()
	var dir: String = "res://data/resources/pokemon/species/%s.tres" % nombre
	return dir

static func LimpiarCache() -> void:
	_Cache.clear()
