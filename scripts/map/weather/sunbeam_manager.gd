extends CanvasLayer
## Autoload. Dibuja el resplandor solar de forma persistente: no muere con el mapa, así que
## al cambiar de mapa se funde hacia dentro o hacia fuera en vez de cortarse.

const LAYER_INDEX: int = 20 ## Debajo de MapPopup (50) y WeatherRenderer (90)
const DURACION_FUNDIDO: float = 1.5
const RESPIRO_MIN: float = 0.75
const RESPIRO_MAX: float = 1.0
const ALFA_BASE: float = 0.94

var _Resplandor: TextureRect
var _Presencia: float = 0.0 ## 0 = apagado, 1 = encendido (lo anima el fundido)
var _Respiro: float = 1.0 ## Pulso lento del brillo
var _Objetivo: bool = false
var _TweenFundido: Tween
var _TweenRespiro: Tween

func _ready() -> void:
	layer = LAYER_INDEX
	var MaterialSuma: CanvasItemMaterial = CanvasItemMaterial.new()
	MaterialSuma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_Resplandor = TextureRect.new()
	_Resplandor.name = "SunGlow"
	_Resplandor.material = MaterialSuma
	_Resplandor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_Resplandor.set_anchors_preset(Control.PRESET_FULL_RECT)
	_Resplandor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_Resplandor.texture = _GenerarDegradadoEsquina()
	add_child(_Resplandor)
	_AplicarAlfa()
	_TweenRespiro = create_tween().set_loops()
	_TweenRespiro.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_TweenRespiro.tween_method(_SetRespiro, RESPIRO_MAX, RESPIRO_MIN, 4.0)
	_TweenRespiro.tween_method(_SetRespiro, RESPIRO_MIN, RESPIRO_MAX, 4.0)

## Lo llama MapSunbeamController al cargar cada mapa. Si el estado no cambia no hace nada,
## así pasar entre dos mapas con sol no reinicia el resplandor.
func EstablecerActivo(Activo: bool, Instantaneo: bool = false) -> void:
	if Activo == _Objetivo and not Instantaneo:
		return
	_Objetivo = Activo
	if _TweenFundido != null:
		_TweenFundido.kill()
	var Destino: float = 1.0 if Activo else 0.0
	if Instantaneo:
		_SetPresencia(Destino)
		return
	# La duración es proporcional a lo que falta, para que un cambio a medias no se sienta lento.
	var Duracion: float = maxf(DURACION_FUNDIDO * absf(Destino - _Presencia), 0.01)
	_TweenFundido = create_tween()
	_TweenFundido.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_TweenFundido.tween_method(_SetPresencia, _Presencia, Destino, Duracion)

func _SetPresencia(Valor: float) -> void:
	_Presencia = Valor
	_AplicarAlfa()

func _SetRespiro(Valor: float) -> void:
	_Respiro = Valor
	_AplicarAlfa()

func _AplicarAlfa() -> void:
	if _Resplandor == null:
		return
	_Resplandor.modulate.a = _Presencia * _Respiro * ALFA_BASE / RESPIRO_MAX
	_Resplandor.visible = _Presencia > 0.001

func _GenerarDegradadoEsquina() -> GradientTexture2D:
	var Grad: Gradient = Gradient.new()
	Grad.offsets = PackedFloat32Array([0.0, 0.36, 0.76, 1.0])
	Grad.colors = PackedColorArray([
		Color(1.0, 0.90, 0.51, 0.65), # Punto medio exacto en la esquina
		Color(1.0, 0.83, 0.38, 0.32), # Punto medio exacto a media pantalla
		Color(1.0, 0.76, 0.28, 0.09), # Transición suave
		Color(1.0, 0.76, 0.28, 0.0)   # Transparente en la esquina opuesta
	])
	var Tex := GradientTexture2D.new()
	Tex.gradient = Grad
	Tex.width = 480
	Tex.height = 320
	Tex.fill = GradientTexture2D.FILL_RADIAL
	Tex.fill_from = Vector2(0.0, 0.0)
	Tex.fill_to = Vector2(1.0, 1.0)
	return Tex
