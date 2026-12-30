extends Node

var JugadorData: PlayerData

func _ready() -> void:
	ReiniciarNuevaPartida()

func ReiniciarNuevaPartida() -> void:
	JugadorData = PlayerData.new()
	JugadorData.charName = "Kael"
	JugadorData.PlayerGender = PlayerData.PlayerGenderID.MALE
	JugadorData.charGraphic = ObjEvents.owID.OBJ_KAEL_NORMAL
	JugadorData.charShadowGraphic = ObjEvents.owShadowID.M
	JugadorData.charMoney = 3000
	_AgregarEquipoDePrueba()

func _AgregarEquipoDePrueba() -> void:
	JugadorData.charParty.clear()
	var Mon1: Pokemon = Pokemon.Crear(SpeciesID.ID.SPECIES_BLAZIKEN, 67)
	Mon1.heldItem = ItemID.ID.ITEM_BLAZIKENITE
	Mon1.status = PokemonEnums.StatusID.STATUS_BURN
	Mon1.currentHP = int(Mon1.maxHP * 0.75)
	var Mon2: Pokemon = Pokemon.Crear(SpeciesID.ID.SPECIES_TERAPAGOS_NORMAL, 50)
	Mon2.currentHP = int(Mon2.maxHP * 0.35) # Barra amarilla
	var Mon3: Pokemon = Pokemon.Crear(SpeciesID.ID.SPECIES_CERULEDGE, 45, true) # Shiny
	Mon3.currentHP = int(Mon3.maxHP * 0.15) # Barra roja
	var Mon4: Pokemon = Pokemon.Crear(SpeciesID.ID.SPECIES_PIKACHU, 25)
	Mon4.nickname = "Chispas"
	JugadorData.charParty.append_array([Mon1, Mon2, Mon3, Mon4])

func ConfigurarGenero(Genero: PlayerData.PlayerGenderID) -> void:
	if JugadorData == null:
		ReiniciarNuevaPartida()
	JugadorData.PlayerGender = Genero
	if Genero == PlayerData.PlayerGenderID.FEMALE:
		JugadorData.charGraphic = ObjEvents.owID.OBJ_KAIDA_NORMAL
		JugadorData.charName = "Kaida"
	else:
		JugadorData.charGraphic = ObjEvents.owID.OBJ_KAEL_NORMAL
		JugadorData.charName = "Kael"

func ConfigurarNombre(NuevoNombre: String) -> void:
	if JugadorData == null:
		ReiniciarNuevaPartida()
	var Limpio: String = NuevoNombre.strip_edges()
	if not Limpio.is_empty():
		JugadorData.charName = Limpio
