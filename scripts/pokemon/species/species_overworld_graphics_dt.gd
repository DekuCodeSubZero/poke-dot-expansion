class_name SpeciesOwGraphicsDT
extends RefCounted

const SPECIES_OW_GRAPHICS_PATH: Dictionary = {
	SpeciesOwGraphics.ID.OBJ_NONE: "",
}

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: SpeciesOwGraphics.ID) -> Texture2D:
	if ID == SpeciesOwGraphics.ID.OBJ_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID] as Texture2D
	var Ruta: String = SPECIES_OW_GRAPHICS_PATH.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("SpeciesOwGraphicsDT: no existe el recurso para especies ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: Texture2D = load(Ruta) as Texture2D
	if Datos != null:
		_Cache[ID] = Datos
	return Datos

static func LimpiarCache() -> void:
	_Cache.clear()
