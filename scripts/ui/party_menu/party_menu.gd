extends Node2D

@onready var BGanim: AnimationPlayer = $BGanim
@onready var MonAnim: AnimationPlayer = $MonAnim

func _ready() -> void:
	BGanim.play("MovimientoBG")
	MonAnim.play("Slide")
