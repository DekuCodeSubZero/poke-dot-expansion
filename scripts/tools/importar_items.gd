@tool
extends EditorScript

const RUTA_ITEMS_H: String = "C:/Users/ASUS/Downloads/pokeemerald-expansion-master/pokeemerald-expansion-master/src/data/items.h"
const CARPETA_SALIDA: String = "res://data/resources/pokemon/items/"
const RUTA_ITEM_DT: String = "res://scripts/pokemon/items/item_dt.gd"
const CARPETA_ICONOS: String = "res://graphics/items/icons/"

const MACROS_NUMERICAS: Dictionary = {
	"GEM_BOOST_PARAM": 30,
	"TYPE_BOOST_PARAM": 20,
	"POWER_ITEM_BOOST": 8,
	"X_ITEM_STAGES": 2,
	"TREASURE_FACTOR": 2,
	"APRICORN_PRICE": 200,
	"GEM_PRICE": 15000,
	"TYPE_BOOSTING_PRICE": 3000,
	"CONFUSE_BERRY_HEAL_FRACTION": 3,
	"I_REUSABLE_TMS": 1,
	"EXP_100": 100,
	"EXP_800": 800,
	"EXP_3000": 3000,
	"EXP_10000": 10000,
	"EXP_30000": 30000,
	"HOLD_EFFECT_PARAM_ELECTRIC_TERRAIN": 1,
	"HOLD_EFFECT_PARAM_PSYCHIC_TERRAIN": 4,
	"HOLD_EFFECT_PARAM_MISTY_TERRAIN": 2,
	"HOLD_EFFECT_PARAM_GRASSY_TERRAIN": 3,
	"STANDARD_BIKE": 0,
	"MACH_BIKE": 1,
	"ACRO_BIKE": 2,
	"OLD_ROD": 0,
	"GOOD_ROD": 1,
	"SUPER_ROD": 2,
	"FLAVOR_SPICY": 0,
	"FLAVOR_DRY": 1,
	"FLAVOR_SWEET": 2,
	"FLAVOR_BITTER": 3,
	"FLAVOR_SOUR": 4,
}

const ICONOS_ESPECIALES: Dictionary = {
	"QuestionMark": "question_mark",
	"LargePotion": "large_potion",
	"StatusHeal": "status_heal",
	"DittoPowder": "ditto_powder",
	"BattleStatItem": "battle_stat_item",
	"EVFeather": "ev_feather",
	"TypeGem": "type_gem",
	"TerrainSeed": "terrain_seed",
	"InBattleHerb": "in_battle_herb",
	"AuxBottle": "aux_bottle",
	"TeraShard": "tera_shard",
	"NecrozmaFuser": "necrozma_fuser",
	"RelicCoin": "relic_coin",
}

func _run() -> void:
	if not FileAccess.file_exists(RUTA_ITEMS_H):
		push_error("No se encontró items.h en: " + RUTA_ITEMS_H)
		return
	DirAccess.make_dir_recursive_absolute(CARPETA_SALIDA)
	var texto: String = FileAccess.get_file_as_string(RUTA_ITEMS_H)
	texto = _limpiar_preprocesador(texto)

	var regex_bloque := RegEx.new()
	regex_bloque.compile("\\[(ITEM_[A-Z0-9_]+)\\]\\s*=\\s*\\{([\\s\\S]*?)\\n\\s*\\},")

	var entradas_dt: PackedStringArray = ["\tItemID.ID.ITEM_NONE: \"\","]
	var creados: int = 0
	var ball_counter: int = 1

	for match_res: RegExMatch in regex_bloque.search_all(texto):
		var const_name: String = match_res.get_string(1)
		if const_name == "ITEM_NONE" or not ItemID.ID.has(const_name):
			continue

		var cuerpo: String = match_res.get_string(2)
		var res := ItemData.new()
		res.id = ItemID.ID[const_name]
		res.price = _resolver_numero(cuerpo, "price")
		res.secondaryId = _resolver_secondary_id(cuerpo, ball_counter)
		if "BALL_" in cuerpo:
			ball_counter += 1
		res.fieldUseType = _resolver_field_use(cuerpo)
		res.description = _extraer_texto(cuerpo, "description")
		res.itemName = _extraer_texto(cuerpo, "name")
		res.pluralName = _extraer_texto(cuerpo, "pluralName")
		res.holdEffect = _resolver_enum(cuerpo, "holdEffect", ItemEnums.HoldEffectID, ItemEnums.HoldEffectID.HOLD_EFFECT_NONE)
		res.holdEffectParam = _resolver_numero(cuerpo, "holdEffectParam")
		res.importance = _resolver_numero(cuerpo, "importance")
		res.notConsumed = _extraer_bool(cuerpo, "notConsumed")
		res.pocket = _resolver_enum(cuerpo, "pocket", ItemEnums.PocketID, ItemEnums.PocketID.POCKET_ITEMS)
		res.sortType = _resolver_enum(cuerpo, "sortType", ItemEnums.SortType, ItemEnums.SortType.ITEM_TYPE_UNCATEGORIZED)
		res.type = _resolver_item_type(cuerpo)
		res.battleUsage = _resolver_battle_usage(cuerpo)
		res.flingPower = _resolver_numero(cuerpo, "flingPower")
		res.iconPic = _resolver_icono(cuerpo, const_name)

		var slug: String = const_name.trim_prefix("ITEM_").to_lower()
		var ruta_tres: String = CARPETA_SALIDA + slug + ".tres"
		ResourceSaver.save(res, ruta_tres)
		entradas_dt.append("\tItemID.ID.%s: \"%s\"," % [const_name, ruta_tres])
		creados += 1

	_actualizar_item_dt(entradas_dt)
	print("Objetos importados: %d y item_dt.gd actualizado." % creados)

## Elimina directivas #if / #elif / #else / #endif dejando solo la rama principal (#if)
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

func _extraer_texto(cuerpo: String, campo: String) -> String:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*(?:ITEM_NAME|ITEM_PLURAL_NAME|COMPOUND_STRING|_)\\(([\\s\\S]*?)\\),")
	var m := r.search(cuerpo)
	if m == null:
		return ""
	var bloque_str: String = m.get_string(1)
	var r_comillas := RegEx.new()
	r_comillas.compile("\"((?:\\\\\"|[^\"])*)\"")
	var partes: PackedStringArray = []
	for mc: RegExMatch in r_comillas.search_all(bloque_str):
		partes.append(mc.get_string(1))
	return "".join(partes).replace("\\n", "\n").replace("{PKMN}", "Pokémon")

func _resolver_numero(cuerpo: String, campo: String) -> int:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return 0
	var expr: String = m.get_string(1).strip_edges()
	for k: String in MACROS_NUMERICAS.keys():
		expr = expr.replace(k, str(MACROS_NUMERICAS[k]))
	if "?" in expr and ":" in expr:
		var q_idx: int = expr.find("?")
		var c_idx: int = expr.find(":", q_idx)
		if q_idx != -1 and c_idx != -1:
			expr = expr.substr(q_idx + 1, c_idx - q_idx - 1).strip_edges()
	if "*" in expr:
		var mults: PackedStringArray = expr.split("*")
		var total: int = 1
		for p: String in mults:
			var n: int = _extraer_primer_entero(p)
			if n != 0:
				total *= n
		return total
	return _extraer_primer_entero(expr)

func _extraer_primer_entero(s: String) -> int:
	var r := RegEx.new()
	r.compile("(-?\\d+)")
	var m := r.search(s)
	return int(m.get_string(1)) if m != null else 0

func _resolver_secondary_id(cuerpo: String, ball_index: int) -> int:
	var r := RegEx.new()
	r.compile("\\.secondaryId\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return 0
	var token: String = m.get_string(1).strip_edges()
	if token.is_valid_int():
		return int(token)
	if MACROS_NUMERICAS.has(token):
		return MACROS_NUMERICAS[token]
	if token.begins_with("BALL_"):
		return ball_index
	if PokemonEnums.TypeID.has(token):
		return PokemonEnums.TypeID[token]
	if PokemonEnums.NatureID.has(token):
		return PokemonEnums.NatureID[token]
	if PokemonEnums.statID.has(token):
		return PokemonEnums.statID[token]
	if MoveID.ID.has(token):
		return MoveID.ID[token]
	if ItemID.ID.has(token):
		return ItemID.ID[token]
	return 0

func _resolver_item_type(cuerpo: String) -> int:
	var r := RegEx.new()
	r.compile("\\.type\\s*=\\s*([A-Z0-9_]+)")
	var m := r.search(cuerpo)
	if m == null:
		return 0
	match m.get_string(1):
		"ITEM_USE_MAIL": return 1
		"ITEM_USE_PARTY_MENU": return 2
		"ITEM_USE_FIELD": return 3
		"ITEM_USE_PBLOCK_CASE": return 4
		"ITEM_USE_BAG_MENU": return 5
		"ITEM_USE_PARTY_MENU_MOVES": return 6
		"ITEM_USE_BATTLER": return 7
		"EVO_HELD_ITEM_TYPE": return 5
	return 0

func _resolver_field_use(cuerpo: String) -> ItemEnums.FieldUseType:
	var r := RegEx.new()
	r.compile("\\.fieldUseFunc\\s*=\\s*([A-Za-z0-9_]+)")
	var m := r.search(cuerpo)
	if m == null:
		return ItemEnums.FieldUseType.NONE
	var fn: String = m.get_string(1)
	if "CannotUse" in fn or fn == "NULL" or fn == "EVO_HELD_ITEM_FIELD_FUNC":
		return ItemEnums.FieldUseType.NONE
	if "Medicine" in fn or "Vitamin" in fn or "RareCandy" in fn or "PpUp" in fn or "PPUp" in fn or "PPRecovery" in fn or "Mint" in fn or "Ability" in fn or "SacredAsh" in fn or "ReduceEV" in fn or "ResetEV" in fn or "DynamaxCandy" in fn:
		return ItemEnums.FieldUseType.MEDICINE
	if "EvoStone" in fn or "EvolutionStone" in fn:
		return ItemEnums.FieldUseType.EVO_STONE
	if "TMHM" in fn:
		return ItemEnums.FieldUseType.TM_HM
	if "Repel" in fn or "Lure" in fn or "Flute" in fn or "Honey" in fn:
		return ItemEnums.FieldUseType.REPEL
	if "EscapeRope" in fn:
		return ItemEnums.FieldUseType.ESCAPE_ROPE
	if "Bike" in fn:
		return ItemEnums.FieldUseType.BIKE
	if "Rod" in fn:
		return ItemEnums.FieldUseType.FISHING_ROD
	if "Itemfinder" in fn:
		return ItemEnums.FieldUseType.ITEMFINDER
	if "Berry" in fn:
		return ItemEnums.FieldUseType.BERRY
	return ItemEnums.FieldUseType.KEY_ITEM_SCRIPT

func _resolver_battle_usage(cuerpo: String) -> ItemEnums.BattleUseType:
	var r := RegEx.new()
	r.compile("\\.battleUsage\\s*=\\s*([A-Z0-9_]+)")
	var m := r.search(cuerpo)
	if m == null:
		return ItemEnums.BattleUseType.NONE
	var val: String = m.get_string(1)
	if "BALL" in val:
		return ItemEnums.BattleUseType.POKE_BALL
	if "RESTORE" in val or "HEAL" in val or "CURE" in val or "REVIVE" in val or "BERRY" in val or "FLUTE" in val:
		return ItemEnums.BattleUseType.MEDICINE
	if "STAT" in val or "FOCUS_ENERGY" in val or "MIST" in val:
		return ItemEnums.BattleUseType.X_ITEM
	if "ESCAPE" in val:
		return ItemEnums.BattleUseType.ESCAPE
	return ItemEnums.BattleUseType.NONE

func _resolver_icono(cuerpo: String, const_name: String) -> Texture2D:
	var r := RegEx.new()
	r.compile("\\.iconPic\\s*=\\s*gItemIcon_([A-Za-z0-9_]+)")
	var m := r.search(cuerpo)
	var candidatos: PackedStringArray = []
	if m != null:
		var camel: String = m.get_string(1)
		if ICONOS_ESPECIALES.has(camel):
			candidatos.append(ICONOS_ESPECIALES[camel] + ".png")
		candidatos.append(_camel_a_snake(camel) + ".png")
	candidatos.append(const_name.trim_prefix("ITEM_").to_lower() + ".png")

	for archivo: String in candidatos:
		var ruta: String = CARPETA_ICONOS + archivo
		if ResourceLoader.exists(ruta):
			return load(ruta) as Texture2D
	return null

func _camel_a_snake(texto: String) -> String:
	var r := RegEx.new()
	r.compile("([a-z0-9])([A-Z])")
	return r.sub(texto, "$1_$2", true).to_lower()

func _resolver_enum(cuerpo: String, campo: String, diccionario_enum: Dictionary, defecto: int) -> int:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*([A-Z0-9_]+)")
	var m := r.search(cuerpo)
	if m == null:
		return defecto
	var clave: String = m.get_string(1)
	return diccionario_enum.get(clave, defecto)

func _extraer_bool(cuerpo: String, campo: String) -> bool:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*TRUE")
	return r.search(cuerpo) != null

func _actualizar_item_dt(entradas: PackedStringArray) -> void:
	var codigo: String = """class_name ItemDT
extends RefCounted

const ITEM_DATA_PATH: Dictionary = {
%s
}

static var _Cache: Dictionary = {}

static func ObtenerDatos(ID: ItemID.ID) -> ItemData:
	if ID == ItemID.ID.ITEM_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID] as ItemData
	var Ruta: String = ITEM_DATA_PATH.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("ItemDT: no existe recurso para objeto ID %%d (%%s)" %% [ID, Ruta])
		return null
	var Datos: ItemData = load(Ruta) as ItemData
	if Datos != null:
		_Cache[ID] = Datos
	return Datos

static func LimpiarCache() -> void:
	_Cache.clear()
""" % ["\n".join(entradas)]
	var file := FileAccess.open(RUTA_ITEM_DT, FileAccess.WRITE)
	if file != null:
		file.store_string(codigo)
