@tool
class_name Player
extends Entity

var EstaCorriendo: bool = false
var CooldownBump: float = 0.0

func _ready() -> void:
	super._ready()
	# Un solo aviso al iniciar (antes era un printerr en cada physics frame).
	# En el editor ya lo cubre _get_configuration_warnings() de Entity.
	if not Engine.is_editor_hint() and character == null:
		push_error("Player: 'character' está vacío; asígnale un CharacterGame desde el Inspector.")

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or character == null or statesController == null:
		return
	var Direccion: Vector2 = Vector2.ZERO
	if Input.is_action_pressed("buttonDown"):
		Direccion = Vector2.DOWN
	elif Input.is_action_pressed("buttonLeft"):
		Direccion = Vector2.LEFT
	elif Input.is_action_pressed("buttonRight"):
		Direccion = Vector2.RIGHT
	elif Input.is_action_pressed("buttonUp"):
		Direccion = Vector2.UP
	var QuiereCorrer: bool = Input.is_action_pressed("buttonB")
	statesController.ActualizarEstado(self, Direccion, QuiereCorrer, delta)
