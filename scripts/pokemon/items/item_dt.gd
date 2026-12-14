class_name ItemDT
extends RefCounted

const ITEM_DATA_PATH: Dictionary = {
	ItemID.ID.ITEM_NONE: "",
}

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: ItemID.ID) -> ItemData:
	if ID == ItemID.ID.ITEM_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID] as ItemData
	var Ruta: String = ITEM_DATA_PATH.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("ItemDT: no existe recurso para objeto ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: ItemData = load(Ruta) as ItemData
	if Datos != null:
		_Cache[ID] = Datos
	return Datos

static func LimpiarCache() -> void:
	_Cache.clear()
