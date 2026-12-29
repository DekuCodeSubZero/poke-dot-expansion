@tool
extends EditorScript

func _run() -> void:
	var revisados: Dictionary = {}
	var faltantes: int = 0
	for valor_id: int in ItemID.ID.values():
		if revisados.has(valor_id):
			continue
		revisados[valor_id] = true
		var nombre_real: String = str(ItemID.ID.find_key(valor_id))
		var direccion: String = ItemDT._RutaDesdeID(valor_id)
		if direccion.is_empty() or not ResourceLoader.exists(direccion):
			faltantes += 1
			print("Falta recurso -> ", nombre_real, " (", valor_id, ") | Ruta: ", direccion)
	print("Revisión terminada. IDs únicos: ", revisados.size(), " | Faltantes: ", faltantes)
