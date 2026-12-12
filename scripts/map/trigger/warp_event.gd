@tool
class_name WarpEvent
extends Node2D

enum TipoActivacion { AL_PISAR = 0, AL_EMPUJAR_DIRECCION = 1 }
enum TipoLlegada { NORMAL = 0, DAR_PASO_SALIDA = 1 }

## ID único de ESTE warp dentro del mapa actual (0, 1, 2... como en Porymap).
@export var warpID: int = 0
@export var mapaDestino: MapSection.mapID = MapSection.mapID.MAPSEC_NONE
## El warpID del nodo WarpEvent al que llegarás dentro de mapaDestino.
@export var warpDestinoID: int = 0

@export_group("Comportamiento")
@export var tipoActivacion: TipoActivacion = TipoActivacion.AL_PISAR
@export var direccionEmpuje: Vector2 = Vector2.DOWN
@export var tipoLlegada: TipoLlegada = TipoLlegada.NORMAL
@export var direccionAlLlegar: Vector2 = Vector2.DOWN
@export var sonidoWarp: MusicID.SoundEffectID = MusicID.SoundEffectID.SE_DOOR_ENTER
@export_range(0, 14) var elevation: int = 0

func _ready() -> void:
	if Engine.is_editor_hint():
		queue_redraw()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		var Alineada: Vector2 = position.snapped(Vector2(Globals.TILE_SIZE, Globals.TILE_SIZE))
		if not position.is_equal_approx(Alineada):
			position = Alineada
			queue_redraw()

func ObtenerCasilla() -> Vector2i:
	return Vector2i((position / float(Globals.TILE_SIZE)).floor())

func PuedeActivar(jugador: Player) -> bool:
	if mapaDestino == MapSection.mapID.MAPSEC_NONE or jugador == null or jugador.movementController == null:
		return false
	if ObtenerCasilla() != jugador.movementController.CasillaActual:
		return false
	if elevation > 0 and jugador.NvPiso != elevation:
		return false
	return true

func EjecutarWarp(_jugador: Player) -> void:
	var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
	if GameStartNodo != null:
		GameStartNodo.EjecutarWarp(self)

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var RectPx: Rect2 = Rect2(Vector2.ZERO, Vector2(Globals.TILE_SIZE, Globals.TILE_SIZE))
	draw_rect(RectPx, Color(0.85, 0.25, 0.9, 0.4))
	draw_rect(RectPx, Color(0.95, 0.5, 1.0, 0.9), false, 1.0)
	var Fuente: Font = ThemeDB.fallback_font
	draw_string_outline(Fuente, Vector2(2, 11), "W%d" % warpID, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, Color.BLACK)
	draw_string(Fuente, Vector2(2, 11), "W%d" % warpID, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)



