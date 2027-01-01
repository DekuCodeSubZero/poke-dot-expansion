extends Node

var JugadorData: PlayerData

const SOMBRA_GENERAL_M: Color = Color(0.169, 0.243, 0.349)
const SOMBRA_GENERAL_F: Color = Color(0.322, 0.157, 0.192)
const SOMBRA_OSCURA_M: Color = Color(0.063, 0.094, 0.192)
const SOMBRA_OSCURA_F: Color = Color(0.192, 0.063, 0.098)

func _ready() -> void:
	ReiniciarNuevaPartida()

func ReiniciarNuevaPartida() -> void:
	JugadorData = PlayerData.new()
	JugadorData.charName = "Kael"
	JugadorData.PlayerGender = PlayerData.PlayerGenderID.MALE
	JugadorData.charGraphic = ObjEvents.owID.OBJ_KAEL_NORMAL
	JugadorData.charShadowGraphic = ObjEvents.owShadowID.M
	JugadorData.charTrainerSprite = ObjEvents.trainerID.TRAINER_KAEL
	JugadorData.charMoney = 3000
	_AgregarEquipoDePrueba()

func _AgregarEquipoDePrueba() -> void:
	JugadorData.charParty.clear()
	var Mon1: Pokemon = Pokemon.Crear(SpeciesID.ID.SPECIES_BLAZIKEN_MEGA, 67)
	Mon1.heldItem = ItemID.ID.ITEM_BLAZIKENITE
	Mon1.currentHP = int(Mon1.maxHP * 0.75)
	var Mon2: Pokemon = Pokemon.Crear(SpeciesID.ID.SPECIES_CLAWITZER, 50)
	Mon2.currentHP = int(Mon2.maxHP * 0.35) # Barra amarilla
	var Mon3: Pokemon = Pokemon.Crear(SpeciesID.ID.SPECIES_TINKATON, 45, true) # Shiny
	Mon3.currentHP = int(Mon3.maxHP * 0.15) # Barra roja
	var Mon4: Pokemon = Pokemon.Crear(SpeciesID.ID.SPECIES_ELECTIVIRE, 25)
	Mon4.nickname = "Chispas"
	JugadorData.charParty.append_array([Mon1, Mon2, Mon3, Mon4])
	for Mon in JugadorData.charParty:
		JugadorData.RegistrarCapturado(Mon.speciesID)
	JugadorData.RellenarPokedexCompleta()

func ConfigurarGenero(Genero: PlayerData.PlayerGenderID) -> void:
	if JugadorData == null:
		ReiniciarNuevaPartida()
	JugadorData.PlayerGender = Genero
	if Genero == PlayerData.PlayerGenderID.FEMALE:
		JugadorData.charGraphic = ObjEvents.owID.OBJ_KAIDA_NORMAL
		JugadorData.charTrainerSprite = ObjEvents.trainerID.TRAINER_KAIDA
		JugadorData.charName = "Kaida"
	else:
		JugadorData.charGraphic = ObjEvents.owID.OBJ_KAEL_NORMAL
		JugadorData.charTrainerSprite = ObjEvents.trainerID.TRAINER_KAEL
		JugadorData.charName = "Kael"

func ConfigurarNombre(NuevoNombre: String) -> void:
	if JugadorData == null:
		ReiniciarNuevaPartida()
	var Limpio: String = NuevoNombre.strip_edges()
	if not Limpio.is_empty():
		JugadorData.charName = Limpio

func EsJugadoraFemenina() -> bool:
	return JugadorData != null and JugadorData.PlayerGender == PlayerData.PlayerGenderID.FEMALE

func TexturaPorGenero(TextChico: Texture2D, TextChica: Texture2D) -> Texture2D:
	return TextChica if EsJugadoraFemenina() else TextChico

func AplicarSombraTema(Labels: Array[Label], Oscura: bool = false) -> void:
	var ColorSombra: Color
	if Oscura:
		ColorSombra = SOMBRA_OSCURA_F if EsJugadoraFemenina() else SOMBRA_OSCURA_M
	else:
		ColorSombra = SOMBRA_GENERAL_F if EsJugadoraFemenina() else SOMBRA_GENERAL_M
	for Lbl in Labels:
		if Lbl != null and Lbl.label_settings != null:
			Lbl.label_settings = Lbl.label_settings.duplicate()
			Lbl.label_settings.shadow_color = ColorSombra
