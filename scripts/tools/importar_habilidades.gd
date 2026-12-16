@tool
extends EditorScript

const RUTA_ABILITIES_H: String = "C:/Users/ASUS/Downloads/pokeemerald-expansion-master/pokeemerald-expansion-master/src/data/abilities.h"
const CARPETA_SALIDA: String = "res://data/resources/pokemon/abilities/"

func _run() -> void:
	if not FileAccess.file_exists(RUTA_ABILITIES_H):
		push_error("No se encontró abilities.h en: " + RUTA_ABILITIES_H)
		return
	DirAccess.make_dir_recursive_absolute(CARPETA_SALIDA)
	var texto: String = FileAccess.get_file_as_string(RUTA_ABILITIES_H)
	# Busca bloques [ABILITY_XXX] = { ... },
	var regex_bloque := RegEx.new()
	regex_bloque.compile("\\[(ABILITY_[A-Z0-9_]+)\\]\\s*=\\s*\\{([\\s\\S]*?)\\n\\s*\\},")
	var dicc_dt: PackedStringArray = []
	var creados: int = 0

	for match_res: RegExMatch in regex_bloque.search_all(texto):
		var const_name: String = match_res.get_string(1)
		if not AbilityID.ID.has(const_name):
			continue
		var cuerpo: String = match_res.get_string(2)
		var res := AbilityData.new()
		res.abilityID = AbilityID.ID[const_name]
		res.abilityName = _extraer_texto(cuerpo, "name")
		res.description = _extraer_texto(cuerpo, "description").replace("\\n", "\n")
		res.aiRating = _extraer_int(cuerpo, "aiRating")
		res.cantBeCopied = _extraer_bool(cuerpo, "cantBeCopied")
		res.cantBeSwapped = _extraer_bool(cuerpo, "cantBeSwapped")
		res.cantBeTraced = _extraer_bool(cuerpo, "cantBeTraced")
		res.cantBeSuppressed = _extraer_bool(cuerpo, "cantBeSuppressed")
		res.cantBeOverwritten = _extraer_bool(cuerpo, "cantBeOverwritten")
		res.breakable = _extraer_bool(cuerpo, "breakable")
		res.failsOnImposter = _extraer_bool(cuerpo, "failsOnImposter")

		var slug: String = const_name.trim_prefix("ABILITY_").to_lower()
		var ruta_tres: String = CARPETA_SALIDA + slug + ".tres"
		ResourceSaver.save(res, ruta_tres)
		dicc_dt.append("\tAbilityID.ID.%s: \"%s\"," % [const_name, ruta_tres])
		creados += 1

	print("Habilidades importadas: %d" % creados)
	print("--- Pega esto en AbilityDT.ABILITY_DATA_PATH ---\n" + "\n".join(dicc_dt))

func _extraer_texto(cuerpo: String, campo: String) -> String:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*(?:COMPOUND_STRING|_)?\\(\"([\\s\\S]*?)\"\\)")
	var m := r.search(cuerpo)
	if m == null:
		return ""
	# Une cadenas multilínea de C ("linea 1\n" "linea 2")
	var limpio := RegEx.new()
	limpio.compile("\"\\s*\"")
	return limpio.sub(m.get_string(1), "", true)

func _extraer_int(cuerpo: String, campo: String) -> int:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*(-?\\d+)")
	var m := r.search(cuerpo)
	return int(m.get_string(1)) if m != null else 0

func _extraer_bool(cuerpo: String, campo: String) -> bool:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*TRUE")
	return r.search(cuerpo) != null
