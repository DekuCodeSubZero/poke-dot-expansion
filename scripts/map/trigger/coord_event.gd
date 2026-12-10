@tool
class_name CoordEvent
extends Node2D

@export var variable: VarsID.ID = VarsID.ID.VAR_NONE
@export var valor: int = 0
@export var eventscript: GDScript

@export_group("Área y Altura")
@export var tamanoCasillas: Vector2i = Vector2i(1, 1):
	set(v):
		tamanoCasillas = Vector2i(maxi(v.x, 1), maxi(v.y, 1))
		queue_redraw()
@export_range(0, 14) var elevation: int = 0:
	set(v):
		elevation = v
		queue_redraw()

func _ready() -> void:
	if Engine.is_editor_hint():
		queue_redraw()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		var Alineada: Vector2 = position.snapped(Vector2(Globals.TILE_SIZE, Globals.TILE_SIZE))
		if not position.is_equal_approx(Alineada):
			position = Alineada
			queue_redraw()

func ObtenerRectCasillas() -> Rect2i:
	var Origen: Vector2i = Vector2i((position / float(Globals.TILE_SIZE)).floor())
	return Rect2i(Origen, tamanoCasillas)

func CoincideConJugador(jugador: Player) -> bool:
	if eventscript == null or variable == VarsID.ID.VAR_NONE:
		return false
	if jugador == null or jugador.movementController == null:
		return false
	if not ObtenerRectCasillas().has_point(jugador.movementController.CasillaActual):
		return false
	if elevation > 0 and jugador.NvPiso != elevation:
		return false
	return VarsManager.GetVar(variable) == valor

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var RectPx := Rect2(Vector2.ZERO, Vector2(tamanoCasillas) * Globals.TILE_SIZE)
	var ColorBase: Color = Color(1.0, 0.55, 0.1, 0.4) if elevation > CollisionController.UMBRAL_PUENTE else Color(0.2, 0.9, 0.4, 0.35)
	draw_rect(RectPx, ColorBase)
	draw_rect(RectPx, ColorBase.lightened(0.4), false, 1.0)
	var Fuente: Font = ThemeDB.fallback_font
	var Etiqueta: String = "T" if elevation == 0 else "T:%d" % elevation
	draw_string_outline(Fuente, Vector2(2, 10), Etiqueta, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, Color.BLACK)
	draw_string(Fuente, Vector2(2, 10), Etiqueta, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
