class_name SpeciesDT
extends RefCounted

const SPECIES_DATA_PATH: Dictionary = {
	SpeciesID.ID.SPECIES_NONE: "",
}

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: SpeciesID.ID) -> SpeciesData:
	if ID == SpeciesID.ID.SPECIES_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID] as SpeciesData
	var Ruta: String = SPECIES_DATA_PATH.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("SpeciesDT: no existe el recurso para especies ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: SpeciesData = load(Ruta) as SpeciesData
	if Datos != null:
		_Cache[ID] = Datos
	return Datos

static func LimpiarCache() -> void:
	_Cache.clear()
