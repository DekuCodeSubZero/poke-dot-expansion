extends CanvasLayer

@onready var _UbicacionName: Label = $Ubicacion/Ubi_name
@onready var _Slots: Array[Node] = $Slots.get_children()

const INDICE_CENTRO: int = 2
const ESCENA_PARTY_MENU: PackedScene = preload("res://scenes/ui/party_menu/party_menu.tscn")

var Opciones: Array[Dictionary] = [
	{"nombre": "Pokédex", "icono": preload("res://graphics/ui/start_menu/pokedex.png")},
	{"nombre": "Pokémon", "icono": preload("res://graphics/ui/start_menu/pokemon.png")},
	{"nombre": "Mochila", "icono": preload("res://graphics/ui/start_menu/bag.png")},
	{"nombre": "Perfil", "icono": preload("res://graphics/ui/start_menu/perfil.png")},
	{"nombre": "Guardar", "icono": preload("res://graphics/ui/start_menu/save.png")},
	{"nombre": "Opciones", "icono": preload("res://graphics/ui/start_menu/options.png")},
]

var IndiceActual: int = 0
var _Jugador: Player = null
var _Activo: bool = false
var _FrameApertura: int = -1
var _SubmenuAbierto: bool = false

func _ready() -> void:
	layer = 95 # por encima del clima (90), por debajo del diálogo (100)
	hide()
	ActualizarRotor()

func AbrirMenu(jugador: Player, NombreUbicacion: String = "") -> void:
	if _Activo:
		return
	_Jugador = jugador
	if is_instance_valid(_Jugador) and _Jugador.statesController != null:
		_Jugador.statesController.CambiarEstado(StatesController.States.UI)
	_UbicacionName.text = NombreUbicacion
	ActualizarRotor()
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_MENU_OPEN)
	_FrameApertura = Engine.get_process_frames()
	_Activo = true
	show()

func CerrarMenu() -> void:
	if not _Activo:
		return
	_Activo = false
	hide()
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_MENU_CLOSE)
	await get_tree().physics_frame
	if is_instance_valid(_Jugador) and _Jugador.statesController != null:
		_Jugador.statesController.CambiarEstado(StatesController.States.IDLE)
	_Jugador = null

func _physics_process(_delta: float) -> void:
	if not _Activo or _SubmenuAbierto:
		return
	if not is_instance_valid(_Jugador):
		_Activo = false
		hide()
		return
	if Engine.get_process_frames() == _FrameApertura: return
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
	for i in range(_Slots.size()):
		var Offset: int = i - INDICE_CENTRO
		var IdxOpcion: int = wrapi(IndiceActual + Offset, 0, Total)
		var Datos: Dictionary = Opciones[IdxOpcion]
		var Slot: Sprite2D = _Slots[i]
		var IconNode: Sprite2D = Slot.get_node("Icon")
		var NameNode: Label = Slot.get_node("Name")
		IconNode.texture = Datos["icono"]
		if i == INDICE_CENTRO:
			Slot.modulate = Color.WHITE
		else:
			Slot.modulate = Color(0.65, 0.65, 0.65, 1.0)
		NameNode.text = Datos["nombre"]

func SeleccionarOpcion() -> void:
	match IndiceActual:
		1:
			_AbrirPartyMenu()
		_:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
			print("Seleccionado: ", Opciones[IndiceActual]["nombre"])

func _AbrirPartyMenu() -> void:
	if GameData == null or GameData.JugadorData == null or GameData.JugadorData.charParty.is_empty():
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_BUZZER)
		print("No tienes Pokémons en el equipo.")
		return
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
	_SubmenuAbierto = true
	_MostrarContenido(false)
	var MenuEquipo: PartyMenu = ESCENA_PARTY_MENU.instantiate() as PartyMenu
	add_child(MenuEquipo)
	MenuEquipo.menu_cerrado.connect(_AlCerrarSubmenu)
	MenuEquipo.IniciarParty(GameData.JugadorData.charParty)

func _AlCerrarSubmenu() -> void:
	_MostrarContenido(true)
	# Dos ticks de física: así la B que cerró el submenú no cierra también este menú.
	await get_tree().physics_frame
	await get_tree().physics_frame
	_SubmenuAbierto = false

func _MostrarContenido(Mostrar: bool) -> void:
	$Fondo.visible = Mostrar
	$Ubicacion.visible = Mostrar
	$Slots.visible = Mostrar
