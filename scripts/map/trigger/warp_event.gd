@tool
class_name WarpEvent
extends Node2D

enum TipoActivacion { AL_PISAR, AL_EMPUJAR_DIRECCION }

@export var mapaDestino: MapSection.mapID = MapSection.mapID.MAPSEC_NONE
@export var casillaDestino: Vector2i = Vector2i.ZERO
@export var direccionAlLlegar: Vector2 = Vector2.DOWN
@export var tipoActivacion: TipoActivacion = TipoActivacion.AL_PISAR
@export var direccionEmpuje: Vector2 = Vector2.DOWN
@export var sonidoWarp: MusicID.SoundEffectID = MusicID.SoundEffectID.SE_DOOR_ENTER

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		var Alineada: Vector2 = position.snapped(Vector2(Globals.TILE_SIZE, Globals.TILE_SIZE))
		if not position.is_equal_approx(Alineada):
			position = Alineada
		queue_redraw()

func ObtenerCasilla() -> Vector2i:
	return Vector2i((position / float(Globals.TILE_SIZE)).floor())

func EjecutarWarp(jugador: Player) -> void:
	if mapaDestino == MapSection.mapID.MAPSEC_NONE:
		return
	var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
	if GameStartNodo == null:
		return
	jugador.statesController.CambiarEstado(StatesController.States.UI)
	MusicManager.ReproducirSe(sonidoWarp)
	await FadeScreen.FadeOut(0.35)
	GameStartNodo.CargarMapa(mapaDestino, Vector2(casillaDestino) * Globals.TILE_SIZE)
	var ContenedorNuevo: Node = jugador._ObtenerContenedorTriggers()
	if ContenedorNuevo != null:
		for Hijo in ContenedorNuevo.get_children():
			if Hijo is WarpEvent and (Hijo as WarpEvent).ObtenerCasilla() == casillaDestino:
				jugador._UltimoWarpPisado = Hijo as WarpEvent
				break
	if direccionAlLlegar != Vector2.ZERO and jugador.movementController != null:
		jugador.movementController.DireccionActual = direccionAlLlegar
		jugador.animController.AplicarAnimacion(jugador, false)
	await FadeScreen.FadeIn(0.35)
	jugador.statesController.CambiarEstado(StatesController.States.IDLE)

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var RectPx: Rect2 = Rect2(Vector2.ZERO, Vector2(Globals.TILE_SIZE, Globals.TILE_SIZE))
	draw_rect(RectPx, Color(0.85, 0.25, 0.9, 0.4))
	draw_rect(RectPx, Color(0.95, 0.5, 1.0, 0.9), false, 1.0)
	var Fuente: Font = ThemeDB.fallback_font
	draw_string_outline(Fuente, Vector2(3, 11), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 2, Color.BLACK)
	draw_string(Fuente, Vector2(3, 11), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
