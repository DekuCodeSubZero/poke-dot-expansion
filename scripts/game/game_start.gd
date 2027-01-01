class_name GameStart
extends Node

@export var EscenaPlayer: Player
@export var MapaInicial: MapSection.mapID = MapSection.mapID.MAPSEC_NONE
@export var Spawn: Vector2i = Vector2i.ZERO

@onready var MapContainer: Node2D = $MapContainer

var MapaActual: GameMap
static var DatosCargaPendiente: SaveData = null

func _ready() -> void:
	add_to_group("game_start")
	if DatosCargaPendiente != null:
		var Carga: SaveData = DatosCargaPendiente
		DatosCargaPendiente = null
		if EscenaPlayer != null and GameData.JugadorData != null:
			EscenaPlayer.character = GameData.JugadorData
		await CargarMapa(Carga.MapaID, Vector2(Carga.CasillaJugador) * Globals.TILE_SIZE)
		if EscenaPlayer != null:
			EscenaPlayer.NvPiso = Carga.NivelPisoJugador
			if EscenaPlayer.movementController != null:
				EscenaPlayer.movementController.DireccionActual = Carga.DireccionJugador
			if EscenaPlayer.animController != null:
				EscenaPlayer.animController.AplicarAnimacion(EscenaPlayer, false)
		return
	SaveManager.IniciarNuevaPartida()
	if EscenaPlayer != null and GameData.JugadorData != null:
		EscenaPlayer.character = GameData.JugadorData
	var PosPixeles: Vector2 = Vector2(Spawn) * Globals.TILE_SIZE
	CargarMapa(MapaInicial, PosPixeles)

func CargarMapa(IDmap: MapSection.mapID, PosicionDestino: Vector2, EjecutarScripts: bool = true) -> bool:
	if EscenaPlayer == null:
		push_error("GameStart: No hay una escena Player asignada.")
		return false
	# Todo se valida ANTES de liberar el mapa actual, así un id inválido no deja el juego sin mapa.
	var RutaMapa: String = MapSection.mapScene.get(IDmap, "")
	if RutaMapa.is_empty() or not ResourceLoader.exists(RutaMapa):
		push_error("GameStart: No se encontró el mapa con ID %s" % IDmap)
		return false
	var NuevaEscena: PackedScene = load(RutaMapa) as PackedScene
	if NuevaEscena == null:
		push_error("GameStart: %s no es una escena." % RutaMapa)
		return false
	var Nodo: Node = NuevaEscena.instantiate()
	var NuevoMapa: GameMap = Nodo as GameMap
	if NuevoMapa == null:
		push_error("GameStart: la raíz de %s no es un GameMap." % RutaMapa)
		Nodo.free()
		return false
	var EraCambioDeMapa: bool = MapaActual != null
	var PosAnterior: Vector2 = EscenaPlayer.global_position
	if EscenaPlayer.get_parent() != self:
		EscenaPlayer.reparent(self)
	if MapaActual != null:
		MapaActual.queue_free()
	MapaActual = NuevoMapa
	MapContainer.add_child(MapaActual)
	var ContenedorEventos: Node = MapaActual.get_node_or_null("EventObj")
	if ContenedorEventos != null:
		EscenaPlayer.reparent(ContenedorEventos)
	EscenaPlayer.position = PosicionDestino
	if EscenaPlayer.movementController != null:
		EscenaPlayer.movementController.SincronizarCasilla(PosicionDestino, EscenaPlayer)
	if EraCambioDeMapa:
		MapCloud.DesplazarMundo(EscenaPlayer.global_position - PosAnterior)
	if EjecutarScripts:
		await EjecutarScriptsDeMapa()
	return true

func EjecutarScriptsDeMapa() -> void:
	var Mapa: GameMap = MapaActual
	if not is_instance_valid(Mapa) or Mapa.mapAttributes == null or Mapa.mapAttributes.mapScripts == null:
		return
	var Scripts: MapScripts = Mapa.mapAttributes.mapScripts
	if Scripts.onTransition != null:
		await EjecutarEvento(Scripts.onTransition, null)
		if Mapa != MapaActual:
			return
	for Entrada: MapFrameScript in Scripts.onWarpIntoMapTable:
		if Entrada != null and Entrada.mapEventScript != null and Entrada.variable != VarsID.ID.VAR_NONE:
			if VarsManager.GetVar(Entrada.variable) == Entrada.valor:
				await EjecutarEvento(Entrada.mapEventScript, null)
				break

func EjecutarEvento(ScriptEvento: GDScript, EntidadObjetivo: Entity = null) -> void:
	if ScriptEvento == null or EscenaPlayer == null:
		return
	var NodoScript: Node = Node.new()
	NodoScript.set_script(ScriptEvento)
	if not NodoScript is EventScript:
		push_error("GameStart: el script asignado no hereda de EventScript.")
		NodoScript.free()
		return
	add_child(NodoScript)
	await (NodoScript as EventScript).IniciarEvento(EscenaPlayer, EntidadObjetivo)
	NodoScript.queue_free()

func EjecutarWarp(WarpOrigen: WarpEvent) -> void:
	if WarpOrigen == null or WarpOrigen.mapaDestino == MapSection.mapID.MAPSEC_NONE or EscenaPlayer == null:
		return
	if EscenaPlayer._EnWarp:
		return
	var MapaID: MapSection.mapID = WarpOrigen.mapaDestino
	var IDdestino: int = WarpOrigen.warpDestinoID
	var Sonido: MusicID.SoundEffectID = WarpOrigen.sonidoWarp
	EscenaPlayer._EnWarp = true
	EscenaPlayer.statesController.CambiarEstado(StatesController.States.UI)
	MusicManager.ReproducirSe(Sonido)
	await FadeScreen.FadeOut(0.35)
	var Cargado: bool = await CargarMapa(MapaID, Vector2.ZERO, false)
	if not Cargado:
		await FadeScreen.FadeIn(0.35)
		EscenaPlayer.statesController.CambiarEstado(StatesController.States.IDLE)
		EscenaPlayer._EnWarp = false
		return
	var WarpDestino: WarpEvent = _BuscarWarpPorID(IDdestino)
	var CasillaLlegada: Vector2i = Vector2i.ZERO
	var DirLlegada: Vector2 = Vector2.DOWN
	var DarPaso: bool = false
	if WarpDestino != null:
		CasillaLlegada = WarpDestino.ObtenerCasilla()
		DirLlegada = WarpDestino.direccionAlLlegar
		DarPaso = WarpDestino.tipoLlegada == WarpEvent.TipoLlegada.DAR_PASO_SALIDA
		EscenaPlayer._UltimoWarpPisado = WarpDestino
	else:
		push_warning("GameStart: no se encontró WarpEvent con warpID %d en el mapa destino." % IDdestino)
	var pos_final: Vector2 = Vector2(CasillaLlegada) * Globals.TILE_SIZE
	EscenaPlayer.position = pos_final
	if EscenaPlayer.movementController != null:
		EscenaPlayer.movementController.SincronizarCasilla(pos_final, EscenaPlayer)
		if DirLlegada != Vector2.ZERO:
			EscenaPlayer.movementController.DireccionActual = DirLlegada
		EscenaPlayer.animController.AplicarAnimacion(EscenaPlayer, false)
	await EjecutarScriptsDeMapa()
	await FadeScreen.FadeIn(0.35)
	if DarPaso and EscenaPlayer.movementBehaviour != null:
		var AccionPaso: ObjEventMovement.ActionID = _DireccionAAccionWalk(DirLlegada)
		EscenaPlayer.statesController.CambiarEstado(StatesController.States.SCRIPT)
		await EscenaPlayer.movementBehaviour.EjecutarSecuencia(EscenaPlayer, [AccionPaso])
	EscenaPlayer.statesController.CambiarEstado(StatesController.States.IDLE)
	EscenaPlayer._EnWarp = false

func _BuscarWarpPorID(id: int) -> WarpEvent:
	if MapaActual == null:
		return null
	var contenedor: Node2D = MapaActual.get_node_or_null("Trigger")
	if contenedor == null:
		return null
	for hijo in contenedor.get_children():
		if hijo is WarpEvent and (hijo as WarpEvent).warpID == id:
			return hijo as WarpEvent
	return null

func _DireccionAAccionWalk(dir: Vector2) -> ObjEventMovement.ActionID:
	if dir == Vector2.UP: return ObjEventMovement.ActionID.WALK_UP
	if dir == Vector2.LEFT: return ObjEventMovement.ActionID.WALK_LEFT
	if dir == Vector2.RIGHT: return ObjEventMovement.ActionID.WALK_RIGHT
	return ObjEventMovement.ActionID.WALK_DOWN
