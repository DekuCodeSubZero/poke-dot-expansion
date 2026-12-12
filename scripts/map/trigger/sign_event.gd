@tool
class_name SignEvent
extends Node2D

enum DireccionRequerida { CUALQUIERA = 0, ARRIBA = 1, ABAJO = 2, IZQUIERDA = 3, DERECHA = 4}
@export var eventscript: GDScript
@export var direccionRequerida: DireccionRequerida = DireccionRequerida.CUALQUIERA
@export_range(0, 14) var elevation: int = 0

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		var Alineada: Vector2 = position.snapped(Vector2(Globals.TILE_SIZE, Globals.TILE_SIZE))
		if not position.is_equal_approx(Alineada):
			position = Alineada
			queue_redraw()

func ObtenerCasilla() -> Vector2i:
	return Vector2i((position / float(Globals.TILE_SIZE)).floor())

func PuedeExaminar(jugador: Player, casilla_frente: Vector2i) -> bool:
	if eventscript == null or ObtenerCasilla() != casilla_frente:
		return false
	if elevation > 0 and jugador.NvPiso != elevation:
		return false
	var DirPlayer: Vector2 = jugador.movementController.DireccionActual
	match direccionRequerida:
		DireccionRequerida.ARRIBA: return DirPlayer == Vector2.UP
		DireccionRequerida.ABAJO: return DirPlayer == Vector2.DOWN
		DireccionRequerida.IZQUIERDA: return DirPlayer == Vector2.LEFT
		DireccionRequerida.DERECHA: return DirPlayer == Vector2.RIGHT
	return true

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var RectPx: Rect2 = Rect2(Vector2.ZERO, Vector2(Globals.TILE_SIZE, Globals.TILE_SIZE))
	draw_rect(RectPx, Color(0.2, 0.7, 1.0, 0.35))
	draw_rect(RectPx, Color(0.4, 0.85, 1.0, 0.9), false, 1.0)
	var Fuente: Font = ThemeDB.fallback_font
	draw_string_outline(Fuente, Vector2(4, 11), "S", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 2, Color.BLACK)
	draw_string(Fuente, Vector2(4, 11), "S", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
