class_name SpeciesDT
extends RefCounted

const SPECIES_DATA_PATH: Dictionary = {
	SpeciesID.ID.SPECIES_NONE: "",
	SpeciesID.ID.SPECIES_BULBASAUR: "res://data/resources/pokemon/species/bulbasaur.tres",
	SpeciesID.ID.SPECIES_IVYSAUR: "res://data/resources/pokemon/species/ivysaur.tres",
	SpeciesID.ID.SPECIES_VENUSAUR: "res://data/resources/pokemon/species/venusaur.tres",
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
