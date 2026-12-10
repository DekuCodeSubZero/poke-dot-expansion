@tool
class_name Player
extends Entity

var _PuedeInteractuar: bool = true
var _CooldownInteraccion: float = 0.0
var _UltimoCoordEvent: CoordEvent = null

func _ready() -> void:
	super._ready()
	if not Engine.is_editor_hint() and character == null:
		push_error("Player: 'character' está vacío; asígnale un CharacterGame desde el Inspector.")

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or character == null or statesController == null:
		return
	if _CooldownInteraccion > 0.0:
		_CooldownInteraccion -= delta
	if not Input.is_action_pressed("buttonA"):
		_PuedeInteractuar = true
	if statesController.EstadoActual in [StatesController.States.UI, StatesController.States.SCRIPT]:
		if movementBehaviour != null:
			movementBehaviour.AplicarComportamiento(self, ObjEventMovement.MovementTypeID.NONE, delta)
		else:
			statesController.ActualizarEstado(self, Vector2.ZERO, false, delta)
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
		if _PuedeInteractuar and _CooldownInteraccion <= 0.0 and Input.is_action_just_pressed("buttonA"):
			_PuedeInteractuar = false
			_IntentarInteractuar()
			return
	var QuiereCorrer: bool = Input.is_action_pressed("buttonB")
	statesController.ActualizarEstado(self, Direccion, QuiereCorrer, delta)
	_ChequearCoordEvents()
	_ChequearConexionMapa()

func _ChequearCoordEvents() -> void:
	if movementController == null or movementController.SeMueve:
		return
	if statesController.EstadoActual != StatesController.States.IDLE:
		return
	var Mapa: GameMap = get_parent().get_parent() as GameMap
	if Mapa == null:
		return
	var ContenedorTriggers: Node = Mapa.get_node_or_null("Trigger")
	if ContenedorTriggers == null:
		return
	if is_instance_valid(_UltimoCoordEvent):
		if not _UltimoCoordEvent.ObtenerRectCasillas().has_point(movementController.CasillaActual):
			_UltimoCoordEvent = null
	for Hijo in ContenedorTriggers.get_children():
		if Hijo is CoordEvent:
			var Evento: CoordEvent = Hijo as CoordEvent
			if Evento == _UltimoCoordEvent:
				continue
			if Evento.CoincideConJugador(self):
				_UltimoCoordEvent = Evento
				var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
				if GameStartNodo != null:
					GameStartNodo.EjecutarEvento(Evento.script, null)
				break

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
		await (Objetivo as Npc).Interactuar(self)
		_CooldownInteraccion = 0.25 
