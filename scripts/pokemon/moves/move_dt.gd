class_name MoveDT
extends RefCounted

static var _Cache: Dictionary = {}

static func ObtenerDato(ID: MoveID.ID) -> MoveData:
	if ID == MoveID.ID.MOVE_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID]
	var Ruta: String = _RutaDesdeID(ID)
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("MoveDT: no existe recurso para movimiento ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: MoveData = load(Ruta) as MoveData
	if Datos:
		_Cache[ID] = Datos
	return Datos

static func _RutaDesdeID(ID: MoveID.ID) -> String:
	var nombre: String = MoveID.ID.find_key(ID)
	nombre = nombre.trim_prefix("MOVE_").to_lower()
	var dir: String = "res://data/resources/pokemon/moves/%s.tres" % nombre
	return dir

static func LimpiarCache() -> void:
	_Cache.clear()
