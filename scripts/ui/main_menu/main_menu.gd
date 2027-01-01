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
var _Party: Array[Pokemon] = []

func _ready() -> void:
	BGanim.play("Lluvia")
	if GameData != null and GameData.JugadorData != null:
		_Party = GameData.JugadorData.charParty
	_RellenarSlots()
	_AplicarTemaJugador()
	ActualizarSeleccion()

func _process(delta: float) -> void:
	AnimarIconos(delta)
	if _EstadoActual != Estado.NAVEGANDO:
		return
	var Anterior: int = IndiceActual
	if Input.is_action_just_pressed("buttonUp") or Input.is_action_just_pressed("buttonDown"):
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
		Opciones[i].modulate = Color.WHITE if i == IndiceActual else Color(0.65, 0.65, 0.65, 1.0)

func AnimarIconos(delta: float) -> void:
	_TimerIcon += delta
	if _TimerIcon < 0.1:
		return
	_TimerIcon = 0.0
	for Slot in PartySlots:
		var Icono: Sprite2D = Slot.get_node_or_null("IconMon") as Sprite2D
		if Icono != null and Icono.vframes > 1:
			Icono.frame = 1 - Icono.frame

func ConfirmarOpcion() -> void:
	match IndiceActual:
		OpcionMenu.CONTINUE:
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

func _AplicarTemaJugador() -> void:
	GameData.AplicarSombraTema(DatosGenerales, false)
	GameData.AplicarSombraTema(DatosPlayer, true)
	$Continue.texture = GameData.TexturaPorGenero(TEX_CONTINUE_M, TEX_CONTINUE_F)
	$NewGame.texture = GameData.TexturaPorGenero(TEX_NEW_GAME_M, TEX_NEW_GAME_F)
	$Options.texture = GameData.TexturaPorGenero(TEX_OPTION_M, TEX_OPTION_F)
	$Continue/Mugshot.texture = GameData.TexturaPorGenero(TEX_MUGSHOT_M, TEX_MUGSHOT_F)
	var TexShadow: Texture2D = GameData.TexturaPorGenero(TEX_SHADOW_M, TEX_SHADOW_F)
	for Slot in PartySlots:
		if Slot is Sprite2D:
			Slot.texture = TexShadow

func _RellenarSlots() -> void:
	for i in range(PartySlots.size()):
		var Slot: Node2D = PartySlots[i]
		if i >= _Party.size() or _Party[i] == null:
			Slot.visible = false
			continue
		Slot.visible = true
		var Mon: Pokemon = _Party[i]
		var MonIcon: Sprite2D = Slot.get_node("IconMon")
		MonIcon.texture = Mon.ObtenerIcono()
		MonIcon.frame = i % 2 if MonIcon.vframes > 1 else 0
		MonIcon.visible = not Mon.isEgg
