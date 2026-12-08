class_name EventScript
extends Node

const FACE_DOWN = ObjEventMovement.ActionID.FACE_DOWN
const FACE_UP = ObjEventMovement.ActionID.FACE_UP
const FACE_LEFT = ObjEventMovement.ActionID.FACE_LEFT
const FACE_RIGHT = ObjEventMovement.ActionID.FACE_RIGHT

const WALK_DOWN = ObjEventMovement.ActionID.WALK_DOWN
const WALK_UP = ObjEventMovement.ActionID.WALK_UP
const WALK_LEFT = ObjEventMovement.ActionID.WALK_LEFT
const WALK_RIGHT = ObjEventMovement.ActionID.WALK_RIGHT

const RUN_DOWN = ObjEventMovement.ActionID.RUN_DOWN
const RUN_UP = ObjEventMovement.ActionID.RUN_UP
const RUN_LEFT = ObjEventMovement.ActionID.RUN_LEFT
const RUN_RIGHT = ObjEventMovement.ActionID.RUN_RIGHT

const WALK_IN_PLACE_DOWN = ObjEventMovement.ActionID.WALK_IN_PLACE_DOWN
const WALK_IN_PLACE_UP = ObjEventMovement.ActionID.WALK_IN_PLACE_UP
const WALK_IN_PLACE_LEFT = ObjEventMovement.ActionID.WALK_IN_PLACE_LEFT
const WALK_IN_PLACE_RIGHT = ObjEventMovement.ActionID.WALK_IN_PLACE_RIGHT

const DELAY_SHORT = ObjEventMovement.ActionID.DELAY_SHORT
const DELAY_MEDIUM = ObjEventMovement.ActionID.DELAY_MEDIUM
const DELAY_LONG = ObjEventMovement.ActionID.DELAY_LONG

var Jugador: Player
var Objetivo: Entity

func Ejecutar() -> void:
	pass

func IniciarEvento(player: Player, EntidadObjeto: Entity = null) -> void:
	Jugador = player
	Objetivo = EntidadObjeto
	lock()
	await Ejecutar()
	release()

func lock() -> void:
	if Jugador != null and Jugador.statesController != null:
		Jugador.statesController.CambiarEstado(StatesController.States.UI)
	if Objetivo != null and Objetivo.statesController != null:
		Objetivo.statesController.CambiarEstado(StatesController.States.SCRIPT)

func release() -> void:
	if Jugador != null and Jugador.statesController != null:
		Jugador.statesController.CambiarEstado(StatesController.States.IDLE)
	if Objetivo != null and Objetivo.statesController != null:
		Objetivo.statesController.CambiarEstado(StatesController.States.IDLE)

# --- Comandos de Diálogo y Audio ---
func msgbox(Texto: Variant) -> void:
	await DialogueBox.MostrarDialogo(Texto)

func playse(ID: MusicID.SoundEffectID) -> void:
	MusicManager.ReproducirSe(ID)

func playme(ID: MusicID.MusicEffectID, Esperar: bool = true) -> void:
	MusicManager.ReproducirEfectoMusical(ID)
	if Esperar and MusicManager.Me != null and MusicManager.Me.playing:
		await MusicManager.Me.finished

func playbgm(ID: MusicID.MapMusicID) -> void:
	MusicManager.ReproducirMapa(ID)

func restorebgm() -> void:
	if Jugador != null and Jugador.get_parent() != null:
		var Mapa: GameMap = Jugador.get_parent().get_parent() as GameMap
		if Mapa != null and Mapa.mapAttributes != null:
			MusicManager.ReproducirMapa(Mapa.mapAttributes.mapMusic)

func wait(Segundos: float) -> void:
	await get_tree().create_timer(Segundos).timeout

# --- Comandos de Movimiento y Giro ---
func faceplayer() -> void:
	if Jugador != null and Objetivo != null and Objetivo.movementController != null and Jugador.movementController != null:
		turn(Objetivo, -Jugador.movementController.DireccionActual)

func turn(Entidad: Entity, Dir: Variant) -> void:
	var VecDir: Vector2 = _ResolverDireccion(Dir)
	if Entidad != null and Entidad.movementController != null and VecDir != Vector2.ZERO:
		Entidad.movementController.DireccionActual = VecDir
		if Entidad.animController != null:
			Entidad.animController.AplicarAnimacion(Entidad, false)

func applymovement(Entidad: Entity, Acciones: Array[ObjEventMovement.ActionID]) -> void:
	if Entidad == null or Entidad.movementBehaviour == null or Entidad.statesController == null:
		return
	var EstadoAnterior: StatesController.States = Entidad.statesController.EstadoActual
	Entidad.statesController.CambiarEstado(StatesController.States.SCRIPT)
	await Entidad.movementBehaviour.EjecutarSecuencia(Entidad, Acciones)
	if is_instance_valid(Entidad):
		Entidad.statesController.CambiarEstado(EstadoAnterior)

func _ResolverDireccion(Dir: Variant) -> Vector2:
	if Dir is Vector2:
		return Dir
	if Dir is String:
		match (Dir as String).to_lower().strip_edges():
			"up", "arriba": return Vector2.UP
			"down", "abajo": return Vector2.DOWN
			"left", "izquierda": return Vector2.LEFT
			"right", "derecha": return Vector2.RIGHT
	return Vector2.ZERO

# --- Comandos de Mundo y Progreso ---
func warp(MapaID: MapSection.mapID, Casilla: Vector2i) -> void:
	var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
	if GameStartNodo != null:
		GameStartNodo.CargarMapa(MapaID, Vector2(Casilla) * Globals.TILE_SIZE)

func setweather(ClimaID: WeatherID.ID, Intensidad: int = 5, Fade: bool = true) -> void:
	if ClimaID != WeatherID.ID.NONE and Intensidad <= 0:
		Intensidad = WeatherController.INTENSIDAD_DEFECTO
	WeatherManager.AplicarWeather(ClimaID, Intensidad, Fade, true)
	
func givemoney(Cantidad: float) -> void:
	if Jugador != null and Jugador.character != null:
		Jugador.character.charMoney = maxf(0.0, Jugador.character.charMoney + Cantidad)
