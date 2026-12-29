extends CanvasLayer

signal MenuCerrado

@onready var _UbicacionName: Label = $Ubicacion/Ubi_name
@onready var _Slots: Array[Node] = $Slots.get_children()

const INDICE_CENTRO: int = 2

var Opciones: Array[Dictionary] = [
	{
		"nombre": "Pokédex",
		"icono": preload("res://graphics/ui/start_menu/pokedex.png"),
	},
	{
		"nombre": "Pokémon",
		"icono": preload("res://graphics/ui/start_menu/pokemon.png"),
	},
	{
		"nombre": "Mochila",
		"icono": preload("res://graphics/ui/start_menu/bag.png"),
	},
	{
		"nombre": "Perfil",
		"icono": preload("res://graphics/ui/start_menu/perfil.png"),
	},
	{
		"nombre": "Guardar",
		"icono": preload("res://graphics/ui/start_menu/save.png"),
	},
	{
		"nombre": "Opciones",
		"icono": preload("res://graphics/ui/start_menu/options.png"),
	},
]

var IndiceActual: int = 0

func _ready() -> void:
	hide()
	ActualizarRotor()

func AbrirMenu(NombreUbicacion: String = "") -> void:
	if not NombreUbicacion.is_empty():
		_UbicacionName.text = NombreUbicacion
		ActualizarRotor()
		show()

func CerrarMenu() -> void:
	hide()
	MenuCerrado.emit()

func _unhandled_input(event: InputEvent) -> void:
	if not visible: return
	if event.is_action_pressed("buttonUp"):
		Mover(-1)
		get_viewport().set_input_as_handled()
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
	elif event.is_action_pressed("buttonDown"):
		Mover(1)
		get_viewport().set_input_as_handled()
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
	elif event.is_action_pressed("buttonA"):
		SeleccionarOpcion()
		get_viewport().set_input_as_handled()
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
	elif event.is_action_pressed("buttonB"):
		CerrarMenu()
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_MENU_CLOSE)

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

func  SeleccionarOpcion() -> void:
	print("Seleccionado: ", Opciones[IndiceActual]["nombre"])
