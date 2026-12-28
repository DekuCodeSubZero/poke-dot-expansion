extends "res://scripts/editor/db_editor.gd"

func _init() -> void:
	IDs = SpeciesID.ID
	Tipo = SpeciesData
	Carpeta = "species"
	Prefijo = "SPECIES_"
	CampoNombre = "speciesName"
	Acento = Color("4ade80")
	Secciones = {
		"Datos": ["id", "speciesName", "categoryName", "natDexNum", "types", "abilities", "height", "weight", "bodyColor", "description", "cryID"],
		"Stats": ["baseHP", "baseAttack", "baseDefense", "baseSpAttack", "baseSpDefense", "baseSpeed", "evYieldHP", "evYieldAttack", "evYieldDefense", "evYieldSpAttack", "evYieldSpDefense", "evYieldSpeed", "expYield", "catchRate"],
		"Crianza": ["genderRatio", "eggCycles", "friendship", "growthRate", "eggGroups", "eggID", "itemCommon", "itemRare", "safariZoneFleetRate", "forceTeraType"],
		"Gráficos": ["frontNormal", "frontShiny", "backNormal", "backShiny", "icon", "footprint", "overworld", "frontPicYOffset", "backPicYOffset", "pokemonJumpType", "enemyMonElevation", "enemyMonOffset", "enemyMonShadow"],
		"Movimientos": ["levelUpLearnset", "teachableLearnset", "eggMoveLearnset"],
		"Evolución": ["evolutions", "formSpeciesIDTable", "formChangeTable"],
	}

func _Dibujar() -> void:
	super()
	if _Pila.is_empty() and _Seccion == "Stats":
		var total := Label.new()
		var sumar := func():
			var n := 0
			for s in ["HP", "Attack", "Defense", "SpAttack", "SpDefense", "Speed"]:
				n += _Dato.get("base" + s)
			total.text = "Total base: %d" % n
		sumar.call()
		total.add_theme_color_override("font_color", Acento)
		_Filas.add_child(total)
		for c in _Filas.find_children("*", "SpinBox", true, false):
			c.value_changed.connect(func(_v): sumar.call())
