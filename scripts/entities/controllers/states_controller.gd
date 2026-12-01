class_name StatesController
extends Node

enum States {IDLE, MOVE, BUMP, TURN, UI, SCRIPT}

const TIEMPO_GIRO: float = 0.15 ## Tiempo que toma para girar sin moverse del lugar
var EstadoActual: States = States.IDLE
var EstaCorriendo: bool = false
var TiempoGiro:  float = 0.0 ## Acumulador de tiempo
var CooldownBump: float = 0.0

func CambiarEstado(NuevoEstado: States) -> void:
	if EstadoActual == NuevoEstado:
		return
	EstadoActual = NuevoEstado
	if EstadoActual == States.TURN:
		TiempoGiro = TIEMPO_GIRO
	elif EstadoActual != States.MOVE:
		EstaCorriendo = false

func ActualizarEstado(Entidad: Entity, Direccion: Vector2, QuiereCorrer: bool, delta: float) -> void:
	if Entidad.movementController == null or Entidad.animController == null or Entidad.character == null:
		return
	if CooldownBump >= 0.0:
		CooldownBump -= delta
	match EstadoActual:
		States.UI, States.SCRIPT:
			EstaCorriendo = false
			Entidad.animController.AplicarAnimacion(Entidad.AnimacionChar, Entidad.movementController.DireccionActual, false, false, false)
		States.IDLE:
			EstaCorriendo = false
			if Direccion != Vector2.ZERO:
				if Entidad is Player and Direccion != Entidad.movementController.DireccionActual:
					Entidad.movementController.DireccionActual = Direccion
					CambiarEstado(States.TURN)
				else:
					CambiarEstado(States.MOVE)
					_ProcesarMovimiento(Entidad, Direccion, QuiereCorrer, delta)
					return
			Entidad.animController.AplicarAnimacion(Entidad.AnimacionChar, Entidad.movementController.DireccionActual, false, false, false)
		States.TURN:
			TiempoGiro -= delta
			if Direccion == Vector2.ZERO:
				CambiarEstado(States.IDLE)
			elif Direccion != Entidad.movementController.DireccionActual:
				Entidad.movementController.DireccionActual = Direccion
				TiempoGiro = TIEMPO_GIRO
			elif TiempoGiro <= 0.0:
				CambiarEstado(States.MOVE)
				_ProcesarMovimiento(Entidad, Direccion, QuiereCorrer, delta)
				return
			Entidad.animController.AplicarAnimacion(Entidad.AnimacionChar, Entidad.movementController.DireccionActual, false, false, false)
		States.MOVE:
			_ProcesarMovimiento(Entidad, Direccion, QuiereCorrer, delta)
		States.BUMP:
			EstaCorriendo = false
			if Direccion == Vector2.ZERO:
				CambiarEstado(States.IDLE)
			elif Direccion != Entidad.movementController.DireccionActual:
				Entidad.movementController.DireccionActual = Direccion
				CambiarEstado(States.MOVE)
				_ProcesarMovimiento(Entidad, Direccion, QuiereCorrer, delta)
				return
			else:
				if Entidad is Player and CooldownBump <= 0.0:
					MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_PLAYER_BUMP)
					CooldownBump = 0.4
				Entidad.animController.AplicarAnimacion(Entidad.AnimacionChar, Entidad.movementController.DireccionActual, true, false, Entidad.movementController.EsPrimerPaso)

func _ProcesarMovimiento(Entidad: Entity, Direccion: Vector2, QuiereCorrer: bool, delta: float) -> void:
	EstaCorriendo = (Direccion != Vector2.ZERO or Entidad.movementController.SeMueve) and QuiereCorrer
	Entidad.position = Entidad.movementController.AplicarMovimiento(Entidad, Entidad.character, Direccion, EstaCorriendo, delta)
	if Entidad.movementController.Chocando:
		CambiarEstado(States.BUMP)
		if Entidad is Player and CooldownBump <= 0.0:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_PLAYER_BUMP)
			CooldownBump = 0.4
	elif not Entidad.movementController.SeMueve and Direccion == Vector2.ZERO:
		CambiarEstado(States.IDLE)
	if (EstaCorriendo):
		Entidad.character.charGraphic = ObjEvents.owID.OBJ_KAEL_RUN
	else:
		Entidad.character.charGraphic = ObjEvents.owID.OBJ_KAEL_NORMAL
	Entidad.animController.AplicarAnimacion(Entidad.AnimacionChar, Entidad.movementController.DireccionActual, Entidad.movementController.SeMueve or EstadoActual == States.BUMP, EstaCorriendo, Entidad.movementController.EsPrimerPaso)
