class_name MainMenu
extends Node2D

const TEX_CONTINUE_M: Texture2D = preload("res://graphics/ui/main_menu/continue.png")
const TEX_CONTINUE_F: Texture2D = preload("res://graphics/ui/main_menu/continue_female.png")
const TEX_NEW_GAME_M: Texture2D = preload("res://graphics/ui/main_menu/new_game.png")
const TEX_NEW_GAME_F: Texture2D = preload("res://graphics/ui/main_menu/new_game_female.png")
const TEX_OPTION_M: Texture2D = preload("res://graphics/ui/main_menu/option.png")
const TEX_OPTION_F: Texture2D = preload("res://graphics/ui/main_menu/option_female.png")
const TEX_SHADOW_M: Texture2D = preload("res://graphics/ui/main_menu/icon_shadow.png")
const TEX_SHADOW_F: Texture2D = preload("res://graphics/ui/main_menu/icon_shadow_female.png")
const TEX_MUGSHOT_M: Texture2D = preload("res://graphics/ui/main_menu/kael_mugshot.png")
const TEX_MUGSHOT_F: Texture2D = preload("res://graphics/ui/main_menu/kaida_mugshot.png")

@onready var BGanim: AnimationPlayer = $BGanim
@onready var Opciones: Array[Node2D] = [$Continue, $NewGame, $Options]
@onready var PartySlots: Array[Node] = $Continue/PartySlots.get_children()
@onready var DatosGenerales: Array[Label] = [$Continue/MapName, $Continue/Time]
@onready var DatosPlayer: Array[Label] = [$Continue/Pname, $Continue/Pdex, $Continue/Pbadges]

enum OpcionMenu { CONTINUE = 0, NEW_GAME = 1, OPTIONS = 2 }
enum Estado { NAVEGANDO, TRANSICION }

var _EstadoActual: Estado = Estado.NAVEGANDO
var IndiceActual: int = 0
var _TimerIcon: float = 0.0
var _HayPartida: bool = false
var _PreviewSave: SaveData = null

func _ready() -> void:
	BGanim.play("Lluvia")
	_PreviewSave = SaveManager.ObtenerVistaPrevia()
	_HayPartida = (_PreviewSave != null and _PreviewSave.Jugador != null)
	if _HayPartida:
		$Continue.visible = true
		IndiceActual = OpcionMenu.CONTINUE
		_RellenarDatosContinue(_PreviewSave)
		_AplicarTemaJugador(_PreviewSave.Jugador.PlayerGender == PlayerData.PlayerGenderID.FEMALE)
	else:
		$Continue.visible = false
		IndiceActual = OpcionMenu.NEW_GAME
		_AplicarTemaJugador(false)
	ActualizarSeleccion()

func _process(delta: float) -> void:
	if _HayPartida:
		AnimarIconos(delta)
	if _EstadoActual != Estado.NAVEGANDO:
		return
	var Anterior: int = IndiceActual
	if Input.is_action_just_pressed("buttonUp") or Input.is_action_just_pressed("buttonDown"):
		if _HayPartida:
			IndiceActual = OpcionMenu.NEW_GAME if IndiceActual == OpcionMenu.CONTINUE else OpcionMenu.CONTINUE
	elif Input.is_action_just_pressed("buttonLeft") or Input.is_action_just_pressed("buttonRight"):
		if IndiceActual == OpcionMenu.NEW_GAME:
			IndiceActual = OpcionMenu.OPTIONS
		elif IndiceActual == OpcionMenu.OPTIONS:
			IndiceActual = OpcionMenu.NEW_GAME
	elif Input.is_action_just_pressed("buttonA"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
		ConfirmarOpcion()
		return
	elif Input.is_action_just_pressed("buttonB"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		_CambiarEscena("res://scenes/ui/title_screen/title_screen.tscn", Color.WHITE)
		return
	if IndiceActual != Anterior:
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		ActualizarSeleccion()

func ActualizarSeleccion() -> void:
	for i in range(Opciones.size()):
		if not Opciones[i].visible:
			continue
		Opciones[i].modulate = Color.WHITE if i == IndiceActual else Color(0.65, 0.65, 0.65, 1.0)

func AnimarIconos(delta: float) -> void:
	_TimerIcon += delta
	if _TimerIcon < 0.1:
		return
	_TimerIcon = 0.0
	for Slot in PartySlots:
		if not Slot.visible:
			continue
		var Icono: Sprite2D = Slot.get_node_or_null("IconMon") as Sprite2D
		if Icono != null and Icono.vframes > 1:
			Icono.frame = 1 - Icono.frame

func ConfirmarOpcion() -> void:
	match IndiceActual:
		OpcionMenu.CONTINUE:
			var Cargada: SaveData = SaveManager.CargarPartida()
			if Cargada != null:
				GameStart.DatosCargaPendiente = Cargada
				_CambiarEscena("res://scenes/game/game_start.tscn", Color.WHITE)
		OpcionMenu.NEW_GAME:
			GameData.ReiniciarNuevaPartida()
			_CambiarEscena("res://scenes/ui/gender_select/gender_select.tscn", Color.BLACK)
		OpcionMenu.OPTIONS:
			print("No hay sistema :v")

func _CambiarEscena(Ruta: String, ColorFade: Color) -> void:
	if _EstadoActual == Estado.TRANSICION:
		return
	_EstadoActual = Estado.TRANSICION
	FadeScreen.CambiarEscena(Ruta, 0.4, ColorFade)

func _RellenarDatosContinue(Datos: SaveData) -> void:
	var Jug: PlayerData = Datos.Jugador
	$Continue/Pname.text = Jug.charName
	$Continue/Time.text = SaveManager.FormatearTiempo(Datos.TiempoJugadoSegundos)
	$Continue/MapName.text = _ObtenerNombreMapaPorID(Datos.MapaID)
	$Continue/Pdex.text = "Dex 000" ## --para más adelante--
	$Continue/Pbadges.text = "Medallas 0" ## --para más adelante--
	var Equipo: Array[Pokemon] = Jug.charParty
	for i in range(PartySlots.size()):
		var Slot: Node2D = PartySlots[i]
		if i >= Equipo.size() or Equipo[i] == null:
			Slot.visible = false
			continue
		Slot.visible = true
		var Mon: Pokemon = Equipo[i]
		var MonIcon: Sprite2D = Slot.get_node("IconMon")
		MonIcon.texture = Mon.ObtenerIcono()
		MonIcon.frame = i % 2 if MonIcon.vframes > 1 else 0
		MonIcon.visible = not Mon.isEgg

func _ObtenerNombreMapaPorID(ID: MapSection.mapID) -> String:
	var Clave: String = str(MapSection.mapID.find_key(ID))
	return Clave.trim_prefix("MAPSEC_").capitalize()

func _AplicarTemaJugador(EsChica: bool) -> void:
	var ColorSombraGeneral: Color = GameData.SOMBRA_GENERAL_F if EsChica else GameData.SOMBRA_GENERAL_M
	var ColorSombraOscura: Color = GameData.SOMBRA_OSCURA_F if EsChica else GameData.SOMBRA_OSCURA_M
	for Lbl: Label in DatosGenerales:
		if Lbl != null and Lbl.label_settings != null:
			Lbl.label_settings = Lbl.label_settings.duplicate()
			Lbl.label_settings.shadow_color = ColorSombraGeneral
	for Lbl: Label in DatosPlayer:
		if Lbl != null and Lbl.label_settings != null:
			Lbl.label_settings = Lbl.label_settings.duplicate()
			Lbl.label_settings.shadow_color = ColorSombraOscura
	$Continue.texture = TEX_CONTINUE_F if EsChica else TEX_CONTINUE_M
	$NewGame.texture = TEX_NEW_GAME_F if EsChica else TEX_NEW_GAME_M
	$Options.texture = TEX_OPTION_F if EsChica else TEX_OPTION_M
	$Continue/Mugshot.texture = TEX_MUGSHOT_F if EsChica else TEX_MUGSHOT_M
	var TexShadow: Texture2D = TEX_SHADOW_F if EsChica else TEX_SHADOW_M
	for Slot in PartySlots:
		if Slot is Sprite2D:
			Slot.texture = TexShadow
