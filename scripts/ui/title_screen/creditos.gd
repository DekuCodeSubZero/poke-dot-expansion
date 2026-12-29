class_name Creditos
extends Node2D

@onready var TextAnim: AnimationPlayer = $TextAnim

var _Cambiando: bool = false

func _ready() -> void:
	TextAnim.play("Entrada")
	await TextAnim.animation_finished
	_IrAlInicio()

func _process(_delta: float) -> void:
	if _Cambiando:
		return
	if Input.is_action_just_pressed("buttonStart"):
		_IrAlInicio()

func _IrAlInicio() -> void:
	if _Cambiando:
		return
	_Cambiando = true
	set_process(false)
	FadeScreen.CambiarEscena("res://scenes/ui/title_screen/title_screen.tscn", 0.4, Color.WHITE)
