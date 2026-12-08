@tool
class_name Player
extends Entity

func _ready() -> void:
	super._ready()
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
	if statesController.EstadoActual == StatesController.States.IDLE and not movementController.SeMueve:
		if Input.is_action_just_pressed("buttonA"):
			_IntentarInteractuar()
			return
	var QuiereCorrer: bool = Input.is_action_pressed("buttonB")
	statesController.ActualizarEstado(self, Direccion, QuiereCorrer, delta)
	_ChequearConexionMapa()

func _ChequearConexionMapa() -> void:
	if movementController == null:
		return
	var Mapa: GameMap = get_parent().get_parent() as GameMap
	if Mapa == null or Mapa.mapAttributes == null or Mapa.ConnectionController == null:
		return
	var Limite: Rect2i = Rect2i(Vector2i.ZERO, Mapa.mapAttributes.mapSize)
	if not Limite.has_point(movementController.CasillaActual):
		Mapa.ConnectionController.IntentarCambiarPorCasilla(movementController.CasillaActual)

func _IntentarInteractuar() -> void:
	if collisionController == null:
		return
	var Objetivo: Entity = collisionController.ObtenerEntidadFrente(self)
	if Objetivo is Npc:
		(Objetivo as Npc).Interactuar(self)
