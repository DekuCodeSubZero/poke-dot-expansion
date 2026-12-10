extends CanvasLayer
## Autoload. Gestiona el ciclo visual Día/Tarde/Noche según el reloj del dispositivo:
## tinte ambiental (CanvasModulate) + resplandor solar/lunar en esquina, optimizado para móvil.

enum Franja { MANANA, DIA, TARDE, NOCHE }

const LAYER_INDEX: int = 20 ## Debajo de MapPopup (50) y WeatherRenderer (90)
const DURACION_FUNDIDO: float = 1.5
const RESPIRO_MIN: float = 0.75
const RESPIRO_MAX: float = 1.0
const ALFA_BASE: float = 0.94

var _TinteAmbiental: CanvasModulate
var _Resplandor: TextureRect
var _TimerReloj: Timer

var _FranjaActual: Franja = Franja.DIA
var _Presencia: float = 0.0
var _Respiro: float = 1.0
var _Objetivo: bool = false
var _ColorResplandor: Color = Color(1.0, 0.90, 0.51)
var _TweenFundido: Tween
var _TweenRespiro: Tween
var _TweenTinte: Tween
var _RespiroActivo: bool = true
var _PrimeraConfiguracion: bool = true

func _ready() -> void:
	layer = LAYER_INDEX

	# 1. Tinte ambiental en el mundo (no afecta a CanvasLayers superiores como MapPopup)
	_TinteAmbiental = CanvasModulate.new()
	_TinteAmbiental.name = "AmbientCycleTone"
	_TinteAmbiental.color = Color.WHITE
	get_tree().root.call_deferred("add_child", _TinteAmbiental)

	# 2. Resplandor en esquina (una única textura neutra en RAM, teñida por modulate)
	var MaterialSuma: CanvasItemMaterial = CanvasItemMaterial.new()
	MaterialSuma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_Resplandor = TextureRect.new()
	_Resplandor.name = "SunGlow"
	_Resplandor.material = MaterialSuma
	_Resplandor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_Resplandor.set_anchors_preset(Control.PRESET_FULL_RECT)
	_Resplandor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_Resplandor.texture = _GenerarDegradadoNeutro()
	add_child(_Resplandor)

	# 3. Revisión cada 60s (costo prácticamente 0 en CPU/batería)
	_TimerReloj = Timer.new()
	_TimerReloj.wait_time = 60.0
	_TimerReloj.timeout.connect(_ActualizarPorHora)
	_TimerReloj.autostart = true
	add_child(_TimerReloj)

	_ActualizarPorHora(true)
	_AplicarAlfa()

	_TweenRespiro = create_tween().set_loops()
	_TweenRespiro.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_TweenRespiro.tween_method(_SetRespiro, RESPIRO_MAX, RESPIRO_MIN, 4.0)
	_TweenRespiro.tween_method(_SetRespiro, RESPIRO_MIN, RESPIRO_MAX, 4.0)
	_ActualizarRespiro()

func ObtenerFranjaActual() -> Franja:
	var Hora: int = Time.get_time_dict_from_system().hour
	if Hora >= 6 and Hora < 12:
		return Franja.MANANA
	elif Hora >= 12 and Hora < 17:
		return Franja.DIA
	elif Hora >= 17 and Hora < 20:
		return Franja.TARDE
	return Franja.NOCHE

func _ActualizarPorHora(Instantaneo: bool = false) -> void:
	var NuevaFranja: Franja = ObtenerFranjaActual()
	if NuevaFranja == _FranjaActual and not Instantaneo:
		return
	_FranjaActual = NuevaFranja
	_AplicarVisualFranja(Instantaneo)

func _AplicarVisualFranja(Instantaneo: bool) -> void:
	var ColorAmbiente: Color = Color.WHITE
	match _FranjaActual:
		Franja.MANANA:
			# Fresco y limpio, ligeramente rosado/dorado de amanecer
			ColorAmbiente = Color(1.0, 0.97, 0.95)
			_ColorResplandor = Color(1.0, 0.94, 0.76)
		Franja.DIA:
			# Colores 100% puros del tileset + el brillo solar dorado que ya te gustó
			ColorAmbiente = Color.WHITE
			_ColorResplandor = Color(1.0, 0.90, 0.51)
		Franja.TARDE:
			# Melocotón suave que calienta sin volver marrón el pasto
			ColorAmbiente = Color(1.0, 0.86, 0.72)
			_ColorResplandor = Color(1.0, 0.68, 0.36)
		Franja.NOCHE:
			# Azul cobalto luminoso estilo Pokémon DS (nítido, nunca grisáceo)
			ColorAmbiente = Color(0.62, 0.68, 0.95)
			_ColorResplandor = Color(0.55, 0.80, 1.0)
	if not _Objetivo:
		ColorAmbiente = Color.WHITE
	_AplicarAlfa()
	if _TinteAmbiental != null:
		# Un solo tween de tinte a la vez: si llega otro cambio, el anterior se cancela.
		if _TweenTinte != null:
			_TweenTinte.kill()
		if Instantaneo:
			_TinteAmbiental.color = ColorAmbiente
		else:
			_TweenTinte = create_tween()
			_TweenTinte.tween_property(_TinteAmbiental, "color", ColorAmbiente, DURACION_FUNDIDO)

func EstablecerActivo(Activo: bool, Instantaneo: bool = false) -> void:
	# La primera vez (al arrancar el juego) no hay nada que fundir: se muestra de una vez.
	if _PrimeraConfiguracion:
		_PrimeraConfiguracion = false
		Instantaneo = true
	_ActualizarPorHora(Instantaneo)
	if Activo == _Objetivo and not Instantaneo:
		return
	_Objetivo = Activo
	_AplicarVisualFranja(Instantaneo)

	if _TweenFundido != null:
		_TweenFundido.kill()
	var Destino: float = 1.0 if Activo else 0.0
	if Instantaneo:
		_SetPresencia(Destino)
		return
	var Duracion: float = maxf(DURACION_FUNDIDO * absf(Destino - _Presencia), 0.01)
	_TweenFundido = create_tween()
	_TweenFundido.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_TweenFundido.tween_method(_SetPresencia, _Presencia, Destino, Duracion)

func _SetPresencia(Valor: float) -> void:
	_Presencia = Valor
	_AplicarAlfa()
	_ActualizarRespiro()

## El "respiro" del resplandor no se anima mientras el rayo está invisible (ahorra batería).
func _ActualizarRespiro() -> void:
	if _TweenRespiro == null:
		return
	var Debe: bool = _Presencia > 0.001
	if Debe == _RespiroActivo:
		return
	_RespiroActivo = Debe
	if Debe:
		_TweenRespiro.play()
	else:
		_TweenRespiro.pause()

func _SetRespiro(Valor: float) -> void:
	_Respiro = Valor
	_AplicarAlfa()

func _AplicarAlfa() -> void:
	if _Resplandor == null:
		return
	var Alfa: float = _Presencia * _Respiro * ALFA_BASE / RESPIRO_MAX
	if _FranjaActual == Franja.NOCHE:
		Alfa *= 0.88
	_Resplandor.modulate = Color(_ColorResplandor.r, _ColorResplandor.g, _ColorResplandor.b, Alfa)
	_Resplandor.visible = _Presencia > 0.001

## Una sola textura blanca en RAM (reutilizada en todas las horas mediante modulate)
func _GenerarDegradadoNeutro() -> GradientTexture2D:
	var Grad := Gradient.new()
	Grad.offsets = PackedFloat32Array([0.0, 0.36, 0.76, 1.0])
	Grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.65),
		Color(1.0, 1.0, 1.0, 0.32),
		Color(1.0, 1.0, 1.0, 0.09),
		Color(1.0, 1.0, 1.0, 0.0)
	])
	var Tex := GradientTexture2D.new()
	Tex.gradient = Grad
	Tex.width = 240 # Mitad de resolución: ocupa 4x menos RAM y con filtro lineal se ve idéntico
	Tex.height = 160
	Tex.fill = GradientTexture2D.FILL_RADIAL
	Tex.fill_from = Vector2(0.0, 0.0)
	Tex.fill_to = Vector2(1.0, 1.0)
	return Tex
