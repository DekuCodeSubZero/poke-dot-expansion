@tool
extends EditorScript

const RUTA_POKEEMERALD: String = "C:/Users/ASUS/Downloads/pokeemerald-expansion-master/pokeemerald-expansion-master/"
const CARPETA_SALIDA: String = "res://data/resources/pokemon/species/"
const RUTA_SPECIES_DT: String = "res://scripts/pokemon/species/species_dt.gd"
const CARPETA_SPRITES: String = "res://graphics/pokemon/"
const CARPETA_CRIES: String = "res://sfx/se/cries/"

var _level_up_map: Dictionary = {}
var _teachable_map: Dictionary = {}
var _egg_moves_map: Dictionary = {}
var _form_species_map: Dictionary = {}
var _form_change_map: Dictionary = {}
var _cry_map: Dictionary = {}
var _species_aliases: Dictionary = {}
var _shared_strings: Dictionary = {}
var _archivos_sprites_index: Dictionary = {}

func _run() -> void:
	var ruta_pokemon_dir: String = RUTA_POKEEMERALD + "src/data/pokemon/"
	if not DirAccess.dir_exists_absolute(ruta_pokemon_dir):
		push_error("No se encontró src/data/pokemon/ en: " + ruta_pokemon_dir)
		return
	DirAccess.make_dir_recursive_absolute(CARPETA_SALIDA)

	print("1/4 Indexando sprites reales, tablas auxiliares y aliases...")
	_indexar_sprites_proyecto(CARPETA_SPRITES)
	_cargar_aliases_especies()
	_cargar_cries()
	var archivos_pokemon: PackedStringArray = _listar_archivos_h(ruta_pokemon_dir)
	var textos_species_info: PackedStringArray = []

	for ruta_h: String in archivos_pokemon:
		var txt: String = _limpiar_preprocesador(FileAccess.get_file_as_string(ruta_h))
		_extraer_strings_compartidos(txt)
		_extraer_level_up_learnsets(txt)
		_extraer_teachable_learnsets(txt)
		_extraer_egg_moves(txt)
		_extraer_form_tables(txt)
		if "/species_info/" in ruta_h.replace("\\", "/") or ruta_h.ends_with("species_info.h"):
			textos_species_info.append(txt)

	print("2/4 Expandiendo macros de formas (Alcremie, Unown, Vivillon, etc.)...")
	var texto_completo: String = "\n".join(textos_species_info)
	texto_completo = _expandir_macros_especies(texto_completo)

	print("3/4 Parseando especies y generando archivos .tres...")
	var bloques: Dictionary = _extraer_bloques_especies(texto_completo)
	var rutas_generadas: Dictionary = {}
	var creados: int = 0

	for const_name: String in bloques.keys():
		if const_name == "SPECIES_NONE" or not SpeciesID.ID.has(const_name):
			continue
		var cuerpo: String = bloques[const_name]
		var res := _construir_species_data(const_name, cuerpo)
		var slug: String = const_name.trim_prefix("SPECIES_").to_lower()
		var ruta_tres: String = CARPETA_SALIDA + slug + ".tres"
		ResourceSaver.save(res, ruta_tres)
		rutas_generadas[const_name] = ruta_tres
		creados += 1

	print("4/4 Actualizando species_dt.gd (incluyendo aliases)...")
	var entradas_dt: PackedStringArray = ["\tSpeciesID.ID.SPECIES_NONE: \"\","]
	var total_dt: int = 0

	for key_id: String in SpeciesID.ID.keys():
		if key_id == "SPECIES_NONE":
			continue
		var ruta_final: String = ""
		if rutas_generadas.has(key_id):
			ruta_final = rutas_generadas[key_id]
		elif _species_aliases.has(key_id) and rutas_generadas.has(_species_aliases[key_id]):
			ruta_final = rutas_generadas[_species_aliases[key_id]]
		if not ruta_final.is_empty():
			entradas_dt.append("\tSpeciesID.ID.%s: \"%s\"," % [key_id, ruta_final])
			total_dt += 1

	_actualizar_species_dt(entradas_dt)
	print("¡Listo! .tres creados: %d | Entradas en species_dt: %d" % [creados, total_dt])

func _indexar_sprites_proyecto(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var nombre: String = dir.get_next()
	while nombre != "":
		if not nombre.begins_with("."):
			var full: String = dir_path.path_join(nombre)
			if dir.current_is_dir():
				_indexar_sprites_proyecto(full)
			elif nombre.ends_with(".png"):
				var key: String = full.trim_prefix(CARPETA_SPRITES).trim_suffix(".png").replace("/", "_")
				_archivos_sprites_index[key] = full
		nombre = dir.get_next()
	dir.list_dir_end()

func _listar_archivos_h(dir_path: String) -> PackedStringArray:
	var resultado: PackedStringArray = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return resultado
	dir.list_dir_begin()
	var nombre: String = dir.get_next()
	while nombre != "":
		if not nombre.begins_with("."):
			var full: String = dir_path.path_join(nombre)
			if dir.current_is_dir():
				resultado.append_array(_listar_archivos_h(full))
			elif nombre.ends_with(".h"):
				resultado.append(full)
		nombre = dir.get_next()
	dir.list_dir_end()
	return resultado

func _limpiar_preprocesador(texto: String) -> String:
	var salida: PackedStringArray = []
	var profundidad_ignorar: int = 0
	for linea: String in texto.split("\n"):
		var trim: String = linea.strip_edges()
		if trim.begins_with("#if"):
			if profundidad_ignorar > 0:
				profundidad_ignorar += 1
		elif trim.begins_with("#elif") or trim.begins_with("#else"):
			if profundidad_ignorar == 0:
				profundidad_ignorar = 1
		elif trim.begins_with("#endif"):
			if profundidad_ignorar > 0:
				profundidad_ignorar -= 1
		else:
			if profundidad_ignorar == 0:
				salida.append(linea)
	return "\n".join(salida)

func _cargar_aliases_especies() -> void:
	var ruta_const: String = RUTA_POKEEMERALD + "include/constants/species.h"
	if not FileAccess.file_exists(ruta_const):
		return
	var txt: String = FileAccess.get_file_as_string(ruta_const)
	var r := RegEx.new()
	r.compile("#define\\s+(SPECIES_[A-Z0-9_]+)\\s+(SPECIES_[A-Z0-9_]+)")
	for m: RegExMatch in r.search_all(txt):
		var alias_name: String = m.get_string(1)
		var target_name: String = m.get_string(2)
		if alias_name != target_name:
			_species_aliases[alias_name] = target_name

func _cargar_cries() -> void:
	var ruta_cries: String = RUTA_POKEEMERALD + "include/constants/cries.h"
	if not FileAccess.file_exists(ruta_cries):
		return
	var txt: String = FileAccess.get_file_as_string(ruta_cries)
	var r := RegEx.new()
	r.compile("(CRY_[A-Z0-9_]+)")
	for m: RegExMatch in r.search_all(txt):
		var c: String = m.get_string(1)
		_cry_map[c] = c.trim_prefix("CRY_").to_lower() + ".wav"

func _extraer_strings_compartidos(txt: String) -> void:
	var r := RegEx.new()
	r.compile("const\\s+u8\\s+(g[A-Za-z0-9_]+)\\[\\]\\s*=\\s*(?:COMPOUND_STRING|_)\\(([\\s\\S]*?)\\);")
	for m: RegExMatch in r.search_all(txt):
		_shared_strings[m.get_string(1)] = _extraer_cadenas_c(m.get_string(2))

func _extraer_level_up_learnsets(txt: String) -> void:
	var r := RegEx.new()
	r.compile("const\\s+struct\\s+LevelUpMove\\s+(s[A-Za-z0-9_]+)\\[\\]\\s*=\\s*\\{([\\s\\S]*?)\\};")
	var r_entry := RegEx.new()
	r_entry.compile("LEVEL_UP_MOVE\\(\\s*(\\d+)\\s*,\\s*(MOVE_[A-Z0-9_]+)\\s*\\)")
	for m: RegExMatch in r.search_all(txt):
		var ptr_name: String = m.get_string(1)
		var lista: Array[LearnsetEntry] = []
		for me: RegExMatch in r_entry.search_all(m.get_string(2)):
			var move_str: String = me.get_string(2)
			if MoveID.ID.has(move_str):
				var entry := LearnsetEntry.new()
				entry.nivel = int(me.get_string(1))
				entry.moveID = MoveID.ID[move_str]
				lista.append(entry)
		if not lista.is_empty():
			_level_up_map[ptr_name] = lista

func _extraer_teachable_learnsets(txt: String) -> void:
	var r := RegEx.new()
	r.compile("(s[A-Za-z0-9_]+TeachableLearnset)\\s*\\[\\s*\\]\\s*=\\s*\\{([\\s\\S]*?)\\};")
	var r_move := RegEx.new()
	r_move.compile("(MOVE_[A-Z0-9_]+)")
	for m: RegExMatch in r.search_all(txt):
		var ptr_name: String = m.get_string(1)
		var lista: Array[MoveID.ID] = []
		for mm: RegExMatch in r_move.search_all(m.get_string(2)):
			var move_str: String = mm.get_string(1)
			if move_str != "MOVE_UNAVAILABLE" and move_str != "MOVE_NONE" and MoveID.ID.has(move_str):
				lista.append(MoveID.ID[move_str])
		if not lista.is_empty():
			_teachable_map[ptr_name] = lista

func _extraer_egg_moves(txt: String) -> void:
	var r := RegEx.new()
	r.compile("egg_moves\\(\\s*([A-Z0-9_]+)\\s*,([\\s\\S]*?)\\)\\s*,")
	var r_move := RegEx.new()
	r_move.compile("(MOVE_[A-Z0-9_]+)")
	for m: RegExMatch in r.search_all(txt):
		var sp_suffix: String = m.get_string(1)
		var lista: Array[MoveID.ID] = []
		for mm: RegExMatch in r_move.search_all(m.get_string(2)):
			var move_str: String = mm.get_string(1)
			if move_str != "MOVE_NONE" and MoveID.ID.has(move_str):
				lista.append(MoveID.ID[move_str])
		if not lista.is_empty():
			_egg_moves_map["SPECIES_" + sp_suffix] = lista

func _extraer_form_tables(txt: String) -> void:
	var r_sp := RegEx.new()
	r_sp.compile("(s[A-Za-z0-9_]+FormSpeciesIdTable)\\s*\\[\\s*\\]\\s*=\\s*\\{([\\s\\S]*?)\\};")
	var r_id := RegEx.new()
	r_id.compile("(SPECIES_[A-Z0-9_]+)")
	for m: RegExMatch in r_sp.search_all(txt):
		var lista: Array[SpeciesID.ID] = []
		for ms: RegExMatch in r_id.search_all(m.get_string(2)):
			var sp: String = ms.get_string(1)
			if sp != "FORM_SPECIES_END" and SpeciesID.ID.has(sp):
				lista.append(SpeciesID.ID[sp])
		_form_species_map[m.get_string(1)] = lista

	var r_fc := RegEx.new()
	r_fc.compile("(s[A-Za-z0-9_]+FormChangeTable)\\s*\\[\\s*\\]\\s*=\\s*\\{([\\s\\S]*?)\\};")
	var r_row := RegEx.new()
	r_row.compile("\\{\\s*(FORM_CHANGE_[A-Z0-9_]+)\\s*,\\s*(SPECIES_[A-Z0-9_]+)([^}]*)\\}")
	for m: RegExMatch in r_fc.search_all(txt):
		var lista_fc: Array[FormChangeEntry] = []
		for mr: RegExMatch in r_row.search_all(m.get_string(2)):
			var fc := FormChangeEntry.new()
			var m_str: String = mr.get_string(1)
			var t_str: String = mr.get_string(2)
			if FormChangeEntry.Method.has(m_str):
				fc.metodo = FormChangeEntry.Method[m_str]
			if SpeciesID.ID.has(t_str):
				fc.especieDestino = SpeciesID.ID[t_str]
			var resto: String = mr.get_string(3)
			var r_tok := RegEx.new()
			r_tok.compile("([A-Z0-9_]+)")
			for mt: RegExMatch in r_tok.search_all(resto):
				var tok: String = mt.get_string(1)
				if ItemID.ID.has(tok):
					fc.item = ItemID.ID[tok]
				elif MoveID.ID.has(tok):
					if fc.move == MoveID.ID.MOVE_NONE:
						fc.move = MoveID.ID[tok]
					else:
						fc.moveNuevo = MoveID.ID[tok]
				elif AbilityID.ID.has(tok):
					fc.ability = AbilityID.ID[tok]
			lista_fc.append(fc)
		_form_change_map[m.get_string(1)] = lista_fc

func _expandir_macros_especies(texto: String) -> String:
	var r_cont := RegEx.new()
	r_cont.compile("\\\\\\r?\\n")
	var unido: String = r_cont.sub(texto, " ", true)

	var macros: Dictionary = {}
	var r_def := RegEx.new()
	r_def.compile("(?m)^\\s*#define\\s+([A-Z0-9_]+)\\(([^)]*)\\)\\s+(.+)$")
	for m: RegExMatch in r_def.search_all(unido):
		var m_name: String = m.get_string(1)
		var params_raw: PackedStringArray = m.get_string(2).split(",")
		var params: PackedStringArray = []
		for p: String in params_raw:
			params.append(p.strip_edges())
		var body: String = m.get_string(3).strip_edges()
		if "SPECIES_" in body or ".baseHP" in body or ".speciesName" in body:
			macros[m_name] = {"params": params, "body": body}

	var resultado: String = unido
	for _pasada: int in range(3):
		var cambio: bool = false
		for m_name: String in macros.keys():
			var info: Dictionary = macros[m_name]
			var params: PackedStringArray = info["params"]
			var body_tpl: String = info["body"]
			var patron: String = "\\b" + m_name + "\\s*\\("
			var r_call := RegEx.new()
			r_call.compile(patron)
			var pos: int = 0
			while true:
				var mc := r_call.search(resultado, pos)
				if mc == null:
					break
				var start_idx: int = mc.get_start()
				var open_paren: int = mc.get_end() - 1
				var close_paren: int = _buscar_cierre(resultado, open_paren, "(", ")")
				if close_paren == -1:
					pos = mc.get_end()
					continue
				var args_str: String = resultado.substr(open_paren + 1, close_paren - open_paren - 1)
				var args: PackedStringArray = _dividir_argumentos(args_str)
				var expandido: String = body_tpl
				for i: int in range(mini(params.size(), args.size())):
					var p_name: String = params[i]
					var a_val: String = args[i].strip_edges()
					expandido = expandido.replace("##" + p_name + "##", a_val)
					expandido = expandido.replace("##" + p_name, a_val)
					expandido = expandido.replace(p_name + "##", a_val)
					var r_tok := RegEx.new()
					r_tok.compile("\\b" + p_name + "\\b")
					expandido = r_tok.sub(expandido, a_val, true)
				resultado = resultado.substr(0, start_idx) + expandido + resultado.substr(close_paren + 1)
				pos = start_idx + expandido.length()
				cambio = true
		if not cambio:
			break
	return resultado

func _dividir_argumentos(s: String) -> PackedStringArray:
	var res: PackedStringArray = []
	var nivel_paren: int = 0
	var nivel_llave: int = 0
	var en_comillas: bool = false
	var inicio: int = 0
	for i: int in range(s.length()):
		var ch: String = s[i]
		if ch == "\"" and (i == 0 or s[i - 1] != "\\"):
			en_comillas = not en_comillas
		elif not en_comillas:
			if ch == "(":
				nivel_paren += 1
			elif ch == ")":
				nivel_paren -= 1
			elif ch == "{":
				nivel_llave += 1
			elif ch == "}":
				nivel_llave -= 1
			elif ch == "," and nivel_paren == 0 and nivel_llave == 0:
				res.append(s.substr(inicio, i - inicio))
				inicio = i + 1
	res.append(s.substr(inicio))
	return res

func _buscar_cierre(texto: String, inicio: int, abrir: String, cerrar: String) -> int:
	var nivel: int = 0
	var en_comillas: bool = false
	for i: int in range(inicio, texto.length()):
		var ch: String = texto[i]
		if ch == "\"" and (i == 0 or texto[i - 1] != "\\"):
			en_comillas = not en_comillas
		elif not en_comillas:
			if ch == abrir:
				nivel += 1
			elif ch == cerrar:
				nivel -= 1
				if nivel == 0:
					return i
	return -1

func _extraer_bloques_especies(texto: String) -> Dictionary:
	var bloques: Dictionary = {}
	var r := RegEx.new()
	r.compile("\\[(SPECIES_[A-Z0-9_]+)\\]\\s*=\\s*\\{")
	for m: RegExMatch in r.search_all(texto):
		var sp_name: String = m.get_string(1)
		var open_brace: int = m.get_end() - 1
		var close_brace: int = _buscar_cierre(texto, open_brace, "{", "}")
		if close_brace != -1:
			bloques[sp_name] = texto.substr(open_brace + 1, close_brace - open_brace - 1)
	return bloques

func _construir_species_data(const_name: String, cuerpo: String) -> SpeciesData:
	var res := SpeciesData.new()
	res.id = SpeciesID.ID[const_name]
	res.baseHP = _extraer_int(cuerpo, "baseHP")
	res.baseAttack = _extraer_int(cuerpo, "baseAttack")
	res.baseDefense = _extraer_int(cuerpo, "baseDefense")
	res.baseSpeed = _extraer_int(cuerpo, "baseSpeed")
	res.baseSpAttack = _extraer_int(cuerpo, "baseSpAttack")
	res.baseSpDefense = _extraer_int(cuerpo, "baseSpDefense")
	res.types.assign(_resolver_types(cuerpo))
	res.catchRate = _extraer_int(cuerpo, "catchRate")
	res.forceTeraType = _resolver_enum(cuerpo, "forceTeraType", PokemonEnums.TypeID, PokemonEnums.TypeID.TYPE_NONE)
	res.expYield = _extraer_int(cuerpo, "expYield")
	res.evYieldHP = _extraer_int(cuerpo, "evYield_HP")
	res.evYieldAttack = _extraer_int(cuerpo, "evYield_Attack")
	res.evYieldDefense = _extraer_int(cuerpo, "evYield_Defense")
	res.evYieldSpeed = _extraer_int(cuerpo, "evYield_Speed")
	res.evYieldSpAttack = _extraer_int(cuerpo, "evYield_SpAttack")
	res.evYieldSpDefense = _extraer_int(cuerpo, "evYield_SpDefense")
	res.itemCommon = _resolver_enum(cuerpo, "itemCommon", ItemID.ID, ItemID.ID.ITEM_NONE)
	res.itemRare = _resolver_enum(cuerpo, "itemRare", ItemID.ID, ItemID.ID.ITEM_NONE)
	res.genderRatio = _resolver_gender_ratio(cuerpo)
	res.eggCycles = _extraer_int(cuerpo, "eggCycles")
	res.friendship = _resolver_friendship(cuerpo)
	res.growthRate = _resolver_enum(cuerpo, "growthRate", PokemonEnums.GrowthRateID, PokemonEnums.GrowthRateID.GROWTH_MEDIUM_SLOW)
	res.eggGroups.assign(_resolver_egg_groups(cuerpo))
	res.abilities.assign(_resolver_abilities(cuerpo))
	res.safariZoneFleetRate = _extraer_int(cuerpo, "safariZoneFleeRate")
	res.categoryName = _extraer_texto(cuerpo, "categoryName")
	res.speciesName = _extraer_texto(cuerpo, "speciesName")
	res.cryID = _resolver_cry(cuerpo, const_name)
	res.natDexNum = _resolver_nat_dex(cuerpo)
	res.height = float(_extraer_int(cuerpo, "height")) / 10.0
	res.weight = float(_extraer_int(cuerpo, "weight")) / 10.0
	res.description = _extraer_texto(cuerpo, "description")
	res.bodyColor = _resolver_enum(cuerpo, "bodyColor", PokemonEnums.BodyColor, PokemonEnums.BodyColor.BODY_COLOR_RED)
	res.frontPicYOffset = _extraer_int(cuerpo, "frontPicYOffset")
	res.backPicYOffset = _extraer_int(cuerpo, "backPicYOffset")
	res.pokemonJumpType = _resolver_enum(cuerpo, "pokemonJumpType", PokemonEnums.JumpType, PokemonEnums.JumpType.PKMN_JUMP_TYPE_NONE)
	res.enemyMonElevation = _extraer_int(cuerpo, "enemyMonElevation")
	res.eggID = _resolver_enum(cuerpo, "eggId", PokemonEnums.EggID, PokemonEnums.EggID.EGG_NONE)

	var lvl_ptr: String = _extraer_identificador(cuerpo, "levelUpLearnset")
	if _level_up_map.has(lvl_ptr):
		res.levelUpLearnset.assign(_level_up_map[lvl_ptr])
	else:
		var fallback_lvl: String = "s" + _const_a_pascal(const_name) + "LevelUpLearnset"
		if _level_up_map.has(fallback_lvl):
			res.levelUpLearnset.assign(_level_up_map[fallback_lvl])

	var teach_ptr: String = _extraer_identificador(cuerpo, "teachableLearnset")
	if _teachable_map.has(teach_ptr):
		res.teachableLearnset.assign(_teachable_map[teach_ptr])
	else:
		var fallback_t: String = "s" + _const_a_pascal(const_name) + "TeachableLearnset"
		if _teachable_map.has(fallback_t):
			res.teachableLearnset.assign(_teachable_map[fallback_t])

	if _egg_moves_map.has(const_name):
		res.eggMoveLearnset.assign(_egg_moves_map[const_name])

	var form_sp_ptr: String = _extraer_identificador(cuerpo, "formSpeciesIdTable")
	if _form_species_map.has(form_sp_ptr):
		res.formSpeciesIDTable.assign(_form_species_map[form_sp_ptr])

	var form_ch_ptr: String = _extraer_identificador(cuerpo, "formChangeTable")
	if _form_change_map.has(form_ch_ptr):
		res.formChangeTable.assign(_form_change_map[form_ch_ptr])

	res.evolutions.assign(_resolver_evolutions(cuerpo))

	res.isRestrictedLegendary = _extraer_bool(cuerpo, "isRestrictedLegendary")
	res.isSubLegendary = _extraer_bool(cuerpo, "isSubLegendary")
	res.isMythical = _extraer_bool(cuerpo, "isMythical")
	res.isUltraBeast = _extraer_bool(cuerpo, "isUltraBeast")
	res.isParadox = _extraer_bool(cuerpo, "isParadox")
	res.isTotem = _extraer_bool(cuerpo, "isTotem")
	res.isMegaEvolution = _extraer_bool(cuerpo, "isMegaEvolution")
	res.isPrimalReversion = _extraer_bool(cuerpo, "isPrimalReversion")
	res.isUltraBurst = _extraer_bool(cuerpo, "isUltraBurst")
	res.isGigantamax = _extraer_bool(cuerpo, "isGigantamax")
	res.isTeraForm = _extraer_bool(cuerpo, "isTeraForm")
	res.isAlolanForm = _extraer_bool(cuerpo, "isAlolanForm")
	res.isGalarianForm = _extraer_bool(cuerpo, "isGalarianForm")
	res.isHisuianForm = _extraer_bool(cuerpo, "isHisuianForm")
	res.isPaldeanForm = _extraer_bool(cuerpo, "isPaldeanForm")
	res.cannotBeTraded = _extraer_bool(cuerpo, "cannotBeTraded")
	res.perfectIVCount = _extraer_int(cuerpo, "perfectIVCount")
	res.dexForceRequired = _extraer_bool(cuerpo, "dexForceRequired")
	res.teachingType.assign(_resolver_teaching_types(cuerpo))
	res.isFrontierBanned = _extraer_bool(cuerpo, "isFrontierBanned")
	res.isSkyBattleBanned = _extraer_bool(cuerpo, "isSkyBattleBanned")
	res.isTelekinesisBanned = _extraer_bool(cuerpo, "isTelekinesisBanned")
	res.isDynamaxBanned = _extraer_bool(cuerpo, "isDynamaxBanned")

	_asignar_graficos(res, const_name, cuerpo)
	return res

func _const_a_pascal(const_name: String) -> String:
	var partes: PackedStringArray = const_name.trim_prefix("SPECIES_").to_lower().split("_")
	var out: String = ""
	for p: String in partes:
		if not p.is_empty():
			out += p.capitalize()
	return out

func _asignar_graficos(res: SpeciesData, const_name: String, cuerpo: String) -> void:
	var slug: String = const_name.trim_prefix("SPECIES_").to_lower()
	var dirs: PackedStringArray = [CARPETA_SPRITES + slug + "/"]

	var front_sym: String = _extraer_identificador(cuerpo, "frontPic")
	if front_sym.begins_with("gMonFrontPic_"):
		var raw_pic: String = front_sym.trim_prefix("gMonFrontPic_")
		var snake_pic: String = _camel_a_snake(raw_pic)
		dirs.append(CARPETA_SPRITES + snake_pic + "/")

	if slug.begins_with("alcremie_"):
		# En pokeemerald: alcremie/<crema>/<dulce>/ o alcremie/<crema>/ (ej. alcremie/vanilla_cream/strawberry/)
		var resto_alc: String = slug.trim_prefix("alcremie_")
		var dulces: PackedStringArray = ["strawberry", "berry", "love", "star", "clover", "flower", "ribbon"]
		var dulce_encontrado: String = ""
		var crema_encontrada: String = resto_alc
		for d: String in dulces:
			if resto_alc.begins_with(d + "_"):
				dulce_encontrado = d
				crema_encontrada = resto_alc.trim_prefix(d + "_")
				break
			elif resto_alc.ends_with("_" + d):
				dulce_encontrado = d
				crema_encontrada = resto_alc.trim_suffix("_" + d)
				break
		if not dulce_encontrado.is_empty():
			dirs.append(CARPETA_SPRITES + "alcremie/" + crema_encontrada + "/" + dulce_encontrado + "/")
			dirs.append(CARPETA_SPRITES + "alcremie/" + dulce_encontrado + "/" + crema_encontrada + "/")
			dirs.append(CARPETA_SPRITES + "alcremie/" + crema_encontrada + "/")
			dirs.append(CARPETA_SPRITES + "alcremie/" + dulce_encontrado + "/")
		else:
			dirs.append(CARPETA_SPRITES + "alcremie/" + crema_encontrada + "/")

	var idx_guion: int = slug.find("_")
	if idx_guion != -1:
		var base_sp: String = slug.substr(0, idx_guion)
		var form_sp: String = slug.substr(idx_guion + 1)
		dirs.append(CARPETA_SPRITES + base_sp + "/" + form_sp + "/")
		dirs.append(CARPETA_SPRITES + base_sp + "/")

	for base_dir: String in dirs:
		_cargar_texturas_desde_dir(res, base_dir)
		if res.frontNormal != null:
			break

	# Respaldo usando el índice real de PNGs del proyecto (para cualquier subcarpeta de Alcremie)
	if res.frontNormal == null and slug.begins_with("alcremie_"):
		var resto_a: String = slug.trim_prefix("alcremie_")
		var crema_a: String = resto_a
		var dulce_a: String = ""
		for d: String in ["strawberry", "berry", "love", "star", "clover", "flower", "ribbon"]:
			if resto_a.begins_with(d + "_"):
				dulce_a = d
				crema_a = resto_a.trim_prefix(d + "_")
				break
			elif resto_a.ends_with("_" + d):
				dulce_a = d
				crema_a = resto_a.trim_suffix("_" + d)
				break
		for k: String in _archivos_sprites_index.keys():
			if k.begins_with("alcremie_") and k.ends_with("_front") and not k.ends_with("_shiny_front"):
				if crema_a in k and (dulce_a.is_empty() or dulce_a in k):
					var ruta_f: String = _archivos_sprites_index[k]
					_cargar_texturas_desde_dir(res, ruta_f.get_base_dir() + "/")
					break
		if res.frontNormal == null:
			for k2: String in _archivos_sprites_index.keys():
				if k2.begins_with("alcremie_") and k2.ends_with("_front") and not k2.ends_with("_shiny_front") and crema_a in k2:
					var ruta_f2: String = _archivos_sprites_index[k2]
					_cargar_texturas_desde_dir(res, ruta_f2.get_base_dir() + "/")
					break

	# Si el icono específico de la forma (ej. Alcremie) vive en la carpeta del dulce o base, complétalo
	if res.icon == null and slug.begins_with("alcremie_"):
		var resto_i: String = slug.trim_prefix("alcremie_")
		for d: String in ["strawberry", "berry", "love", "star", "clover", "flower", "ribbon"]:
			if d in resto_i:
				for cand_icon: String in [
					CARPETA_SPRITES + "alcremie/" + d + "/icon.png",
					CARPETA_SPRITES + "alcremie/vanilla_cream/" + d + "/icon.png",
					CARPETA_SPRITES + "alcremie/icon.png"
				]:
					if ResourceLoader.exists(cand_icon):
						res.icon = load(cand_icon) as Texture2D
						break
				break

func _cargar_texturas_desde_dir(res: SpeciesData, base_dir: String) -> void:
	if res.frontNormal == null and ResourceLoader.exists(base_dir + "front.png"):
		res.frontNormal = load(base_dir + "front.png") as Texture2D
	if res.frontShiny == null and ResourceLoader.exists(base_dir + "front_shiny.png"):
		res.frontShiny = load(base_dir + "front_shiny.png") as Texture2D
	if res.backNormal == null and ResourceLoader.exists(base_dir + "back.png"):
		res.backNormal = load(base_dir + "back.png") as Texture2D
	if res.backShiny == null and ResourceLoader.exists(base_dir + "back_shiny.png"):
		res.backShiny = load(base_dir + "back_shiny.png") as Texture2D
	if res.icon == null and ResourceLoader.exists(base_dir + "icon.png"):
		res.icon = load(base_dir + "icon.png") as Texture2D

	if ResourceLoader.exists(base_dir + "front_f.png"):
		res.frontNormalFem = load(base_dir + "front_f.png") as Texture2D
	elif ResourceLoader.exists(base_dir + "female/front.png"):
		res.frontNormalFem = load(base_dir + "female/front.png") as Texture2D

	if ResourceLoader.exists(base_dir + "front_shiny_f.png"):
		res.frontShinyFem = load(base_dir + "front_shiny_f.png") as Texture2D
	elif ResourceLoader.exists(base_dir + "female/front_shiny.png"):
		res.frontShinyFem = load(base_dir + "female/front_shiny.png") as Texture2D

	if ResourceLoader.exists(base_dir + "back_f.png"):
		res.backNormalFem = load(base_dir + "back_f.png") as Texture2D
	elif ResourceLoader.exists(base_dir + "female/back.png"):
		res.backNormalFem = load(base_dir + "female/back.png") as Texture2D

	if ResourceLoader.exists(base_dir + "back_shiny_f.png"):
		res.backShinyFem = load(base_dir + "back_shiny_f.png") as Texture2D
	elif ResourceLoader.exists(base_dir + "female/back_shiny.png"):
		res.backShinyFem = load(base_dir + "female/back_shiny.png") as Texture2D

	if ResourceLoader.exists(base_dir + "icon_f.png"):
		res.iconFem = load(base_dir + "icon_f.png") as Texture2D
	elif ResourceLoader.exists(base_dir + "female/icon.png"):
		res.iconFem = load(base_dir + "female/icon.png") as Texture2D

func _camel_a_snake(texto: String) -> String:
	var r := RegEx.new()
	r.compile("([a-z0-9])([A-Z])")
	return r.sub(texto, "$1_$2", true).to_lower()

func _resolver_cry(cuerpo: String, const_name: String) -> AudioStream:
	var cry_id: String = _extraer_identificador(cuerpo, "cryId")
	if _cry_map.has(cry_id):
		var ruta_c: String = CARPETA_CRIES + _cry_map[cry_id]
		if ResourceLoader.exists(ruta_c):
			return load(ruta_c) as AudioStream
	var slug: String = const_name.trim_prefix("SPECIES_").to_lower()
	var ruta_directa: String = CARPETA_CRIES + slug + ".wav"
	if ResourceLoader.exists(ruta_directa):
		return load(ruta_directa) as AudioStream
	return null

func _resolver_teaching_types(cuerpo: String) -> Array:
	var lista: Array[PokemonEnums.TypeID] = []
	var r := RegEx.new()
	r.compile("\\.teachingType\\s*=\\s*\\{?([^}\\)\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return lista
	for tok: String in m.get_string(1).split(","):
		var t: String = tok.strip_edges()
		if PokemonEnums.TypeID.has(t):
			lista.append(PokemonEnums.TypeID[t])
	return lista

func _resolver_types(cuerpo: String) -> Array:
	var tipos: Array[PokemonEnums.TypeID] = [PokemonEnums.TypeID.TYPE_NONE, PokemonEnums.TypeID.TYPE_NONE]
	var r := RegEx.new()
	r.compile("\\.types\\s*=\\s*(?:MON_TYPES)?\\(?\\{?([^}\\)\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return tipos
	var tokens: PackedStringArray = m.get_string(1).split(",")
	for i: int in range(mini(2, tokens.size())):
		var t: String = tokens[i].strip_edges()
		if PokemonEnums.TypeID.has(t):
			tipos[i] = PokemonEnums.TypeID[t]
	if tipos[1] == PokemonEnums.TypeID.TYPE_NONE:
		tipos[1] = tipos[0]
	return tipos

func _resolver_egg_groups(cuerpo: String) -> Array:
	var grupos: Array[PokemonEnums.EggGroupID] = [PokemonEnums.EggGroupID.EGG_GROUP_NONE, PokemonEnums.EggGroupID.EGG_GROUP_NONE]
	var r := RegEx.new()
	r.compile("\\.eggGroups\\s*=\\s*(?:MON_EGG_GROUPS)?\\(?\\{?([^}\\)\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return grupos
	var tokens: PackedStringArray = m.get_string(1).split(",")
	for i: int in range(mini(2, tokens.size())):
		var g: String = tokens[i].strip_edges()
		if PokemonEnums.EggGroupID.has(g):
			grupos[i] = PokemonEnums.EggGroupID[g]
	if grupos[1] == PokemonEnums.EggGroupID.EGG_GROUP_NONE:
		grupos[1] = grupos[0]
	return grupos

func _resolver_abilities(cuerpo: String) -> Array:
	var habs: Array[AbilityID.ID] = [AbilityID.ID.ABILITY_NONE, AbilityID.ID.ABILITY_NONE, AbilityID.ID.ABILITY_NONE]
	var r := RegEx.new()
	r.compile("\\.abilities\\s*=\\s*\\{([^}\\n]+)\\}")
	var m := r.search(cuerpo)
	if m == null:
		return habs
	var tokens: PackedStringArray = m.get_string(1).split(",")
	for i: int in range(mini(3, tokens.size())):
		var a: String = tokens[i].strip_edges()
		if AbilityID.ID.has(a):
			habs[i] = AbilityID.ID[a]
	return habs

func _resolver_gender_ratio(cuerpo: String) -> int:
	var r := RegEx.new()
	r.compile("\\.genderRatio\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return 0
	var val: String = m.get_string(1).strip_edges()
	if val == "MON_MALE":
		return PokemonEnums.MON_MALE
	if val == "MON_FEMALE":
		return PokemonEnums.MON_FEMALE
	if val == "MON_GENDERLESS":
		return PokemonEnums.MON_GENDERLESS
	var r_pct := RegEx.new()
	r_pct.compile("PERCENT_FEMALE\\(\\s*(\\d+(?:\\.\\d+)?)\\s*\\)")
	var mp := r_pct.search(val)
	if mp != null:
		return mini(254, int((float(mp.get_string(1)) * 255.0) / 100.0))
	return int(val) if val.is_valid_int() else 0

func _resolver_friendship(cuerpo: String) -> int:
	var r := RegEx.new()
	r.compile("\\.friendship\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null or "STANDARD_FRIENDSHIP" in m.get_string(1):
		return 50
	var val: String = m.get_string(1).strip_edges()
	return int(val) if val.is_valid_int() else 50

func _resolver_nat_dex(cuerpo: String) -> int:
	var r := RegEx.new()
	r.compile("\\.natDexNum\\s*=\\s*([A-Z0-9_]+)")
	var m := r.search(cuerpo)
	if m == null:
		return 0
	var tok: String = m.get_string(1)
	if tok.is_valid_int():
		return int(tok)
	var eq_sp: String = tok.replace("NATIONAL_DEX_", "SPECIES_")
	if SpeciesID.ID.has(eq_sp):
		return SpeciesID.ID[eq_sp]
	return 0

func _resolver_evolutions(cuerpo: String) -> Array:
	var lista: Array[EvolutionEntry] = []
	var r := RegEx.new()
	r.compile("\\.evolutions\\s*=\\s*EVOLUTION\\s*\\(")
	var m := r.search(cuerpo)
	if m == null:
		return lista
	var open_p: int = m.get_end() - 1
	var close_p: int = _buscar_cierre(cuerpo, open_p, "(", ")")
	if close_p == -1:
		return lista
	var inner: String = cuerpo.substr(open_p + 1, close_p - open_p - 1)
	var pos_evo: int = 0
	while pos_evo < inner.length():
		var open_b: int = inner.find("{", pos_evo)
		if open_b == -1:
			break
		var close_b: int = _buscar_cierre(inner, open_b, "{", "}")
		if close_b == -1:
			break
		var fila_str: String = inner.substr(open_b + 1, close_b - open_b - 1)
		pos_evo = close_b + 1
		var args: PackedStringArray = _dividir_argumentos(fila_str)
		if args.size() < 3:
			continue
		var entry := EvolutionEntry.new()
		var method_str: String = args[0].strip_edges()
		var param_str: String = args[1].strip_edges()
		var target_str: String = args[2].strip_edges()

		entry.metodo = _mapear_evo_method(method_str)
		if SpeciesID.ID.has(target_str):
			entry.especieDestino = SpeciesID.ID[target_str]

		entry.param = _resolver_valor_evo(param_str)

		if args.size() >= 4:
			var cond_raw: String = args[3].strip_edges()
			if not cond_raw.is_empty() and cond_raw != "0":
				entry.conditions = _parsear_condiciones_evo(cond_raw)
		lista.append(entry)
	return lista

func _mapear_evo_method(m_str: String) -> PokemonEnums.EvolutionMethod:
	match m_str:
		"EVO_LEVEL", "EVO_LEVEL_DAY", "EVO_LEVEL_NIGHT", "EVO_LEVEL_DUSK", \
		"EVO_LEVEL_MALE", "EVO_LEVEL_FEMALE", "EVO_LEVEL_SPECIFIC_TIME_RANGE", \
		"EVO_LEVEL_ATK_GT_DEF", "EVO_LEVEL_ATK_EQ_DEF", "EVO_LEVEL_ATK_LT_DEF", \
		"EVO_LEVEL_SILCOON", "EVO_LEVEL_CASCOON", "EVO_LEVEL_NINJASK", \
		"EVO_LEVEL_SHEDINJA", "EVO_BEAUTY", "EVO_LEVEL_ITEM", "EVO_LEVEL_ITEM_DAY", \
		"EVO_LEVEL_ITEM_NIGHT", "EVO_LEVEL_MOVE", "EVO_LEVEL_MOVE_TYPE", \
		"EVO_LEVEL_SPECIFIC_MON_IN_PARTY", "EVO_LEVEL_DARK_TYPE_MON_IN_PARTY", \
		"EVO_LEVEL_RAIN", "EVO_LEVEL_FOG", "EVO_LEVEL_SNOW", "EVO_SPECIFIC_MAP", \
		"EVO_SPECIFIC_MAPSEC", "EVO_FRIENDSHIP", "EVO_FRIENDSHIP_DAY", \
		"EVO_FRIENDSHIP_NIGHT", "EVO_FRIENDSHIP_MOVE_TYPE", "EVO_CRITICAL_HITS", \
		"EVO_SCRIPT_TRIGGER_DMG", "EVO_DARK_SCROLL", "EVO_WATER_SCROLL", \
		"EVO_LEVEL_NATURE_AMPED", "EVO_LEVEL_NATURE_LOW_KEY", "EVO_LEVEL_FAMILY_OF_THREE", \
		"EVO_LEVEL_FAMILY_OF_FOUR", "EVO_LEVEL_TWO_SEGMENT", "EVO_LEVEL_THREE_SEGMENT", \
		"EVO_MOVE_TWO_SEGMENT", "EVO_MOVE_THREE_SEGMENT":
			return PokemonEnums.EvolutionMethod.LEVEL
		"EVO_TRADE", "EVO_TRADE_ITEM", "EVO_TRADE_SPECIFIC_MON":
			return PokemonEnums.EvolutionMethod.TRADE
		"EVO_ITEM", "EVO_ITEM_MALE", "EVO_ITEM_FEMALE", "EVO_ITEM_DAY", "EVO_ITEM_NIGHT":
			return PokemonEnums.EvolutionMethod.ITEM
		"EVO_SPLIT_FROM_EVO":
			return PokemonEnums.EvolutionMethod.SPLIT_FROM_EVO
		"EVO_SCRIPT_TRIGGER":
			return PokemonEnums.EvolutionMethod.SCRIPT_TRIGGER
		"EVO_LEVEL_BATTLE_ONLY":
			return PokemonEnums.EvolutionMethod.LEVEL_BATTLE_ONLY
		"EVO_BATTLE_END":
			return PokemonEnums.EvolutionMethod.BATTLE_END
		"EVO_SPIN":
			return PokemonEnums.EvolutionMethod.SPIN
	if PokemonEnums.EvolutionMethod.has(m_str):
		return PokemonEnums.EvolutionMethod[m_str]
	return PokemonEnums.EvolutionMethod.NONE

func _resolver_valor_evo(token: String) -> int:
	var t: String = token.strip_edges()
	if t.is_valid_int():
		return int(t)
	if ItemID.ID.has(t):
		return ItemID.ID[t]
	if MoveID.ID.has(t):
		return MoveID.ID[t]
	if SpeciesID.ID.has(t):
		return SpeciesID.ID[t]
	if PokemonEnums.TypeID.has(t):
		return PokemonEnums.TypeID[t]
	if WeatherID.ID.has(t):
		return WeatherID.ID[t]
	if MapSection.mapID.has(t):
		return MapSection.mapID[t]
	if MapSection.mapRegionID.has(t):
		return MapSection.mapRegionID[t]
	return 0

func _parsear_condiciones_evo(raw: String) -> Dictionary[PokemonEnums.EvolutionCondition, int]:
	var conds: Dictionary[PokemonEnums.EvolutionCondition, int] = {}
	var r := RegEx.new()
	r.compile("(IF_[A-Z0-9_]+)\\s*\\(([^)]*)\\)")
	for m: RegExMatch in r.search_all(raw):
		var c_name: String = m.get_string(1)
		var c_args: PackedStringArray = _dividir_argumentos(m.get_string(2))
		var arg0: String = c_args[0].strip_edges() if not c_args.is_empty() else ""
		var val_int: int = _resolver_valor_evo(arg0)

		match c_name:
			"IF_GENDER":
				if arg0 == "MON_FEMALE":
					conds[PokemonEnums.EvolutionCondition.GENDER_FEMALE] = 1
				else:
					conds[PokemonEnums.EvolutionCondition.GENDER_MALE] = 1
			"IF_TIME":
				if "NIGHT" in arg0:
					conds[PokemonEnums.EvolutionCondition.TIME_NIGHT] = 1
				elif "DUSK" in arg0 or "EVENING" in arg0:
					conds[PokemonEnums.EvolutionCondition.TIME_DUSK] = 1
				else:
					conds[PokemonEnums.EvolutionCondition.TIME_DAY] = 1
			"IF_MIN_FRIENDSHIP":
				conds[PokemonEnums.EvolutionCondition.FRIENDSHIP_MIN] = val_int if val_int > 0 else 160
			"IF_HOLD_ITEM":
				conds[PokemonEnums.EvolutionCondition.HELD_ITEM] = val_int
			"IF_KNOWS_MOVE":
				conds[PokemonEnums.EvolutionCondition.KNOWS_MOVE] = val_int
			"IF_KNOWS_MOVE_TYPE":
				conds[PokemonEnums.EvolutionCondition.KNOWS_MOVE_TYPE] = val_int
			"IF_IN_MAPSEC", "IF_IN_MAP":
				conds[PokemonEnums.EvolutionCondition.LOCATION] = val_int
			"IF_IN_REGION":
				conds[PokemonEnums.EvolutionCondition.IN_REGION] = val_int
			"IF_NOT_IN_REGION":
				conds[PokemonEnums.EvolutionCondition.NOT_IN_REGION] = val_int
			"IF_WEATHER":
				conds[PokemonEnums.EvolutionCondition.WEATHER] = val_int
			"IF_LEVEL_UP_IN_BATTLE", "IF_IN_BATTLE":
				conds[PokemonEnums.EvolutionCondition.LEVEL_UP_IN_BATTLE] = 1
			"IF_TRADE_FOR_SPECIES":
				conds[PokemonEnums.EvolutionCondition.TRADE_FOR_SPECIES] = val_int
			"IF_TRADE_WITH_ITEM":
				conds[PokemonEnums.EvolutionCondition.TRADE_WITH_ITEM] = val_int
			"IF_ATK_GT_DEF":
				conds[PokemonEnums.EvolutionCondition.STAT_ATK_GT_DEF] = 1
			"IF_ATK_LT_DEF":
				conds[PokemonEnums.EvolutionCondition.STAT_ATK_LT_DEF] = 1
			"IF_ATK_EQ_DEF":
				conds[PokemonEnums.EvolutionCondition.STAT_ATK_EQ_DEF] = 1
			"IF_MIN_BEAUTY":
				conds[PokemonEnums.EvolutionCondition.BEAUTY_MIN] = val_int if val_int > 0 else 170
			"IF_CRITICAL_HITS":
				conds[PokemonEnums.EvolutionCondition.CRITICAL_HITS_IN_BATTLE] = val_int if val_int > 0 else 3
			"IF_DAMAGE_TAKEN":
				conds[PokemonEnums.EvolutionCondition.DAMAGE_TAKEN] = val_int if val_int > 0 else 49
			"IF_USE_MOVE":
				conds[PokemonEnums.EvolutionCondition.USE_MOVE_TIMES] = val_int
			"IF_SPIN":
				conds[PokemonEnums.EvolutionCondition.SPIN_DIRECTION] = val_int
			"IF_ITEM_IS_TYPE":
				conds[PokemonEnums.EvolutionCondition.ITEM_IS_TYPE] = val_int
			"IF_PID_LOW", "IF_PID_HIGH":
				conds[PokemonEnums.EvolutionCondition.RANDOM] = 1 if c_name == "IF_PID_HIGH" else 0
	return conds

func _extraer_texto(cuerpo: String, campo: String) -> String:
	var r_macro := RegEx.new()
	r_macro.compile("\\." + campo + "\\s*=\\s*(?:COMPOUND_STRING|_)\\(([\\s\\S]*?)\\),")
	var m := r_macro.search(cuerpo)
	if m != null:
		return _extraer_cadenas_c(m.get_string(1))
	var ptr: String = _extraer_identificador(cuerpo, campo)
	if _shared_strings.has(ptr):
		return _shared_strings[ptr]
	return ""

func _extraer_cadenas_c(bloque_str: String) -> String:
	var r_comillas := RegEx.new()
	r_comillas.compile("\"((?:\\\\\"|[^\"])*)\"")
	var partes: PackedStringArray = []
	for mc: RegExMatch in r_comillas.search_all(bloque_str):
		partes.append(mc.get_string(1))
	return "".join(partes).replace("\\n", "\n").replace("{PKMN}", "Pokémon")

func _extraer_identificador(cuerpo: String, campo: String) -> String:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*([A-Za-z0-9_]+)")
	var m := r.search(cuerpo)
	return m.get_string(1) if m != null else ""

func _resolver_enum(cuerpo: String, campo: String, diccionario_enum: Dictionary, defecto: int) -> int:
	var clave: String = _extraer_identificador(cuerpo, campo)
	if clave.is_empty():
		return defecto
	return diccionario_enum.get(clave, defecto)

func _extraer_int(cuerpo: String, campo: String) -> int:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*(-?\\d+)")
	var m := r.search(cuerpo)
	return int(m.get_string(1)) if m != null else 0

func _extraer_bool(cuerpo: String, campo: String) -> bool:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*TRUE")
	return r.search(cuerpo) != null

func _actualizar_species_dt(entradas: PackedStringArray) -> void:
	var codigo: String = """class_name SpeciesDT
extends RefCounted

const SPECIES_DATA_PATH: Dictionary = {
%s
}

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: SpeciesID.ID) -> SpeciesData:
	if ID == SpeciesID.ID.SPECIES_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID] as SpeciesData
	var Ruta: String = SPECIES_DATA_PATH.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("SpeciesDT: no existe el recurso para especies ID %%d (%%s)" %% [ID, Ruta])
		return null
	var Datos: SpeciesData = load(Ruta) as SpeciesData
	if Datos != null:
		_Cache[ID] = Datos
	return Datos

static func LimpiarCache() -> void:
	_Cache.clear()
""" % ["\n".join(entradas)]
	var file := FileAccess.open(RUTA_SPECIES_DT, FileAccess.WRITE)
	if file != null:
		file.store_string(codigo)
