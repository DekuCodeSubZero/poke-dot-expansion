class_name GameStart
extends Node

@export var EscenaPlayer: Player
@export var MapaInicial: MapSection.mapID = MapSection.mapID.MAPSEC_NONE
@export var Spawn: Vector2i = Vector2i.ZERO

@onready var MapContainer: Node2D = $MapContainer

var MapaActual: GameMap

func _ready() -> void:
	add_to_group("game_start")
	var PosPixeles: Vector2 = Vector2(Spawn) * Globals.TILE_SIZE
	CargarMapa(MapaInicial, PosPixeles)

func CargarMapa(IDmap: MapSection.mapID, PosicionDestino: Vector2) -> void:
	if EscenaPlayer == null:
		push_error("GameStart: No hay una escena Player asignada.")
		return
	var EraCambioDeMapa: bool = MapaActual != null
	var PosAnterior: Vector2 = EscenaPlayer.global_position
	if EscenaPlayer.get_parent() != self:
		EscenaPlayer.reparent(self)
	if MapaActual != null:
		MapaActual.queue_free()
		MapaActual = null
	var RutaMapa: String = MapSection.mapScene.get(IDmap, "")
	if RutaMapa.is_empty() or not ResourceLoader.exists(RutaMapa):
		push_error("GameStart: No se encontró el mapa con ID %s" % IDmap)
		return
	var NuevaEscena: PackedScene = load(RutaMapa) as PackedScene
	MapaActual = NuevaEscena.instantiate() as GameMap
	MapContainer.add_child(MapaActual)
	var ContenedorEventos: Node = MapaActual.get_node_or_null("EventObj")
	if ContenedorEventos != null:
		EscenaPlayer.reparent(ContenedorEventos)
	EscenaPlayer.position = PosicionDestino
	if EscenaPlayer.movementController != null:
		EscenaPlayer.movementController.SincronizarCasilla(PosicionDestino, EscenaPlayer)
	if EraCambioDeMapa:
		MapCloud.DesplazarMundo(EscenaPlayer.global_position - PosAnterior)
	if MapaActual.mapAttributes != null and MapaActual.mapAttributes.mapScripts != null:
		var mapScript: MapScripts = MapaActual.mapAttributes.mapScripts
		if mapScript.onTransition != null:
			await EjecutarEvento(mapScript.onTransition, null)
		for Entrada: MapFrameScript in mapScript.onWarpIntoMapTable:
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

func EjecutarWarp(warp_origen: WarpEvent) -> void:
	if warp_origen == null or warp_origen.mapaDestino == MapSection.mapID.MAPSEC_NONE or EscenaPlayer == null:
		return
	var mapa_id: MapSection.mapID = warp_origen.mapaDestino
	var id_destino: int = warp_origen.warpDestinoID
	var sonido: MusicID.SoundEffectID = warp_origen.sonidoWarp
	EscenaPlayer._EnWarp = true
	EscenaPlayer.statesController.CambiarEstado(StatesController.States.UI)
	MusicManager.ReproducirSe(sonido)
	await FadeScreen.FadeOut(0.35)
	CargarMapa(mapa_id, Vector2.ZERO)
	var warp_destino: WarpEvent = _BuscarWarpPorID(id_destino)
	var casilla_llegada: Vector2i = Vector2i.ZERO
	var dir_llegada: Vector2 = Vector2.DOWN
	var dar_paso: bool = false
	if warp_destino != null:
		casilla_llegada = warp_destino.ObtenerCasilla()
		dir_llegada = warp_destino.direccionAlLlegar
		dar_paso = warp_destino.tipoLlegada == WarpEvent.TipoLlegada.DAR_PASO_SALIDA
		EscenaPlayer._UltimoWarpPisado = warp_destino
	else:
		push_warning("GameStart: no se encontró WarpEvent con warpID %d en el mapa destino." % id_destino)
	var pos_final: Vector2 = Vector2(casilla_llegada) * Globals.TILE_SIZE
	EscenaPlayer.position = pos_final
	if EscenaPlayer.movementController != null:
		EscenaPlayer.movementController.SincronizarCasilla(pos_final, EscenaPlayer)
		if dir_llegada != Vector2.ZERO:
			EscenaPlayer.movementController.DireccionActual = dir_llegada
		EscenaPlayer.animController.AplicarAnimacion(EscenaPlayer, false)
	await FadeScreen.FadeIn(0.35)
	if dar_paso and EscenaPlayer.movementBehaviour != null:
		var accion_paso := _DireccionAAccionWalk(dir_llegada)
		EscenaPlayer.statesController.CambiarEstado(StatesController.States.SCRIPT)
		await EscenaPlayer.movementBehaviour.EjecutarSecuencia(EscenaPlayer, [accion_paso])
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
