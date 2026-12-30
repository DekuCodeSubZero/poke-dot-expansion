class_name TitleScreen
extends Node2D

@onready var PressAnim: AnimationPlayer = $PressAnim

var _Cambiando: bool = false
var _Contador: float = 0.0

func _ready() -> void:
	PressAnim.play("Entrada")
	MusicManager.ReproducirMapa(MusicID.MapMusicID.BGM_TITLE)

func _process(delta: float) -> void:
	_Contador += delta
	if _Cambiando:
		return
	if _Contador >= 75.96:
		ReiniciarIntro()
	if Input.is_action_just_pressed("buttonStart"):
		_IrAlMainMenu()

func _IrAlMainMenu() -> void:
	if _Cambiando:
		return
	_Cambiando = true
	MusicManager.Detener()
	set_process(false)
	FadeScreen.CambiarEscena("res://scenes/ui/main_menu/main_menu.tscn", 0.4, Color.WHITE)

func ReiniciarIntro() -> void:
	if _Cambiando:
		return
	_Cambiando = true
	MusicManager.Detener()
	set_process(false)
	FadeScreen.CambiarEscena("res://scenes/ui/title_screen/creditos.tscn", 0.4)
