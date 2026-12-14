class_name StatesController
extends Node

## Estados de COMPORTAMIENTO de una entidad (qué está haciendo), no de gráficos. El gráfico y
## la animación se derivan de estos estados y del modo (caminar o correr), no al revés.
enum States {IDLE, MOVE, BUMP, TURN, UI, SCRIPT}

const TIEMPO_GIRO: float = 0.15 ## Tiempo que toma girar sin moverse del lugar
const COOLDOWN_BUMP: float = 0.4 ## Tiempo mínimo entre un sonido de choque y el siguiente

var EstadoActual: States = States.IDLE
var EstaCorriendo: bool = false
var TiempoGiro: float = 0.0 ## Acumulador de tiempo
var CooldownBump: float = 0.0

func CambiarEstado(NuevoEstado: States) -> void:
	if EstadoActual == NuevoEstado:
		return
	EstadoActual = NuevoEstado
	if EstadoActual == States.TURN:
		TiempoGiro = TIEMPO_GIRO
	elif EstadoActual != States.MOVE:
		EstaCorriendo = false

## Se llama en cada physics_process: el Player con el input, el NpcController con la dirección
## de su paso (Vector2.ZERO si no hay) y QuiereCorrer en false.
func ActualizarEstado(Entidad: Entity, Direccion: Vector2, QuiereCorrer: bool, delta: float) -> void:
	if Entidad.movementController == null or Entidad.animController == null or Entidad.character == null:
		return
	if CooldownBump > 0.0:
		CooldownBump -= delta
	var Mov: MovementController = Entidad.movementController
	var EsJugador: bool = Entidad is Player
	match EstadoActual:
		States.UI, States.SCRIPT:
			EstaCorriendo = false
			# Si ya iba a medio paso lo termina en vez de quedarse parada entre dos casillas
			# con la animación de caminar (pasa con lockall, que congela a todos a la vez).
			if Mov.SeMueve:
				Entidad.position = Mov.AplicarMovimiento(Entidad, Entidad.character, Vector2.ZERO, false, delta)
			Entidad.animController.AplicarAnimacion(Entidad, EstaCorriendo)
		States.IDLE:
			EstaCorriendo = false
			if Direccion != Vector2.ZERO:
				if EsJugador and Direccion != Mov.DireccionActual:
					# Un toque a otra dirección solo gira; mantenerla hace caminar (ver TURN).
					Mov.DireccionActual = Direccion
					CambiarEstado(States.TURN)
				else:
					CambiarEstado(States.MOVE)
					_ProcesarMovimiento(Entidad, Direccion, QuiereCorrer, delta)
					return
			Entidad.animController.AplicarAnimacion(Entidad, EstaCorriendo)
		States.TURN:
			TiempoGiro -= delta
			if Direccion == Vector2.ZERO:
				CambiarEstado(States.IDLE)
			elif Direccion != Mov.DireccionActual:
				Mov.DireccionActual = Direccion
				TiempoGiro = TIEMPO_GIRO
			elif TiempoGiro <= 0.0:
				CambiarEstado(States.MOVE)
				_ProcesarMovimiento(Entidad, Direccion, QuiereCorrer, delta)
				return
			Entidad.animController.AplicarAnimacion(Entidad, EstaCorriendo)
		States.MOVE:
			_ProcesarMovimiento(Entidad, Direccion, QuiereCorrer, delta)
		States.BUMP:
			if Direccion == Vector2.ZERO:
				CambiarEstado(States.IDLE)
				Entidad.animController.AplicarAnimacion(Entidad, EstaCorriendo)
			else:
				# Se reintenta el paso en cada tick: si el obstáculo se fue, la entidad sigue
				# caminando sin tener que soltar la tecla. Si sigue ahí, vuelve a chocar.
				_ProcesarMovimiento(Entidad, Direccion, QuiereCorrer, delta)

## Movimiento común a MOVE, BUMP y al inicio de IDLE/TURN: calcula si corre, mueve, decide
## el siguiente estado y aplica gráfico y animación.
func _ProcesarMovimiento(Entidad: Entity, Direccion: Vector2, QuiereCorrer: bool, delta: float) -> void:
	var Mov: MovementController = Entidad.movementController
	EstaCorriendo = (Direccion != Vector2.ZERO or Mov.SeMueve) and QuiereCorrer
	Entidad.position = Mov.AplicarMovimiento(Entidad, Entidad.character, Direccion, EstaCorriendo, delta)
	if Mov.Chocando:
		EstaCorriendo = false
		CambiarEstado(States.BUMP)
		_SonarChoque(Entidad)
	elif Mov.SeMueve:
		CambiarEstado(States.MOVE)
	elif Direccion == Vector2.ZERO:
		CambiarEstado(States.IDLE)
	# El gráfico lo decide la Entity (según ObjEvents.owVariantes), este controlador no toca el CharacterGame.
	Entidad.AplicarGraficoPorEstado(EstaCorriendo)
	Entidad.animController.AplicarAnimacion(Entidad, EstaCorriendo)

func _SonarChoque(Entidad: Entity) -> void:
	if not Entidad is Player or CooldownBump > 0.0:
		return
	if Entidad.tileBehaviorController != null and Entidad.tileBehaviorController.EstaOcupado(Entidad):
		return
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_PLAYER_BUMP)
	CooldownBump = COOLDOWN_BUMP
