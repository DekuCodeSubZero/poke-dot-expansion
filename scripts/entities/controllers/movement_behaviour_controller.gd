class_name MovementBehaviourController
extends Node

signal SecuenciaTerminada

var DirElegida: Vector2 = Vector2.DOWN
var TiempoRestante: float = 0.0
var Rotando: bool = false
var DesplazamientoPasos: Vector2i = Vector2i.ZERO

var _ColaSecuencia: Array[ObjEventMovement.ActionID] = []
var _EnSecuencia: bool = false
var _CorriendoActual: bool = false
var _TimerAccion: float = 0.0
var _EnAccionTemporal: bool = false

func _ready() -> void:
	TiempoRestante = randf_range(0.0, 2.5)

## Llamado desde EventScript.applymovement(entidad, pasos, correr)
func EjecutarSecuencia(Entidad: Entity, Acciones: Array[ObjEventMovement.ActionID]) -> void:
	if Entidad == null or Entidad.movementController == null or Entidad.statesController == null:
		SecuenciaTerminada.emit()
		return
	_ColaSecuencia = Acciones.duplicate()
	_EnSecuencia = true
	_EnAccionTemporal = false
	await SecuenciaTerminada

## Llamado en cada _physics_process por Npc (y por Player cuando está en estado SCRIPT)
func AplicarComportamiento(Entidad: Entity, BehaviourID: ObjEventMovement.MovementTypeID, delta: float) -> void:
	if Entidad.movementController == null or Entidad.animController == null or Entidad.statesController == null:
		return
	# 1. Prioridad máxima: secuencia forzada por script (applymovement)
	if _EnSecuencia:
		_ProcesarSecuencia(Entidad, delta)
		return
	# 2. Si está bloqueado por UI o SCRIPT sin secuencia activa, solo anima quieto
	if Entidad.statesController.EstadoActual in [StatesController.States.UI, StatesController.States.SCRIPT]:
		Entidad.statesController.ActualizarEstado(Entidad, Vector2.ZERO, false, delta)
		return
	# 3. Rutinas normales de NPC
	if BehaviourID == ObjEventMovement.MovementTypeID.NONE:
		return
	var DirPaso: Vector2 = Vector2.ZERO
	if ObjEventMovement.DIRECCIONES_PERMITIDAS.has(BehaviourID):
		VerificarDireccionPermitida(Entidad, BehaviourID, delta)
	elif ObjEventMovement.DIRECCION_HORARIA.has(BehaviourID):
		VerificarRotacionHoraria(Entidad, BehaviourID)
	elif ObjEventMovement.DIRECCIONES_WANDER.has(BehaviourID):
		DirPaso = VerificarCaminarAleatoreamente(Entidad, BehaviourID, delta)
	Entidad.statesController.ActualizarEstado(Entidad, DirPaso, false, delta)
	if Entidad.movementController.Chocando and DirPaso != Vector2.ZERO:
		DesplazamientoPasos -= Vector2i(DirPaso)

func _ProcesarSecuencia(Entidad: Entity, delta: float) -> void:
	var Mov: MovementController = Entidad.movementController
	# Si está esperando un delay o caminando en el sitio
	if _EnAccionTemporal:
		_TimerAccion -= delta
		if _TimerAccion <= 0.0:
			_EnAccionTemporal = false
		return
	# Si hay un paso de 16px en curso, lo completamos
	if Mov.SeMueve:
		Entidad.position = Mov.AplicarMovimiento(Entidad, Entidad.character, Vector2.ZERO, _CorriendoActual, delta)
		Entidad.AplicarGraficoPorEstado(_CorriendoActual)
		Entidad.animController.AplicarAnimacion(Entidad, _CorriendoActual)
		return
	# Si no se está moviendo, sacamos la siguiente acción de la cola
	if _ColaSecuencia.is_empty():
		_EnSecuencia = false
		_CorriendoActual = false
		Entidad.AplicarGraficoPorEstado(false)
		Entidad.animController.AplicarAnimacion(Entidad, false)
		SecuenciaTerminada.emit()
		return
	var Accion: ObjEventMovement.ActionID = _ColaSecuencia.pop_front()
	_EjecutarAccionUnica(Entidad, Accion, delta)

func _EjecutarAccionUnica(Entidad: Entity, Accion: ObjEventMovement.ActionID, delta: float) -> void:
	var Mov: MovementController = Entidad.movementController
	var Dir: Vector2 = Vector2.ZERO
	_CorriendoActual = false
	match Accion:
		ObjEventMovement.ActionID.FACE_DOWN:
			Mov.DireccionActual = Vector2.DOWN
		ObjEventMovement.ActionID.FACE_UP:
			Mov.DireccionActual = Vector2.UP
		ObjEventMovement.ActionID.FACE_LEFT:
			Mov.DireccionActual = Vector2.LEFT
		ObjEventMovement.ActionID.FACE_RIGHT:
			Mov.DireccionActual = Vector2.RIGHT
		ObjEventMovement.ActionID.WALK_DOWN: Dir = Vector2.DOWN
		ObjEventMovement.ActionID.WALK_UP: Dir = Vector2.UP
		ObjEventMovement.ActionID.WALK_LEFT: Dir = Vector2.LEFT
		ObjEventMovement.ActionID.WALK_RIGHT: Dir = Vector2.RIGHT
		ObjEventMovement.ActionID.RUN_DOWN:
			Dir = Vector2.DOWN
			_CorriendoActual = true
		ObjEventMovement.ActionID.RUN_UP:
			Dir = Vector2.UP
			_CorriendoActual = true
		ObjEventMovement.ActionID.RUN_LEFT:
			Dir = Vector2.LEFT
			_CorriendoActual = true
		ObjEventMovement.ActionID.RUN_RIGHT:
			Dir = Vector2.RIGHT
			_CorriendoActual = true
		ObjEventMovement.ActionID.WALK_IN_PLACE_DOWN:
			Mov.DireccionActual = Vector2.DOWN
			_IniciarPasoEnSitio(Entidad, 0.35)
			return
		ObjEventMovement.ActionID.WALK_IN_PLACE_UP:
			Mov.DireccionActual = Vector2.UP
			_IniciarPasoEnSitio(Entidad, 0.35)
			return
		ObjEventMovement.ActionID.WALK_IN_PLACE_LEFT:
			Mov.DireccionActual = Vector2.LEFT
			_IniciarPasoEnSitio(Entidad, 0.35)
			return
		ObjEventMovement.ActionID.WALK_IN_PLACE_RIGHT:
			Mov.DireccionActual = Vector2.RIGHT
			_IniciarPasoEnSitio(Entidad, 0.35)
			return
		ObjEventMovement.ActionID.DELAY_SHORT:
			_TimerAccion = 0.25
			_EnAccionTemporal = true
		ObjEventMovement.ActionID.DELAY_MEDIUM:
			_TimerAccion = 0.5
			_EnAccionTemporal = true
		ObjEventMovement.ActionID.DELAY_LONG:
			_TimerAccion = 1.0
			_EnAccionTemporal = true
	if Dir != Vector2.ZERO:
		Entidad.position = Mov.AplicarMovimiento(Entidad, Entidad.character, Dir, _CorriendoActual, delta)
	Entidad.AplicarGraficoPorEstado(_CorriendoActual)
	Entidad.animController.AplicarAnimacion(Entidad, _CorriendoActual)

func _IniciarPasoEnSitio(Entidad: Entity, Duracion: float) -> void:
	_TimerAccion = Duracion
	_EnAccionTemporal = true
	Entidad.movementController.EsPrimerPaso = not Entidad.movementController.EsPrimerPaso
	var Nombre: String = ("first_step_" if Entidad.movementController.EsPrimerPaso else "second_step_") + Entidad.animController.ObtenerNombre(Entidad.movementController.DireccionActual)
	if Entidad.AnimacionChar != null:
		Entidad.AnimacionChar.play(Nombre)

# --Helpers de rutinas--
func VerificarDireccionPermitida(Entidad: Entity, BehaviourID: ObjEventMovement.MovementTypeID, delta: float) -> void:
	var Direcciones: Array = ObjEventMovement.DIRECCIONES_PERMITIDAS[BehaviourID]
	if Direcciones.size() == 1:
		Entidad.movementController.DireccionActual = Direcciones[0]
	else:
		TiempoRestante -= delta
		if TiempoRestante <= 0.0:
			DirElegida = Direcciones.pick_random()
			Entidad.movementController.DireccionActual = DirElegida
			TiempoRestante = randf_range(0.8, 2.0)

func VerificarRotacionHoraria(Entidad: Entity, BehaviourID: ObjEventMovement.MovementTypeID) -> void:
	if Rotando:
		return
	Rotando = true
	var DireccionesHorarias: Array = ObjEventMovement.DIRECCION_HORARIA[BehaviourID]
	for i in DireccionesHorarias:
		# No toca la dirección mientras el NPC está en un evento (hablando, applymovement...):
		# antes seguía girando y deshacía el faceplayer en plena conversación.
		while is_instance_valid(Entidad) and _EstaPausado(Entidad):
			await get_tree().physics_frame
		if not is_instance_valid(Entidad):
			return
		Entidad.movementController.DireccionActual = i
		await get_tree().create_timer(1.0).timeout
		if not is_instance_valid(Entidad):
			return
	Rotando = false

func _EstaPausado(Entidad: Entity) -> bool:
	return _EnSecuencia or Entidad.statesController.EstadoActual in [StatesController.States.UI, StatesController.States.SCRIPT]

func VerificarCaminarAleatoreamente(Entidad: Entity, BehaviourID: ObjEventMovement.MovementTypeID, delta: float) -> Vector2:
	var DirPaso: Vector2 = Vector2.ZERO
	var Datos: NpcData = Entidad.character as NpcData
	if Datos == null:
		return DirPaso
	if not Entidad.movementController.SeMueve:
		TiempoRestante -= delta
		if TiempoRestante <= 0.0:
			var Dirs: Array = ObjEventMovement.DIRECCIONES_WANDER[BehaviourID]
			var Candidata: Vector2 = Dirs.pick_random()
			var NuevoDesplazamiento: Vector2i = DesplazamientoPasos + Vector2i(Candidata)
			var Rango: Vector2i = Datos.RangoMovimiento
			if abs(NuevoDesplazamiento.x) <= Rango.x and abs(NuevoDesplazamiento.y) <= Rango.y:
				DirPaso = Candidata
				DesplazamientoPasos = NuevoDesplazamiento
			else:
				Entidad.movementController.DireccionActual = Candidata
			TiempoRestante = randf_range(1.0, 2.5)
	return DirPaso
