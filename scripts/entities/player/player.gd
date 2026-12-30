@tool
class_name Player
extends Entity

var _PuedeInteractuar: bool = true
var _CooldownInteraccion: float = 0.0
var _UltimoCoordEvent: CoordEvent = null
var _UltimaCasillaRevisada: Vector2i = Vector2i(-999, -999)
var _EnWarp: bool = false
var _UltimoWarpPisado: WarpEvent = null
var _EnInteraccion: bool = false
var _CooldownStart: float = 0.25

func _ready() -> void:
	super._ready()
	if not Engine.is_editor_hint() and character == null:
		push_error("Player: 'character' está vacío; asígnale un CharacterGame desde el Inspector.")

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or character == null or statesController == null:
		return
	if _EnWarp:
		# Durante un warp no se lee input, pero las secuencias (paso de salida, applymovement)
		# tienen que avanzar o el warp nunca termina.
		if movementBehaviour != null and movementBehaviour._EnSecuencia:
			movementBehaviour.AplicarComportamiento(self, ObjEventMovement.MovementTypeID.NONE, delta)
		return
	if _CooldownInteraccion > 0.0:
		_CooldownInteraccion -= delta
	if _CooldownStart > 0.0:
		_CooldownStart -= delta
	if not Input.is_action_pressed("buttonA"):
		_PuedeInteractuar = true
	if _EnInteraccion or statesController.EstadoActual in [StatesController.States.UI, StatesController.States.SCRIPT]:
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
		if _CooldownStart <= 0.0 and Input.is_action_just_pressed("buttonStart") and not DialogueBox.EstaActivo() and not FadeScreen.EstaOscurecido():
			StartMenu.AbrirMenu(self, _ObtenerNombreMapaActual())
			return
		if _PuedeInteractuar and _CooldownInteraccion <= 0.0 and not DialogueBox.EstaActivo() and Input.is_action_just_pressed("buttonA"):
			_PuedeInteractuar = false
			_IntentarInteractuar()
			return
		if Direccion != Vector2.ZERO and _ChequearWarpEmpuje(Direccion):
			return
	var QuiereCorrer: bool = Input.is_action_pressed("buttonB")
	statesController.ActualizarEstado(self, Direccion, QuiereCorrer, delta)
	if _ChequearWarpPisar():
		return
	_ChequearCoordEvents()
	_ChequearConexionMapa()

func _ObtenerNombreMapaActual() -> String:
	if get_parent() == null:
		return ""
	var Mapa: GameMap = get_parent().get_parent() as GameMap
	if Mapa != null and Mapa.mapAttributes != null:
		return Mapa.mapAttributes.mapName
	return ""

func _ChequearWarpEmpuje(Direccion: Vector2) -> bool:
	var ContenedorTriggers: Node = _ObtenerContenedorTriggers()
	if ContenedorTriggers == null:
		return false
	for Hijo in ContenedorTriggers.get_children():
		if Hijo is WarpEvent:
			var Warp: WarpEvent = Hijo as WarpEvent
			if Warp.tipoActivacion == WarpEvent.TipoActivacion.AL_EMPUJAR_DIRECCION:
				if Warp.PuedeActivar(self) and Warp.direccionEmpuje == Direccion:
					Warp.EjecutarWarp(self)
					return true
	return false

func _ChequearWarpPisar() -> bool:
	if movementController == null or not movementController.PasoTerminado:
		return false
	var ContenedorTriggers: Node = _ObtenerContenedorTriggers()
	if ContenedorTriggers == null:
		return false
	if is_instance_valid(_UltimoWarpPisado):
		if _UltimoWarpPisado.ObtenerCasilla() != movementController.CasillaActual:
			_UltimoWarpPisado = null
	for Hijo in ContenedorTriggers.get_children():
		if Hijo is WarpEvent:
			var Warp: WarpEvent = Hijo as WarpEvent
			if Warp == _UltimoWarpPisado:
				continue
			if Warp.tipoActivacion == WarpEvent.TipoActivacion.AL_PISAR and Warp.PuedeActivar(self):
				_UltimoWarpPisado = Warp
				if movementController.SeMueve:
					movementController.SeMueve = false
					movementController.CasillaDestino = movementController.CasillaActual
					position = Vector2(movementController.CasillaActual) * Globals.TILE_SIZE
					animController.AplicarAnimacion(self, false)
				Warp.EjecutarWarp(self)
				return true
	return false

func _ChequearCoordEvents() -> void:
	if movementController == null:
		return
	if statesController.EstadoActual in [StatesController.States.UI, StatesController.States.SCRIPT]:
		return
	var CasillaActual: Vector2i = movementController.CasillaActual
	if CasillaActual == _UltimaCasillaRevisada:
		return
	_UltimaCasillaRevisada = CasillaActual
	var ContenedorTriggers: Node = _ObtenerContenedorTriggers()
	if ContenedorTriggers == null:
		return
	if is_instance_valid(_UltimoCoordEvent):
		if not _UltimoCoordEvent.ObtenerRectCasillas().has_point(CasillaActual):
			_UltimoCoordEvent = null
	for Hijo in ContenedorTriggers.get_children():
		if Hijo is CoordEvent:
			var Evento: CoordEvent = Hijo as CoordEvent
			if Evento == _UltimoCoordEvent:
				continue
			if Evento.CoincideConJugador(self):
				_UltimoCoordEvent = Evento
				if movementController.SeMueve:
					movementController.SeMueve = false
					movementController.CasillaDestino = movementController.CasillaActual
					position = Vector2(movementController.CasillaActual) * Globals.TILE_SIZE
					animController.AplicarAnimacion(self, false)
				var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
				if GameStartNodo != null:
					GameStartNodo.EjecutarEvento(Evento.eventscript, null)
				break

func _IntentarInteractuar() -> void:
	if collisionController == null or _EnInteraccion:
		return
	var Objetivo: Entity = collisionController.ObtenerEntidadFrente(self)
	if Objetivo is Npc:
		_EnInteraccion = true
		await (Objetivo as Npc).Interactuar(self)
		_CooldownInteraccion = 0.3
		_EnInteraccion = false
		return
	var ContenedorTriggers := _ObtenerContenedorTriggers()
	if ContenedorTriggers == null:
		return
	var CasillaFrente: Vector2i = movementController.CasillaActual + Vector2i(movementController.DireccionActual)
	for Hijo in ContenedorTriggers.get_children():
		if Hijo is SignEvent:
			var Cartel := Hijo as SignEvent
			if Cartel.PuedeExaminar(self, CasillaFrente):
				var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
				if GameStartNodo != null:
					_EnInteraccion = true
					await GameStartNodo.EjecutarEvento(Cartel.eventscript, null)
					_CooldownInteraccion = 0.3
					_EnInteraccion = false
				return
	if tileBehaviorController != null and tileBehaviorController.IntentarExaminarFrente(self, CasillaFrente):
		return

func _ObtenerContenedorTriggers() -> Node:
	if get_parent() == null:
		return null
	var Mapa: GameMap = get_parent().get_parent() as GameMap
	if Mapa == null:
		return null
	return Mapa.get_node_or_null("Trigger")

func _ChequearConexionMapa() -> void:
	if movementController == null:
		return
	var Mapa: GameMap = get_parent().get_parent() as GameMap
	if Mapa == null or Mapa.mapAttributes == null or Mapa.ConnectionController == null:
		return
	var Limite: Rect2i = Rect2i(Vector2i.ZERO, Mapa.mapAttributes.mapSize)
	if not Limite.has_point(movementController.CasillaActual):
		Mapa.ConnectionController.IntentarCambiarPorCasilla(movementController.CasillaActual)



