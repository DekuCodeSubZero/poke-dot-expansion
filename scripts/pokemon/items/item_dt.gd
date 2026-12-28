class_name ItemDT
extends RefCounted

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: ItemID.ID) -> ItemData:
	if ID == ItemID.ID.ITEM_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID]
	var Ruta: String = _RutaDesdeID(ID)
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("ItemDT: no existe recurso para objeto ID %d (%s)" % [ID, Ruta])
		return null
	var Datos: ItemData = load(Ruta) as ItemData
	if Datos:
		_Cache[ID] = Datos
	return Datos

static func _RutaDesdeID(ID: ItemID.ID) -> String:
	var nombre: String = ItemID.ID.find_key(ID)
	nombre = nombre.trim_prefix("ITEM_").to_lower()
	var dir: String = "res://data/resources/pokemon/items/%s.tres" % nombre
	return dir

static func LimpiarCache() -> void:
	_Cache.clear()
