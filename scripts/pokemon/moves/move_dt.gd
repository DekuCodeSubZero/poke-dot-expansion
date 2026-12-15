class_name MoveDT
extends RefCounted

const MOVE_DATA_PATH: Dictionary = {
	MoveID.ID.MOVE_NONE: "",
	MoveID.ID.MOVE_GROWL: "res://data/resources/pokemon/moves/growl.tres",
	MoveID.ID.MOVE_TACKLE: "res://data/resources/pokemon/moves/tackle.tres",
}

static var _Cache: Dictionary = {}

static func ObtenerDato(ID: MoveID.ID) -> MoveData:
	if ID == MoveID.ID.MOVE_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID] as MoveData
	var Ruta: String = MOVE_DATA_PATH.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("MoveDT: no existe recurso para movimiento ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: MoveData = load(Ruta) as MoveData
	if Datos != null:
		_Cache[ID] = Datos
	return Datos

static func LimpiarCache() -> void:
	_Cache.clear()
