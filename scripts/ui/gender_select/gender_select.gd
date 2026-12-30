class_name GenderSelect
extends Node2D

@onready var BGanim: AnimationPlayer = $BGanim
@onready var OwGender: Array[AnimatedSprite2D] = [$Female/Ow, $Male/Ow]
@onready var FemaleAnim: AnimationPlayer = $FemaleAnim
@onready var MaleAnim: AnimationPlayer = $MaleAnim
@onready var GenderOpciones: Array[Sprite2D] = [$Female, $Male]

enum Gender { FEMALE = 0, MALE = 1 }

var IndiceActual: int = Gender.FEMALE
var _Confirmado: bool = false

func _ready() -> void:
	BGanim.play("Lluvia")
	ActualizarSeleccion()

func _process(_delta: float) -> void:
	if _Confirmado:
		return
	var Anterior: int = IndiceActual
	if Input.is_action_just_pressed("buttonLeft") or Input.is_action_just_pressed("buttonRight"):
		IndiceActual = 1 - IndiceActual # Alterna limpiamente entre 0 y 1
	elif Input.is_action_just_pressed("buttonA"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
		ConfirmarGenero()
		return
	elif Input.is_action_just_pressed("buttonB"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		VolverAlMenu()
		return
	if IndiceActual != Anterior:
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		ActualizarSeleccion()

func ActualizarSeleccion() -> void:
	var AnimFemale: String = "No_Seleccionado" if (IndiceActual == Gender.MALE) else "Seleccionado"
	var AnimMale: String = "No_Seleccionado" if (IndiceActual == Gender.FEMALE) else "Seleccionado"
	FemaleAnim.play(AnimFemale)
	MaleAnim.play(AnimMale)
	for i in range(GenderOpciones.size()):
		if i == IndiceActual:
			GenderOpciones[i].modulate = Color.WHITE
			if OwGender[i] != null:
				OwGender[i].play("WalkDown")
		else:
			GenderOpciones[i].modulate = Color(0.65, 0.65, 0.65, 1.0)
			if OwGender[i] != null:
				OwGender[i].play("IdleDown")

func ConfirmarGenero() -> void:
	_Confirmado = true
	set_process(false)
	var GeneroElegido: PlayerData.PlayerGenderID = (PlayerData.PlayerGenderID.FEMALE if IndiceActual == Gender.FEMALE else PlayerData.PlayerGenderID.MALE)
	GameData.ConfigurarGenero(GeneroElegido)
	FadeScreen.CambiarEscena("res://scenes/ui/naming/naming_screen.tscn", 0.4, Color.BLACK)


func VolverAlMenu() -> void:
	_Confirmado = true
	set_process(false)
	FadeScreen.CambiarEscena("res://scenes/ui/main_menu/main_menu.tscn", 0.4, Color.BLACK)
