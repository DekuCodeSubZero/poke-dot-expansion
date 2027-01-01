extends CanvasLayer

enum Estado { CERRADO, INICIANDO, NAVEGANDO, SUBMENU }

@onready var _UbicacionName: Label = $Ubicacion/Ubi_name
@onready var _UbicacionSprite: Sprite2D = $Ubicacion
@onready var _Slots: Array[Node] = $Slots.get_children()

const INDICE_CENTRO: int = 2
const ESCENA_POKEDEX: PackedScene = preload("res://scenes/ui/pokedex/pokedex.tscn")
const ESCENA_PARTY_MENU: PackedScene = preload("res://scenes/ui/party_menu/party_menu.tscn")
const ESCENA_TRAINER_CARD: PackedScene = preload("res://scenes/ui/trainer_card/trainer_card.tscn")

const UBICACION_BOX_FEMALE: Texture2D = preload("res://graphics/ui/start_menu/ubicacion_female.png")
const UBICACION_BOX_MALE: Texture2D = preload("res://graphics/ui/start_menu/ubicacion_male.png")
const SLOT0_MALE: Texture2D = preload("res://graphics/ui/start_menu/slot0_male.png")
const SLOT1_MALE: Texture2D = preload("res://graphics/ui/start_menu/slot1_male.png")
const SLOT2_MALE: Texture2D = preload("res://graphics/ui/start_menu/slot2_male.png")
const SLOT0_FEMALE: Texture2D = preload("res://graphics/ui/start_menu/slot0_female.png")
const SLOT1_FEMALE: Texture2D = preload("res://graphics/ui/start_menu/slot1_female.png")
const SLOT2_FEMALE: Texture2D = preload("res://graphics/ui/start_menu/slot2_female.png")

var SpritesSlotFemale: Array[Texture2D] = [SLOT0_FEMALE, SLOT1_FEMALE, SLOT2_FEMALE, SLOT1_FEMALE, SLOT0_FEMALE]
var SpritesSlotMale: Array[Texture2D] = [SLOT0_MALE, SLOT1_MALE, SLOT2_MALE, SLOT1_MALE, SLOT0_MALE]

var Opciones: Array[Dictionary] = [
	{"nombre": "Pokédex", "icono": preload("res://graphics/ui/start_menu/pokedex.png")},
	{"nombre": "Pokémon", "icono": preload("res://graphics/ui/start_menu/pokemon.png")},
	{"nombre": "Mochila", "icono": preload("res://graphics/ui/start_menu/bag.png")},
	{"nombre": "Perfil", "icono": preload("res://graphics/ui/start_menu/perfil.png")},
	{"nombre": "Guardar", "icono": preload("res://graphics/ui/start_menu/save.png")},
	{"nombre": "Opciones", "icono": preload("res://graphics/ui/start_menu/options.png")},
]

var _EstadoActual: Estado = Estado.CERRADO
var IndiceActual: int = 0
var _Jugador: Player = null

func _ready() -> void:
	layer = 95
	hide()
	ActualizarRotor()

func AbrirMenu(jugador: Player, NombreUbicacion: String = "") -> void:
	if _EstadoActual != Estado.CERRADO:
		return
	_Jugador = jugador
	if is_instance_valid(_Jugador) and _Jugador.statesController != null:
		_Jugador.statesController.CambiarEstado(StatesController.States.UI)
	_UbicacionSprite.texture = GameData.TexturaPorGenero(UBICACION_BOX_MALE, UBICACION_BOX_FEMALE)
	_UbicacionName.text = NombreUbicacion
	GameData.AplicarSombraTema([_UbicacionName], false)
	ActualizarRotor()
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_MENU_OPEN)
	_EstadoActual = Estado.INICIANDO
	show()

func CerrarMenu() -> void:
	if _EstadoActual == Estado.CERRADO:
		return
	_EstadoActual = Estado.CERRADO
	hide()
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_MENU_CLOSE)
	await get_tree().physics_frame
	if is_instance_valid(_Jugador) and _Jugador.statesController != null:
		_Jugador.statesController.CambiarEstado(StatesController.States.IDLE)
	_Jugador = null

func _physics_process(_delta: float) -> void:
	match _EstadoActual:
		Estado.CERRADO, Estado.SUBMENU:
			return
		Estado.INICIANDO:
			_EstadoActual = Estado.NAVEGANDO
		Estado.NAVEGANDO:
			if not is_instance_valid(_Jugador):
				_EstadoActual = Estado.CERRADO
				hide()
				return
			_ProcesarNavegacion()

func _ProcesarNavegacion() -> void:
	if Input.is_action_just_pressed("buttonUp"):
		Mover(-1)
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
	elif Input.is_action_just_pressed("buttonDown"):
		Mover(1)
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
	elif Input.is_action_just_pressed("buttonA"):
		SeleccionarOpcion()
	elif Input.is_action_just_pressed("buttonB") or Input.is_action_just_pressed("buttonStart"):
		CerrarMenu()

func Mover(Direccion: int) -> void:
	IndiceActual = wrapi(IndiceActual + Direccion, 0, Opciones.size())
	ActualizarRotor()

func ActualizarRotor() -> void:
	var Total: int = Opciones.size()
	var EsChica: bool = GameData.EsJugadoraFemenina()
	for i in range(_Slots.size()):
		var Offset: int = i - INDICE_CENTRO
		var IdxOpcion: int = wrapi(IndiceActual + Offset, 0, Total)
		var Datos: Dictionary = Opciones[IdxOpcion]
		var Slot: Sprite2D = _Slots[i]
		var IconNode: Sprite2D = Slot.get_node("Icon")
		var NameNode: Label = Slot.get_node("Name")
		Slot.texture = SpritesSlotFemale[i] if EsChica else SpritesSlotMale[i]
		GameData.AplicarSombraTema([NameNode], false)
		IconNode.texture = Datos["icono"]
		Slot.modulate = Color.WHITE if i == INDICE_CENTRO else Color(0.65, 0.65, 0.65, 1.0)
		NameNode.text = Datos["nombre"]

func SeleccionarOpcion() -> void:
	match IndiceActual:
		0:
			_AbrirPokedex()
		1:
			_AbrirPartyMenu()
		3:
			_AbrirTrainerCard()
		4:
			_GuardarPartida()
		_:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
			print("Seleccionado: ", Opciones[IndiceActual]["nombre"])

func _AbrirPokedex() -> void:
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_POKEDEX_OPEN)
	_EstadoActual = Estado.SUBMENU
	_MostrarContenido(false)
	var Dex: Pokedex = ESCENA_POKEDEX.instantiate() as Pokedex
	add_child(Dex)
	Dex.IniciarPokedex(self)

func _AbrirPartyMenu() -> void:
	if GameData == null or GameData.JugadorData == null or GameData.JugadorData.charParty.is_empty():
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_BUZZER)
		print("No tienes Pokémons en el equipo.")
		return
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
	_EstadoActual = Estado.SUBMENU
	_MostrarContenido(false)
	var MenuEquipo: PartyMenu = ESCENA_PARTY_MENU.instantiate() as PartyMenu
	add_child(MenuEquipo)
	MenuEquipo.IniciarParty(GameData.JugadorData.charParty, self)

func _AbrirTrainerCard() -> void:
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_TRAINER_CARD_OPEN)
	_EstadoActual = Estado.SUBMENU
	_MostrarContenido(false)
	var Ficha: TrainerCard = ESCENA_TRAINER_CARD.instantiate() as TrainerCard
	add_child(Ficha)
	Ficha.IniciarCard(self)

func _GuardarPartida() -> void:
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
	_EstadoActual = Estado.SUBMENU
	await DialogueBox.MostrarDialogo("¿Quieres guardar la partida?", "", false, true)
	var Eleccion: int = await Multichoice.MostrarOpciones(["Sí", "No"], true, 0)
	await DialogueBox.CerrarCaja()
	if Eleccion == 0:
		if SaveManager.GuardarPartida():
			MusicManager.ReproducirEfectoMusical(MusicID.MusicEffectID.ME_GUI_SAVE_GAME)
			await DialogueBox.MostrarDialogo("%s guardó la partida." % GameData.JugadorData.charName)
			await DialogueBox.CerrarCaja()
		else:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_BUZZER)
			await DialogueBox.MostrarDialogo("Hubo un error al guardar la partida.")
			await DialogueBox.CerrarCaja()
	await get_tree().physics_frame
	_EstadoActual = Estado.NAVEGANDO

func VolverDesdeSubmenu() -> void:
	_MostrarContenido(true)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_EstadoActual = Estado.NAVEGANDO

func _MostrarContenido(Mostrar: bool) -> void:
	$Fondo.visible = Mostrar
	$Ubicacion.visible = Mostrar
	$Slots.visible = Mostrar
