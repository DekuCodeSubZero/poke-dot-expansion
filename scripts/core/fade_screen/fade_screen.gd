extends CanvasLayer

const LAYER_INDEX: int = 110
const DURACION_DEFECTO: float = 0.268

var _Rect: ColorRect
var _Tween: Tween
var _Oscurecido: bool = false

func _ready() -> void:
	layer = LAYER_INDEX
	process_mode = Node.PROCESS_MODE_ALWAYS
	_Rect = ColorRect.new()
	_Rect.name = "FadeRect"
	_Rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_Rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_Rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_Rect.visible = false
	add_child(_Rect)

func FadeOut(Duracion: float = DURACION_DEFECTO, ColorFade: Color = Color.BLACK) -> void:
	if _Tween != null:
		_Tween.kill()
	_Rect.color = Color(ColorFade.r, ColorFade.g, ColorFade.b, _Rect.color.a)
	_Rect.visible = true
	_Oscurecido = true
	if Duracion <= 0.0:
		_Rect.color.a = 1.0
		return
	_Tween = create_tween()
	_Tween.tween_property(_Rect, "color:a", 1.0, Duracion)
	await  _Tween.finished

func FadeIn(Duracion: float = DURACION_DEFECTO) -> void:
	if _Tween != null:
		_Tween.kill()
	if Duracion <= 0.0:
		_Rect.color.a = 0.0
		_Rect.visible = false
		_Oscurecido = false
		return
	_Tween = create_tween()
	_Tween.tween_property(_Rect, "color:a", 0.0, Duracion)
	await _Tween.finished
	_Rect.visible = false
	_Oscurecido = false

func Transicion(Accion: Callable, Duracion: float = DURACION_DEFECTO, ColorFade: Color = Color.BLACK) -> void:
	await FadeOut(Duracion, ColorFade)
	if Accion.is_valid():
		await Accion.call()
	await  FadeIn(Duracion)

func EstaOscurecido() -> bool:
	return _Oscurecido
