class_name MainMenu
extends Node2D

@onready var BGanim: AnimationPlayer = $BGanim
@onready var Opciones: Array[Node2D] = [$Continue, $NewGame, $Options]
@onready var PartySlots: Array[Node] = $Continue/PartySlots.get_children()

enum OpcionMenu { CONTINUE = 0, NEW_GAME = 1, OPTIONS = 2 }

var IndiceActual: int = 0
var _Cambiando: bool = false
var _TimerIcon: float = 0.0

func _ready() -> void:
	BGanim.play("Lluvia")
	ActualizarSeleccion()

func _process(delta: float) -> void:
	AnimarIconos(delta)
	var Anterior: int = IndiceActual
	if _Cambiando:
		return
	if Input.is_action_just_pressed("buttonUp") or Input.is_action_just_pressed("buttonDown"):
		if IndiceActual == OpcionMenu.CONTINUE:
			IndiceActual = OpcionMenu.NEW_GAME
		else:
			IndiceActual = OpcionMenu.CONTINUE
	elif Input.is_action_just_pressed("buttonLeft") or Input.is_action_just_pressed("buttonRight"):
		if IndiceActual == OpcionMenu.NEW_GAME:
			IndiceActual = OpcionMenu.OPTIONS
		elif IndiceActual == OpcionMenu.OPTIONS:
			IndiceActual = OpcionMenu.NEW_GAME
	elif Input.is_action_just_pressed("buttonA"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
		ConfirmarOpcion()
	elif Input.is_action_just_pressed("buttonB"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		_VolverAlTitulo()
	if IndiceActual != Anterior:
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		ActualizarSeleccion()
		return

func ActualizarSeleccion() -> void:
	for i in range(Opciones.size()):
		if i == IndiceActual:
			Opciones[i].modulate = Color.WHITE
		else:
			Opciones[i].modulate = Color(0.65, 0.65, 0.65, 1.0)

func AnimarIconos(delta: float) -> void:
	_TimerIcon += delta
	if _TimerIcon < 0.1:
		return
	_TimerIcon = 0.0
	for Slot in PartySlots:
		var Iconos: Sprite2D = Slot.get_node_or_null("IconMon") as Sprite2D
		if Iconos != null and Iconos.vframes > 1:
			Iconos.frame = 1 - Iconos.frame 

func ConfirmarOpcion() -> void:
	match IndiceActual:
		OpcionMenu.CONTINUE:
			_IrAlJuego()
		OpcionMenu.NEW_GAME:
			_Cambiando = true
			set_process(false)
			GameData.ReiniciarNuevaPartida()
			FadeScreen.CambiarEscena("res://scenes/ui/gender_select/gender_select.tscn", 0.4, Color.BLACK)
		OpcionMenu.OPTIONS:
			print("No hay sistema :v")

func _IrAlJuego() -> void:
	if _Cambiando:
		return
	_Cambiando = true
	set_process(false)
	FadeScreen.CambiarEscena("res://scenes/game/game_start.tscn", 0.4, Color.WHITE)

func _VolverAlTitulo() -> void:
	if _Cambiando:
		return
	_Cambiando = true
	set_process(false)
	FadeScreen.CambiarEscena("res://scenes/ui/title_screen/title_screen.tscn", 0.4, Color.WHITE)



