@tool
extends EditorScript

const RUTA_MOVES_H: String = "C:/Users/ASUS/Downloads/pokeemerald-expansion-master/pokeemerald-expansion-master/src/data/moves_info.h"
const CARPETA_SALIDA: String = "res://data/resources/pokemon/moves/"
const RUTA_MOVE_DT: String = "res://scripts/pokemon/moves/move_dt.gd"

const MACROS_MOVES: Dictionary = {
	"GEN_1": 1,
	"GEN_2": 2,
	"GEN_3": 3,
	"GEN_4": 4,
	"GEN_5": 5,
	"GEN_6": 6,
	"GEN_7": 7,
	"GEN_8": 8,
	"GEN_9": 9,
	"GEN_CHAMPIONS": 9,
	"GEN_LATEST": 9,
	"B_UPDATED_MOVE_DATA": 9,
	"B_UPDATED_MOVE_TYPES": 9,
	"B_UPDATED_MOVE_FLAGS": 9,
	"B_HEAL_BLOCKING": 9,
	"B_TOXIC_NEVER_MISS": 9,
	"B_SHEER_COLD_IMMUNITY": 9,
	"B_SHEER_COLD_ACC": 9,
	"B_HIDDEN_POWER_DMG": 9,
	"B_MINIMIZE_EVASION": 9,
	"B_KINGS_SHIELD_LOWER_ATK": 9,
	"B_FELL_STINGER_STAT_RAISE": 9,
	"B_SKETCH_BANS": 9,
	"B_EXTRAPOLATED_MOVE_FLAGS": 1,
	"STAT_CHANGE_FORCE_MAX": 7,
	"STATUS1_PARALYSIS": 5,
	"STATUS1_SLEEP": 1,
	"STATUS1_BURN": 3,
	"STATUS1_PSN_ANY": 2,
	"STATUS1_ANY": 255,
	"VOLATILE_CRITICAL_HIT_BOOST": 1,
	"MOVE_FIRST_IMPRESSION": 1,
	"STAT_SWAP_OFFENSIVE": 1,
	"STAT_SWAP_DEFENSIVE": 2,
	"STAT_SWAP_ALL": 3,
}

func _run() -> void:
	if not FileAccess.file_exists(RUTA_MOVES_H):
		push_error("No se encontró moves_info.h en: " + RUTA_MOVES_H)
		return
	DirAccess.make_dir_recursive_absolute(CARPETA_SALIDA)
	var texto: String = FileAccess.get_file_as_string(RUTA_MOVES_H)
	texto = _limpiar_preprocesador(texto)
	texto = texto.replace("\"BINDING_TURNS\"", "4 or 5")

	var entradas_dt: PackedStringArray = ["\tMoveID.ID.MOVE_NONE: \"\","]
	var creados: int = 0

	var bloques: Array[Dictionary] = _extraer_bloques_moves(texto)
	for b: Dictionary in bloques:
		var const_name: String = b["name"]
		if const_name == "MOVE_NONE" or not MoveID.ID.has(const_name):
			continue
		var cuerpo: String = b["body"]
		var res := MoveData.new()
		res.id = MoveID.ID[const_name]
		res.moveName = _extraer_texto(cuerpo, "name")
		res.description = _extraer_texto(cuerpo, "description")
		res.effect = _resolver_enum(cuerpo, "effect", MoveEnums.BattleEffect, MoveEnums.BattleEffect.EFFECT_HIT)
		res.type = _resolver_enum(cuerpo, "type", PokemonEnums.TypeID, PokemonEnums.TypeID.TYPE_NONE)
		res.category = _resolver_categoria(cuerpo)
		res.power = _resolver_numero(cuerpo, "power")
		res.accuracy = _resolver_numero(cuerpo, "accuracy")
		res.target = _resolver_target(cuerpo)
		res.pp = _resolver_numero(cuerpo, "pp")
		res.zMoveValue = _resolver_z_move(cuerpo)
		res.priority = _resolver_numero(cuerpo, "priority")
		res.strikeCount = maxi(1, _resolver_numero(cuerpo, "strikeCount"))
		res.multiHit = _resolver_bool(cuerpo, "multiHit")
		res.explosion = _resolver_bool(cuerpo, "explosion")
		res.criticalHitStage = _resolver_numero(cuerpo, "criticalHitStage")
		res.alwaysCriticalHit = _resolver_bool(cuerpo, "alwaysCriticalHit")

		# Banderas
		res.makesContact = _resolver_bool(cuerpo, "makesContact")
		res.ignoresProtect = _resolver_bool(cuerpo, "ignoresProtect")
		res.magicCoatAffected = _resolver_bool(cuerpo, "magicCoatAffected")
		res.snatchAffected = _resolver_bool(cuerpo, "snatchAffected")
		res.ignoresKingsRock = _resolver_bool(cuerpo, "ignoresKingsRock")
		res.punchingMove = _resolver_bool(cuerpo, "punchingMove")
		res.bitingMove = _resolver_bool(cuerpo, "bitingMove")
		res.pulseMove = _resolver_bool(cuerpo, "pulseMove")
		res.soundMove = _resolver_bool(cuerpo, "soundMove")
		res.ballisticMove = _resolver_bool(cuerpo, "ballisticMove")
		res.powderMove = _resolver_bool(cuerpo, "powderMove")
		res.danceMove = _resolver_bool(cuerpo, "danceMove")
		res.windMove = _resolver_bool(cuerpo, "windMove")
		res.slicingMove = _resolver_bool(cuerpo, "slicingMove")
		res.healingMove = _resolver_bool(cuerpo, "healingMove")
		res.minimizeDoubleDamage = _resolver_bool(cuerpo, "minimizeDoubleDamage")
		res.ignoresTargetAbility = _resolver_bool(cuerpo, "ignoresTargetAbility")
		res.ignoresTargetDefenseEvasionStages = _resolver_bool(cuerpo, "ignoresTargetDefenseEvasionStages")
		res.damagesUnderground = _resolver_bool(cuerpo, "damagesUnderground")
		res.damagesUnderwater = _resolver_bool(cuerpo, "damagesUnderwater")
		res.damagesAirborne = _resolver_bool(cuerpo, "damagesAirborne")
		res.damagesAirborneDoubleDamage = _resolver_bool(cuerpo, "damagesAirborneDoubleDamage")
		res.ignoreTypeIfFlyingAndUngrounded = _resolver_bool(cuerpo, "ignoreTypeIfFlyingAndUngrounded")
		res.thawsUser = _resolver_bool(cuerpo, "thawsUser")
		res.ignoresSubstitute = _resolver_bool(cuerpo, "ignoresSubstitute")
		res.forcePressure = _resolver_bool(cuerpo, "forcePressure")
		res.cantUseTwice = _resolver_bool(cuerpo, "cantUseTwice")
		res.alwaysHitsInRain = _resolver_bool(cuerpo, "alwaysHitsInRain")
		res.accuracy50InSun = _resolver_bool(cuerpo, "accuracy50InSun")
		res.alwaysHitsInHailSnow = _resolver_bool(cuerpo, "alwaysHitsInHailSnow")
		res.alwaysHitsOnSameType = _resolver_bool(cuerpo, "alwaysHitsOnSameType")
		res.noAffectOnSameTypeTarget = _resolver_bool(cuerpo, "noAffectOnSameTypeTarget")
		res.accDecreaseIfUserNotSameType = _resolver_bool(cuerpo, "accDecreaseIfUserNotSameType")

		# Banderas de restriccion
		res.gravityBanned = _resolver_bool(cuerpo, "gravityBanned")
		res.mirrorMoveBanned = _resolver_bool(cuerpo, "mirrorMoveBanned")
		res.meFirstBanned = _resolver_bool(cuerpo, "meFirstBanned")
		res.mimicBanned = _resolver_bool(cuerpo, "mimicBanned")
		res.metronomeBanned = _resolver_bool(cuerpo, "metronomeBanned")
		res.copycatBanned = _resolver_bool(cuerpo, "copycatBanned")
		res.assistBanned = _resolver_bool(cuerpo, "assistBanned")
		res.sleepTalkBanned = _resolver_bool(cuerpo, "sleepTalkBanned")
		res.instructBanned = _resolver_bool(cuerpo, "instructBanned")
		res.encoreBanned = _resolver_bool(cuerpo, "encoreBanned")
		res.parentalBondBanned = _resolver_bool(cuerpo, "parentalBondBanned")
		res.skyBattleBanned = _resolver_bool(cuerpo, "skyBattleBanned")
		res.sketchBanned = _resolver_bool(cuerpo, "sketchBanned")
		res.dampBanned = _resolver_bool(cuerpo, "dampBanned")
		res.validApprenticeMove = _resolver_bool(cuerpo, "validApprenticeMove")

		# Argumento principal
		_parsear_argumento_principal(cuerpo, res)

		# Efectos secundarios (ADDITIONAL_EFFECTS)
		res.additionalEffects = _parsear_additional_effects(cuerpo)

		var slug: String = const_name.trim_prefix("MOVE_").to_lower()
		var ruta_tres: String = CARPETA_SALIDA + slug + ".tres"
		ResourceSaver.save(res, ruta_tres)
		entradas_dt.append("\tMoveID.ID.%s: \"%s\"," % [const_name, ruta_tres])
		creados += 1

	_actualizar_move_dt(entradas_dt)
	print("Movimientos importados: %d y move_dt.gd actualizado." % creados)

func _extraer_bloques_moves(texto: String) -> Array[Dictionary]:
	var resultado: Array[Dictionary] = []
	var r := RegEx.new()
	r.compile("\\[(MOVE_[A-Z0-9_]+)\\]\\s*=\\s*\\{")
	var pos: int = 0
	while pos < texto.length():
		var m := r.search(texto, pos)
		if m == null:
			break
		var nombre: String = m.get_string(1)
		var inicio_llave: int = m.get_end() - 1
		var profundidad: int = 0
		var i: int = inicio_llave
		while i < texto.length():
			var ch: String = texto[i]
			if ch == "{":
				profundidad += 1
			elif ch == "}":
				profundidad -= 1
				if profundidad == 0:
					break
			i += 1
		if i < texto.length():
			resultado.append({
				"name": nombre,
				"body": texto.substr(inicio_llave + 1, i - inicio_llave - 1)
			})
			pos = i + 1
		else:
			break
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

func _extraer_texto(cuerpo: String, campo: String) -> String:
	var r := RegEx.new()
	r.compile("\\." + campo + "\\s*=\\s*(?:COMPOUND_STRING|_)\\(([\\s\\S]*?)\\),")
	var m := r.search(cuerpo)
	if m == null:
		return ""
	var bloque_str: String = m.get_string(1)
	var r_comillas := RegEx.new()
	r_comillas.compile("\"((?:\\\\\"|[^\"])*)\"")
	var partes: PackedStringArray = []
	for mc: RegExMatch in r_comillas.search_all(bloque_str):
		partes.append(mc.get_string(1))
	return "".join(partes).replace("\\n", "\n")

func _evaluar_token(expr: String) -> String:
	var s: String = expr.strip_edges()
	if "?" in s and ":" in s:
		var q_idx: int = s.find("?")
		var c_idx: int = s.find(":", q_idx)
		if q_idx != -1 and c_idx != -1:
			s = s.substr(q_idx + 1, c_idx - q_idx - 1).strip_edges()
	if s.begins_with("(") and s.ends_with(")"):
		s = s.substr(1, s.length() - 2).strip_edges()
	return s

func _resolver_numero(cuerpo: String, campo: String) -> int:
	var r := RegEx.new()
	r.compile("(?:^|\\n)\\s*\\." + campo + "\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return 0
	var expr: String = _evaluar_token(m.get_string(1))
	for k: String in MACROS_MOVES.keys():
		expr = expr.replace(k, str(MACROS_MOVES[k]))
	var r_int := RegEx.new()
	r_int.compile("(-?\\d+)")
	var mi := r_int.search(expr)
	return int(mi.get_string(1)) if mi != null else 0

func _resolver_bool(cuerpo: String, campo: String) -> bool:
	var r := RegEx.new()
	r.compile("(?:^|\\n)\\s*\\." + campo + "\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return false
	var expr: String = _evaluar_token(m.get_string(1))
	if expr == "TRUE" or expr == "1":
		return true
	if expr == "FALSE" or expr == "0":
		return false
	for k: String in MACROS_MOVES.keys():
		if expr == k:
			return int(MACROS_MOVES[k]) != 0
	if ">=" in expr or "==" in expr or "<" in expr:
		return true
	return false

func _resolver_enum(cuerpo: String, campo: String, diccionario_enum: Dictionary, defecto: int) -> int:
	var r := RegEx.new()
	r.compile("(?:^|\\n)\\s*\\." + campo + "\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return defecto
	var clave: String = _evaluar_token(m.get_string(1))
	return diccionario_enum.get(clave, defecto)

func _resolver_categoria(cuerpo: String) -> MoveEnums.Category:
	var r := RegEx.new()
	r.compile("\\.category\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return MoveEnums.Category.PHYSICAL
	match _evaluar_token(m.get_string(1)):
		"DAMAGE_CATEGORY_NONE": return MoveEnums.Category.NONE
		"DAMAGE_CATEGORY_PHYSICAL": return MoveEnums.Category.PHYSICAL
		"DAMAGE_CATEGORY_SPECIAL": return MoveEnums.Category.SPECIAL
		"DAMAGE_CATEGORY_STATUS": return MoveEnums.Category.STATUS
	return MoveEnums.Category.PHYSICAL

func _resolver_target(cuerpo: String) -> MoveEnums.Target:
	var r := RegEx.new()
	r.compile("\\.target\\s*=\\s*([^,\\n]+)")
	var m := r.search(cuerpo)
	if m == null:
		return MoveEnums.Target.SELECTED
	match _evaluar_token(m.get_string(1)):
		"TARGET_SELECTED", "TARGET_SMART", "TARGET_OPPONENT": return MoveEnums.Target.SELECTED
		"TARGET_DEPENDS": return MoveEnums.Target.DEPENDS
		"TARGET_USER_OR_SELECTED", "TARGET_USER_OR_ALLY": return MoveEnums.Target.USER_OR_SELECTED
		"TARGET_RANDOM": return MoveEnums.Target.RANDOM
		"TARGET_BOTH": return MoveEnums.Target.BOTH
		"TARGET_USER": return MoveEnums.Target.USER
		"TARGET_FOES_AND_ALLY": return MoveEnums.Target.FOES_AND_ALLY
		"TARGET_OPPONENTS_FIELD": return MoveEnums.Target.OPPONENTS_FIELD
		"TARGET_ALLY", "TARGET_USER_AND_ALLY": return MoveEnums.Target.ALLY
		"TARGET_ALL_BATTLERS", "TARGET_FIELD": return MoveEnums.Target.ALL_BATTLERS
	return MoveEnums.Target.SELECTED

func _resolver_z_move(cuerpo: String) -> int:
	var r := RegEx.new()
	r.compile("\\.zMove\\s*=\\s*\\{([^}]+)\\}")
	var m := r.search(cuerpo)
	if m == null:
		return 0
	var inner: String = m.get_string(1)
	var r_eff := RegEx.new()
	r_eff.compile("\\.effect\\s*=\\s*([A-Z0-9_]+)")
	var me := r_eff.search(inner)
	if me != null and MoveEnums.ZEffectID.has(me.get_string(1)):
		return MoveEnums.ZEffectID[me.get_string(1)]
	var r_pow := RegEx.new()
	r_pow.compile("\\.powerOverride\\s*=\\s*(\\d+)")
	var mp := r_pow.search(inner)
	if mp != null:
		return int(mp.get_string(1))
	return 0

func _parsear_argumento_principal(cuerpo: String, res: MoveData) -> void:
	var r_two := RegEx.new()
	r_two.compile("\\.argument\\.twoTurnAttack\\s*=\\s*\\{([^}]+)\\}")
	var mt := r_two.search(cuerpo)
	if mt != null:
		var inner: String = mt.get_string(1)
		if "STATE_UNDERGROUND" in inner: res.semiInvulnerableState = MoveEnums.SemiInvulnerable.UNDERGROUND
		elif "STATE_UNDERWATER" in inner: res.semiInvulnerableState = MoveEnums.SemiInvulnerable.UNDERWATER
		elif "STATE_ON_AIR" in inner: res.semiInvulnerableState = MoveEnums.SemiInvulnerable.ON_AIR
		elif "STATE_PHANTOM_FORCE" in inner: res.semiInvulnerableState = MoveEnums.SemiInvulnerable.PHANTOM
		elif "STATE_SKY_DROP" in inner: res.semiInvulnerableState = MoveEnums.SemiInvulnerable.SKY_DROP
		var r_w := RegEx.new()
		r_w.compile("\\.weather\\s*=\\s*([A-Z0-9_]+)")
		var mw := r_w.search(inner)
		if mw != null and MoveEnums.BattleWeather.has(mw.get_string(1)):
			res.twoTurnWeather = MoveEnums.BattleWeather[mw.get_string(1)]

	var r_tb := RegEx.new()
	r_tb.compile("\\.argument\\.terrainBoost\\s*=\\s*\\{([^}]+)\\}")
	var mtb := r_tb.search(cuerpo)
	if mtb != null:
		var inner: String = mtb.get_string(1)
		var r_t := RegEx.new()
		r_t.compile("\\.terrain\\s*=\\s*([A-Z0-9_]+)")
		var m_t := r_t.search(inner)
		if m_t != null and MoveEnums.BattleTerrain.has(m_t.get_string(1)):
			res.boostTerrain = MoveEnums.BattleTerrain[m_t.get_string(1)]
		res.terrainBoostPercent = _resolver_numero(inner, "percent")
		if "GROUND_CHECK_USER" in inner: res.terrainGroundCheck = MoveEnums.TerrainGroundCheck.GROUNDED
		elif "GROUND_CHECK_TARGET" in inner: res.terrainGroundCheck = MoveEnums.TerrainGroundCheck.UNGROUNDED
		res.terrainHitsBothFoes = "hitsBothFoes = TRUE" in inner

	var r_pl := RegEx.new()
	r_pl.compile("\\.argument\\.pledge\\s*=\\s*\\{([^}]+)\\}")
	var mpl := r_pl.search(cuerpo)
	if mpl != null:
		var inner: String = mpl.get_string(1)
		res.pledgeComboMove = _resolver_enum(inner, "comboMove", MoveID.ID, MoveID.ID.MOVE_NONE)
		res.pledgeResultMove = _resolver_enum(inner, "resultMove", MoveID.ID, MoveID.ID.MOVE_NONE)

	var r_arg := RegEx.new()
	r_arg.compile("\\.argument\\s*=\\s*\\{([^}]+)\\}")
	var ma := r_arg.search(cuerpo)
	if ma != null:
		var inner: String = ma.get_string(1)
		res.fixedDamage = _resolver_numero(inner, "fixedDamage")
		res.damagePercentage = _resolver_numero(inner, "damagePercentage")
		res.recoilPercentage = _resolver_numero(inner, "recoilPercentage")
		res.secondaryEffectChance = _resolver_numero(inner, "secondaryEffectChance")
		res.argStatus = _resolver_numero(inner, "status")
		res.moveProperty = _resolver_numero(inner, "moveProperty")
		res.protectMethod = _resolver_enum(inner, "protectMethod", MoveEnums.ProtectMethod, MoveEnums.ProtectMethod.PROTECT_NONE)
		res.holdEffect = _resolver_enum(inner, "holdEffect", ItemEnums.HoldEffectID, ItemEnums.HoldEffectID.HOLD_EFFECT_NONE)
		res.argType = _resolver_enum(inner, "type", PokemonEnums.TypeID, PokemonEnums.TypeID.TYPE_NONE)
		res.overwriteAbility = _resolver_enum(inner, "overwriteAbility", AbilityID.ID, AbilityID.ID.ABILITY_NONE)
		res.weatherType = _resolver_enum(inner, "weatherType", MoveEnums.BattleWeather, MoveEnums.BattleWeather.BATTLE_WEATHER_NONE)
		res.terrainType = _resolver_enum(inner, "terrainType", MoveEnums.BattleTerrain, MoveEnums.BattleTerrain.B_TERRAIN_NONE)
		var r_nvs := RegEx.new()
		r_nvs.compile("\\.nonVolatileStatus\\s*=\\s*([A-Z0-9_]+)")
		var mnvs := r_nvs.search(inner)
		if mnvs != null and MoveEnums.SecondaryEffect.has(mnvs.get_string(1)):
			res.nonVolatileStatus = MoveEnums.SecondaryEffect[mnvs.get_string(1)]
		if "reflectDamage" in inner:
			res.reflectDamagePercent = _resolver_numero(inner, "reflectDamage.damagePercent")
			var cats: int = 0
			if "DAMAGE_CATEGORY_PHYSICAL" in inner: cats |= 1
			if "DAMAGE_CATEGORY_SPECIAL" in inner: cats |= 2
			if "DAMAGE_CATEGORY_STATUS" in inner: cats |= 4
			res.reflectDamageCategories = cats
		if "speciesPowerOverride" in inner:
			res.overrideSpecies = _resolver_enum(inner, "speciesPowerOverride.species", SpeciesID.ID, SpeciesID.ID.SPECIES_NONE)
			res.overridePower = _resolver_numero(inner, "speciesPowerOverride.power")
			res.overrideNumOfHits = _resolver_numero(inner, "speciesPowerOverride.numOfHits")

func _parsear_additional_effects(cuerpo: String) -> Array[MoveAdditionalEffect]:
	var lista: Array[MoveAdditionalEffect] = []
	var idx: int = cuerpo.find(".additionalEffects")
	if idx == -1:
		return lista
	var paren_inicio: int = cuerpo.find("(", idx)
	if paren_inicio == -1:
		return lista
	var prof: int = 0
	var i: int = paren_inicio
	while i < cuerpo.length():
		if cuerpo[i] == "(": prof += 1
		elif cuerpo[i] == ")":
			prof -= 1
			if prof == 0: break
		i += 1
	var bloque: String = cuerpo.substr(paren_inicio + 1, i - paren_inicio - 1)
	var pos: int = 0
	while pos < bloque.length():
		var b_ini: int = bloque.find("{", pos)
		if b_ini == -1: break
		var b_prof: int = 0
		var j: int = b_ini
		while j < bloque.length():
			if bloque[j] == "{": b_prof += 1
			elif bloque[j] == "}":
				b_prof -= 1
				if b_prof == 0: break
			j += 1
		var sub: String = bloque.substr(b_ini + 1, j - b_ini - 1)
		var eff := MoveAdditionalEffect.new()
		eff.moveEffect = _resolver_secondary_effect(sub)
		eff.chance = _resolver_numero(sub, "chance")
		eff.selfTarget = _resolver_bool(sub, "self")
		eff.onlyIfTargetRaisedStats = _resolver_bool(sub, "onlyIfTargetRaisedStats")
		eff.onChargeTurnOnly = _resolver_bool(sub, "onChargeTurnOnly")
		eff.sheerForceOverride = _resolver_bool(sub, "sheerForceOverride")
		eff.preAttackEffect = _resolver_bool(sub, "preAttackEffect")
		eff.onSide = _resolver_bool(sub, "onSide")
		eff.pledgeCombo = _resolver_bool(sub, "pledgeCombo")

		var signo: int = -1 if "STAT_MINUS" in sub else 1
		eff.stageAtk = signo * _resolver_numero(sub, "attack")
		eff.stageDef = signo * _resolver_numero(sub, "defense")
		eff.stageSpAtk = signo * _resolver_numero(sub, "spAtk")
		eff.stageSpDef = signo * _resolver_numero(sub, "spDef")
		eff.stageSpeed = signo * _resolver_numero(sub, "speed")
		eff.stageAccuracy = signo * _resolver_numero(sub, "accuracy")
		eff.stageEvasion = signo * _resolver_numero(sub, "evasion")

		var absorb: int = _resolver_numero(sub, "absorbPercentage")
		if absorb == 0:
			absorb = _resolver_numero(sub, "argument.absorbPercentage")
		var frac: int = _resolver_numero(sub, "maxHpFraction")
		if frac == 0:
			frac = _resolver_numero(sub, "argument.maxHpFraction")
		if absorb > 0:
			eff.porcentaje = absorb
		elif frac > 0:
			eff.porcentaje = int(100 / frac)

		eff.tipo = _resolver_enum(sub, "type", PokemonEnums.TypeID, PokemonEnums.TypeID.TYPE_NONE)
		eff.habilidad = _resolver_enum(sub, "overwriteAbility", AbilityID.ID, AbilityID.ID.ABILITY_NONE)
		eff.sala = _resolver_enum(sub, "roomType", MoveEnums.BattleRoom, MoveEnums.BattleRoom.B_ROOM_TRICK)

		var r_rnd := RegEx.new()
		r_rnd.compile("randomMoveEffects\\s*=\\s*\\{([^}]+)\\}")
		var mr := r_rnd.search(sub)
		if mr != null:
			var arr_rnd: Array[MoveEnums.SecondaryEffect] = []
			for tok: String in mr.get_string(1).split(","):
				var clean: String = tok.strip_edges().replace("MOVE_EFFECT_FREEZE_OR_FROSTBITE", "MOVE_EFFECT_FROSTBITE")
				if MoveEnums.SecondaryEffect.has(clean):
					arr_rnd.append(MoveEnums.SecondaryEffect[clean])
			eff.efectosAleatorios = arr_rnd

		lista.append(eff)
		pos = j + 1
	return lista

func _resolver_secondary_effect(sub: String) -> MoveEnums.SecondaryEffect:
	var r := RegEx.new()
	r.compile("\\.moveEffect\\s*=\\s*([A-Z0-9_]+)")
	var m := r.search(sub)
	if m == null:
		return MoveEnums.SecondaryEffect.MOVE_EFFECT_NONE
	var clave: String = m.get_string(1)
	match clave:
		"STAT_CHANGE_EFFECT_PLUS": return MoveEnums.SecondaryEffect.MOVE_EFFECT_STAT_PLUS
		"STAT_CHANGE_EFFECT_MINUS": return MoveEnums.SecondaryEffect.MOVE_EFFECT_STAT_MINUS
		"MOVE_EFFECT_FREEZE_OR_FROSTBITE": return MoveEnums.SecondaryEffect.MOVE_EFFECT_FROSTBITE
	return MoveEnums.SecondaryEffect.get(clave, MoveEnums.SecondaryEffect.MOVE_EFFECT_NONE)

func _actualizar_move_dt(entradas: PackedStringArray) -> void:
	var codigo: String = """class_name MoveDT
extends RefCounted

const MOVE_DATA_PATH: Dictionary = {
%s
}

static var _Cache: Dictionary = {}

static func ObtenerDato(ID: MoveID.ID) -> MoveData:
	if ID == MoveID.ID.MOVE_NONE:
		return null
	if _Cache.has(ID):
		return _Cache[ID] as MoveData
	var Ruta: String = MOVE_DATA_PATH.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		push_warning("MoveDT: no existe recurso para movimiento ID %%d (%%s)" %% [ID, Ruta])
		return null
	var Datos: MoveData = load(Ruta) as MoveData
	if Datos != null:
		_Cache[ID] = Datos
	return Datos

static func LimpiarCache() -> void:
	_Cache.clear()
""" % ["\n".join(entradas)]
	var file := FileAccess.open(RUTA_MOVE_DT, FileAccess.WRITE)
	if file != null:
		file.store_string(codigo)
