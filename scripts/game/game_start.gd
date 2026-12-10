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
