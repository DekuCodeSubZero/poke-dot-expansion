class_name SummaryScreen
extends CanvasLayer

const PAGE_COUNT: int = 4
const TEX_DETAIL_BOX_M: Texture2D = preload("res://graphics/ui/summary_screen/detail_box.png")
const TEX_DETAIL_BOX_F: Texture2D = preload("res://graphics/ui/summary_screen/detail_box_f.png")

enum Estado { CERRADO, INICIANDO, NAVEGANDO, INSPECCIONANDO_PAGINA }

@onready var BGanim: AnimationPlayer = $BG/BGanim
@onready var DetailBox: Sprite2D = $Entity/Box
@onready var MonName: Label = $Entity/Box/MonName
@onready var MonNv: Label = $Entity/Box/MonNv
@onready var MonGender: Label = $Entity/Box/MonGender
@onready var Mon: Sprite2D = $Entity/Box/Mon
@onready var Ball: Sprite2D = $Entity/Box/Ball
@onready var Status: Sprite2D = $Entity/Box/Status
@onready var Mechanic: Sprite2D = $Entity/Box/Mechanic

@onready var Paginas: Array[SummaryPage] = [
	$InfoPage,
	$SkillsPage,
	$IvsEvsPage,
	$MovePage,
]

var _EstadoActual: Estado = Estado.CERRADO
var _MenuPadre: Node = null
var PartyIndex: int = 0
var PageIndex: int = 0
var Party: Array[Pokemon] = []

func _ready() -> void:
	BGanim.play("MovimientoBG")
	if get_parent() == get_tree().root:
		var EquipoPrueba: Array[Pokemon] = []
		if GameData != null and GameData.JugadorData != null and not GameData.JugadorData.charParty.is_empty():
			EquipoPrueba = GameData.JugadorData.charParty
		else:
			EquipoPrueba = [
				Pokemon.Crear(SpeciesID.ID.SPECIES_BLAZIKEN_MEGA, 67),
				Pokemon.Crear(SpeciesID.ID.SPECIES_CLAWITZER, 50),
				Pokemon.Crear(SpeciesID.ID.SPECIES_TINKATON, 45, true),
			]
		IniciarSummary(EquipoPrueba, 0, null)

func IniciarSummary(Equipo: Array[Pokemon], IndiceInicial: int = 0, MenuPadre: Node = null) -> void:
	Party = Equipo
	_MenuPadre = MenuPadre
	PartyIndex = clampi(IndiceInicial, 0, maxi(0, Party.size() - 1))
	PageIndex = 0
	_EstadoActual = Estado.INICIANDO
	DetailBox.texture = GameData.TexturaPorGenero(TEX_DETAIL_BOX_M, TEX_DETAIL_BOX_F)
	GameData.AplicarSombraTema([MonName], false)
	for Pagina in Paginas:
		Pagina.AplicarTemaJugador()
	ActualizarDetalles()
	_ActualizarPaginaVisible()

func _process(delta: float) -> void:
	match _EstadoActual:
		Estado.INICIANDO:
			_EstadoActual = Estado.NAVEGANDO
		Estado.NAVEGANDO:
			_ProcesarNavegacion()
		Estado.INSPECCIONANDO_PAGINA:
			if not Paginas[PageIndex].ProcesarInspeccion(delta, Party[PartyIndex]):
				_EstadoActual = Estado.NAVEGANDO
		Estado.CERRADO:
			pass

func _ProcesarNavegacion() -> void:
	if Party.is_empty():
		return
	if Input.is_action_just_pressed("buttonLeft"):
		PageIndex = wrapi(PageIndex - 1, 0, Paginas.size())
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_ActualizarPaginaVisible()
	elif Input.is_action_just_pressed("buttonRight"):
		PageIndex = wrapi(PageIndex + 1, 0, Paginas.size())
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_ActualizarPaginaVisible()
	elif Input.is_action_just_pressed("buttonUp"):
		_CambiarPokemon(-1)
	elif Input.is_action_just_pressed("buttonDown"):
		_CambiarPokemon(1)
	elif Input.is_action_just_pressed("buttonA"):
		if Paginas[PageIndex].PuedeInspeccionar():
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
			Paginas[PageIndex].EntrarInspeccion(Party[PartyIndex])
			_EstadoActual = Estado.INSPECCIONANDO_PAGINA
	elif Input.is_action_just_pressed("buttonB"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		_Cerrar()

func _CambiarPokemon(Direccion: int) -> void:
	if Party.size() <= 1:
		return
	PartyIndex = wrapi(PartyIndex + Direccion, 0, Party.size())
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
	ActualizarDetalles()

func ActualizarDetalles() -> void:
	if Party.is_empty() or Party[PartyIndex] == null:
		return
	var MonActual: Pokemon = Party[PartyIndex]
	MonActual.RecalcularStats(false)

	MonName.text = MonActual.ObtenerNombreVisible()
	MonNv.text = "%d" % MonActual.level if not MonActual.isEgg else ""
	MonActual.AplicarGeneroALabel(MonGender)
	Mon.visible = not MonActual.isEgg
	Mon.texture = MonActual.ObtenerTexturaFrontal()
	MonActual.AplicarStatusASprite(Status)
	_ActualizarIconoBall(MonActual.ball)
	Paginas[PageIndex].MostrarDatos(MonActual)

func _ActualizarPaginaVisible() -> void:
	for i in range(Paginas.size()):
		Paginas[i].visible = (i == PageIndex)
	if not Party.is_empty() and Party[PartyIndex] != null:
		Paginas[PageIndex].MostrarDatos(Party[PartyIndex])

func _ActualizarIconoBall(BallId: ItemID.ID) -> void:
	var NombreBall: String = str(ItemID.ID.find_key(BallId)).replace("ITEM_", "")
	var RutaDirecta: String = "res://graphics/ui/summary_screen/icon_ball_%s.png" % NombreBall
	var RutaSinGuion: String = "res://graphics/ui/summary_screen/icon_ball_%s.png" % NombreBall.replace("_", "")
	if ResourceLoader.exists(RutaDirecta):
		Ball.texture = load(RutaDirecta)
	elif ResourceLoader.exists(RutaSinGuion):
		Ball.texture = load(RutaSinGuion)

func _Cerrar() -> void:
	if _EstadoActual == Estado.CERRADO:
		return
	_EstadoActual = Estado.CERRADO
	if is_instance_valid(_MenuPadre) and _MenuPadre.has_method("VolverDesdeSubpantalla"):
		_MenuPadre.VolverDesdeSubpantalla(PartyIndex)
	if get_parent() != get_tree().root:
		queue_free()
