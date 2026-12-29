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
	_DetenerTween()
	_Rect.color = Color(ColorFade.r, ColorFade.g, ColorFade.b, _Rect.color.a)
	_Rect.visible = true
	_Oscurecido = true
	if Duracion <= 0.0:
		_Rect.color.a = 1.0
		return
	var Propio: Tween = create_tween()
	_Tween = Propio
	Propio.tween_property(_Rect, "color:a", 1.0, Duracion)
	await _Esperar(Propio)

func FadeIn(Duracion: float = DURACION_DEFECTO) -> void:
	_DetenerTween()
	if Duracion <= 0.0:
		_Rect.color.a = 0.0
		_Rect.visible = false
		_Oscurecido = false
		return
	var Propio: Tween = create_tween()
	_Tween = Propio
	Propio.tween_property(_Rect, "color:a", 0.0, Duracion)
	await _Esperar(Propio)
	# Si otro fundido tomó el control mientras esperábamos, no se toca su estado.
	if _Tween != Propio:
		return
	_Rect.visible = false
	_Oscurecido = false

## Espera a que el tween termine O sea cancelado. Esperar su señal finished no sirve: un tween
## cancelado con kill() nunca la emite y quien lo esperaba se quedaría colgado para siempre.
func _Esperar(Fundido: Tween) -> void:
	while Fundido.is_valid() and Fundido.is_running():
		await get_tree().process_frame

func _DetenerTween() -> void:
	if _Tween != null and _Tween.is_valid():
		_Tween.kill()

func Transicion(Accion: Callable, Duracion: float = DURACION_DEFECTO, ColorFade: Color = Color.BLACK) -> void:
	await FadeOut(Duracion, ColorFade)
	if Accion.is_valid():
		await Accion.call()
	await  FadeIn(Duracion)

func CambiarEscena(RutaEscena: String, Duracion: float = DURACION_DEFECTO, ColorFade: Color = Color.BLACK) -> void:
	await Transicion(func() -> void: get_tree().change_scene_to_file(RutaEscena), Duracion, ColorFade)

func EstaOscurecido() -> bool:
	return _Oscurecido
