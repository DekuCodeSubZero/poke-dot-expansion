extends CanvasLayer

const MAX_PARTICULAS: int = 60
const LAYER_INDEX: int = 90
const MAX_PUEDE_PASAR: float = 48.0
const DURACION_FUNDIDO: float = 0.8

var _TonoRect: ColorRect
var _ParticulaRaiz: Node2D
var _TileRaiz: Node2D

var _Particulas: Array[Sprite2D] = []
var _TiempoVida: Array[float] = []
var _Tiles: Array[Sprite2D] = []

var _DatoActivo: WeatherData
var _MaxActivo: int = 0
var _TileX: float = 0.0
var _TileY: float = 0.0
var _TileAncho: int = 0
var _TileAlto: int = 0

var _TiempoHastaFlash: float = 0.0
var _TonoBaseAlfa: float = 0.0
var _ViewportSize: Vector2 = Vector2(480.0, 320.0)

var _Camara: Camera2D
var _PuedePrevisualizar: Vector2 = Vector2.ZERO
var _PuedePrevisualizarValido: bool = false

var _Fundido: float = 1.0
var _TweenFundido: Tween
var _EnTransicion: bool = false
## Intensidad del clima que se está MOSTRANDO. Durante un fundido puede ser distinta a la del
## WeatherManager (que ya tiene la del clima de destino), por eso no se lee de ahí.
var _IntensidadActiva: int = 0
var _FlashTween: Tween

func _ready() -> void:
	layer = LAYER_INDEX
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ViewportSize = get_viewport().get_visible_rect().size
	_TonoRect = ColorRect.new()
	_TonoRect.name = "WeatherTone"
	_TonoRect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_TonoRect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_TonoRect.color = Color(0.0, 0.0, 0.0, 0.0)
	add_child(_TonoRect)
	_ParticulaRaiz = Node2D.new()
	_ParticulaRaiz.name = "Particles"
	add_child(_ParticulaRaiz)
	_TileRaiz = Node2D.new()
	_TileRaiz.name = "Tiles"
	add_child(_TileRaiz)
	AsegurarPiscinaParticulas()
	WeatherManager.WeatherCambio.connect(CambioEnWeather)
	WeatherManager.WeatherIntensidad.connect(CambioEnIntensidad)
	AplicarWeather(WeatherManager.ObtenerCurrentID(), WeatherManager.ObtenerCurrentIntensidad())

func _process(delta: float) -> void:
	if _DatoActivo == null or _DatoActivo.Id == WeatherID.ID.NONE:
		_PuedePrevisualizarValido = false
		return
	var PuedeDelta: Vector2 = ConsumirDeltaCamara()
	_ActualizarParticulas(delta, PuedeDelta)
	_ActualizarTiles(delta, PuedeDelta)
	_ActualizarRayos(delta)

func CambioEnWeather(_ViejoID: WeatherID.ID, _NuevoID: WeatherID.ID) -> void:
	if _TweenFundido != null:
		_TweenFundido.kill()
	if not WeatherManager.EsTransicion():
		_EnTransicion = false
		_AplicarClimaActual()
		_AplicarFundido(1.0)
		return
	_EnTransicion = true
	_TweenFundido = create_tween()
	var HayClimaVisible: bool = _DatoActivo != null and _DatoActivo.Id != WeatherID.ID.NONE
	if HayClimaVisible:
		# Primero se apaga el clima viejo...
		var Duracion: float = maxf(DURACION_FUNDIDO * _Fundido, 0.01)
		_TweenFundido.tween_method(_AplicarFundido, _Fundido, 0.0, Duracion)
		_TweenFundido.tween_callback(_AplicarClimaActual)
	else:
		_AplicarClimaActual()
		_AplicarFundido(0.0)
	# ...y luego aparece el nuevo.
	_TweenFundido.tween_method(_AplicarFundido, 0.0, 1.0, DURACION_FUNDIDO)
	_TweenFundido.tween_callback(_FinTransicion)

func CambioEnIntensidad(_ViejoValor: int, NuevoValor: int) -> void:
	# Durante un fundido el clima nuevo se aplica con la intensidad vigente al terminar.
	if _EnTransicion:
		return
	_IntensidadActiva = NuevoValor
	_MaxActivo = IntensidadAlMaximo(NuevoValor, _DatoActivo)
	TonoConfiguracion()
	_RefrescarVisibilidadParticulas()

func AplicarWeather(ID: WeatherID.ID, Intensidad: int) -> void:
	_PuedePrevisualizarValido = false
	# Un destello a medias terminaría dejando el tono del clima anterior.
	if _FlashTween != null:
		_FlashTween.kill()
	_IntensidadActiva = Intensidad
	_DatoActivo = WeatherCatalog.ObtenerDatos(ID)
	_MaxActivo = IntensidadAlMaximo(Intensidad, _DatoActivo)
	_TileX = 0.0
	_TileY = 0.0
	_TiempoHastaFlash = 0.0
	TonoConfiguracion()
	ParticulasConfiguracion()
	_TilesConfiguracion()

func IntensidadAlMaximo(Intensidad: int, Dato: WeatherData) -> int:
	if Dato == null or Dato.Id == WeatherID.ID.NONE:
		return 0
	if Dato.MaxParticulas <= 0:
		return 0
	@warning_ignore("integer_division")
	return clampi(int((Intensidad + 1) * MAX_PARTICULAS / 10), 0, MAX_PARTICULAS)

func TonoConfiguracion() -> void:
	if _DatoActivo == null or _DatoActivo.Id == WeatherID.ID.NONE:
		_TonoRect.color = Color(0.0, 0.0, 0.0, 0.0)
		_TonoBaseAlfa = 0.0
		return
	var Tono: Color = _DatoActivo.Tono
	var Fuerza: float = float(_IntensidadActiva) / 9.0
	_TonoBaseAlfa = clampf(absf(Tono.a) * Fuerza, 0.0, 0.55)
	var r: float = clampf(0.5 + Tono.r * 0.5, 0.0, 1.0)
	var g: float = clampf(0.5 + Tono.g * 0.5, 0.0, 1.0)
	var b: float = clampf(0.5 + Tono.b * 0.5, 0.0, 1.0)
	_TonoRect.color = Color(r, g, b, _TonoBaseAlfa)

func ConsumirDeltaCamara() -> Vector2:
	if _Camara == null or not is_instance_valid(_Camara):
		_Camara = get_viewport().get_camera_2d()
	if _Camara == null:
		_PuedePrevisualizarValido = false
		return Vector2.ZERO
	var Centro: Vector2 = _Camara.get_screen_center_position()
	var Mov: Vector2 = Vector2.ZERO
	if _PuedePrevisualizarValido:
		Mov = (Centro - _PuedePrevisualizar) * _Camara.zoom
		if Mov.length() > MAX_PUEDE_PASAR:
			Mov = Vector2.ZERO
	_PuedePrevisualizar = Centro
	_PuedePrevisualizarValido = true
	return Mov

func LimiteDerecho(TileAncho: float) -> float:
	var Ancho: float = _ViewportSize.x
	var Alto: float = _ViewportSize.y
	var ParticulaDelta: Vector2 = _DatoActivo.ParticulaDelta
	var Gradiente: float = 0.0
	if absf(ParticulaDelta.y) > 0.001:
		Gradiente = ParticulaDelta.x / ParticulaDelta.y
	if absf(Gradiente) >= 1.0:
		return Ancho * 2.0
	return Ancho + maxf(TileAncho, -Gradiente * Alto)

func _EnvolverX(Sprite: Sprite2D) -> void:
	var TileAncho: float = float(Sprite.texture.get_width())
	var lo: float = -TileAncho
	var Ancho: float = LimiteDerecho(TileAncho) - lo
	if Ancho <= 0.0:
		return
	Sprite.position.x = lo + fposmod(Sprite.position.x - lo, Ancho)

func AsegurarPiscinaParticulas() -> void:
	while _Particulas.size() < MAX_PARTICULAS:
		var Sprite: Sprite2D = Sprite2D.new()
		Sprite.visible = false
		Sprite.centered = false
		_ParticulaRaiz.add_child(Sprite)
		_Particulas.append(Sprite)
		_TiempoVida.append(0.0)

func ParticulasConfiguracion() -> void:
	AsegurarPiscinaParticulas()
	for Particulas: int in range(MAX_PARTICULAS):
		_AsignarTexturaParticulas(Particulas)
		if Particulas < _MaxActivo and _TieneParticulas():
			_ResetearParticulas(Particulas)
		else:
			_Particulas[Particulas].visible = false
			_TiempoVida[Particulas] = 0.0

func _TieneParticulas() -> bool:
	return _DatoActivo != null and not _DatoActivo.ParticulaTexturas.is_empty()

func _EsRainCategory() -> bool:
	return _DatoActivo != null and _DatoActivo.category == WeatherData.Category.RAIN

func _EsSalpicarIndex(index: int) -> bool:
	return _EsRainCategory() and index % 2 == 1 and _DatoActivo.ParticulaTexturas.size() >= 2

func _RefrescarVisibilidadParticulas() -> void:
	for Particulas: int in range(MAX_PARTICULAS):
		if Particulas < _MaxActivo and _TieneParticulas():
			if not _Particulas[Particulas].visible:
				_ResetearParticulas(Particulas)
		else:
			_Particulas[Particulas].visible = false
			_TiempoVida[Particulas] = 0.0

func _AsignarTexturaParticulas(index: int) -> void:
	var Sprite: Sprite2D = _Particulas[index]
	if not _TieneParticulas():
		Sprite.texture = null
		return
	var Texturas: Array[Texture2D] = _DatoActivo.ParticulaTexturas
	if _EsSalpicarIndex(index):
		Sprite.texture = Texturas[Texturas.size() - 1]
	elif _EsRainCategory() and Texturas.size() >= 2:
		var ConteoGotas: int = Texturas.size() - 1
		Sprite.texture = Texturas[index % ConteoGotas]
	else:
		Sprite.texture = Texturas[index % Texturas.size()]

func _ResetearParticulas(index: int) -> void:
	var Sprite: Sprite2D = _Particulas[index]
	if Sprite.texture == null or index >= _MaxActivo:
		Sprite.visible = false
		_TiempoVida[index] = 0.0
		return
	Sprite.visible = true
	Sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
	var TileAncho: float = float(Sprite.texture.get_width())
	var TileAlto: float = float(Sprite.texture.get_height())
	var Ancho: float = _ViewportSize.x
	var Alto: float = _ViewportSize.y
	if _EsSalpicarIndex(index):
		Sprite.position = Vector2(
			randf_range(-TileAncho, Ancho + TileAncho),
			randf_range(-TileAlto, Alto + TileAlto)
		)
		_TiempoVida[index] = randf_range(0.3, 0.5)
		return
	var ParticulaDelta: Vector2 = _DatoActivo.ParticulaDelta
	var VelocidadX: float = ParticulaDelta.x
	var VelocidadY: float = ParticulaDelta.y
	var Gradiante: float = 0.0
	if absf(VelocidadY) > 0.001:
		Gradiante = VelocidadX / VelocidadY
	if absf(Gradiante) >= 1.0:
		Sprite.position.x = Ancho + randf() * Ancho
		var Denom: float = Gradiante if absf(Gradiante) > 0.001 else 1.0
		Sprite.position.y = Alto - randf() * (Alto + TileAlto - Ancho / Denom)
		var Distancia: float = Sprite.position.x - Ancho * 0.5 + TileAncho + randf() * Ancho * 1.6
		_TiempoVida[index] = absf(Distancia / VelocidadX) if absf(VelocidadX) > 0.001 else 2.0
	else:
		Sprite.position.x = -TileAncho + randf() * (Ancho + TileAncho - Gradiante * Alto)
		Sprite.position.y = -TileAlto - randf() * Alto
		var DistanciaY: float = -Sprite.position.y + Alto * 0.5 + randf() * Alto * 1.6
		_TiempoVida[index] = absf(DistanciaY / VelocidadY) if absf(VelocidadY) > 0.001 else 2.0

func _ActualizarParticulas(delta: float, PuedeDelta: Vector2) -> void:
	if not _TieneParticulas():
		return
	var ParticulaDelta: Vector2 = _DatoActivo.ParticulaDelta
	var ParticulaOpacidadDelta: float = _DatoActivo.ParticulaOpacidadDelta
	for MaximoActivo: int in range(_MaxActivo):
		var Sprite: Sprite2D = _Particulas[MaximoActivo]
		if not Sprite.visible or Sprite.texture == null:
			continue
		_TiempoVida[MaximoActivo] -= delta
		if _TiempoVida[MaximoActivo] <= 0.0:
			_ResetearParticulas(MaximoActivo)
			continue
		Sprite.position -= PuedeDelta
		_EnvolverX(Sprite)
		if _EsSalpicarIndex(MaximoActivo):
			Sprite.modulate.a = 1.0 if _TiempoVida[MaximoActivo] < 0.2 else 0.0
			continue
		var Distancia: Vector2 = ParticulaDelta * delta
		_MoverParticula(Sprite, MaximoActivo, Distancia, ParticulaOpacidadDelta, delta)
		var TileAncho: float = float(Sprite.texture.get_width())
		var TileAlto: float = float(Sprite.texture.get_height())
		var TopeArriba: float = -(TileAlto + maxf(_ViewportSize.x, _ViewportSize.y) + 16.0)
		if Sprite.modulate.a < 0.25 \
				or Sprite.position.x < -TileAncho \
				or Sprite.position.y > _ViewportSize.y \
				or Sprite.position.y < TopeArriba:
			_ResetearParticulas(MaximoActivo)

func _MoverParticula(Sprite: Sprite2D, Index: int, Distancia: Vector2, ParticulaOpacidadDelta: float, delta: float) -> void:
	Sprite.position += Distancia
	if _DatoActivo.Id == WeatherID.ID.SNOW or _DatoActivo.Id == WeatherID.ID.BLIZZARD:
		Sprite.position.x += Distancia.x * (Sprite.position.y / (_ViewportSize.y * 3.0))
		Sprite.position.x += float([2, 1, 0, -1][randi() % 4]) * Distancia.x / 8.0
		Sprite.position.y += float([2, 1, 1, 0, 0, -1][Index % 6]) * Distancia.y / 10.0
	if ParticulaOpacidadDelta != 0.0:
		Sprite.modulate.a = clampf(Sprite.modulate.a + (ParticulaOpacidadDelta * delta) / 255.0, 0.0, 1.0)

func _TilesConfiguracion() -> void:
	for Tiles: Sprite2D in _Tiles:
		Tiles.queue_free()
	_Tiles.clear()
	_TileAncho = 0
	_TileAlto = 0
	if _DatoActivo == null or _DatoActivo.TileTexturas.is_empty():
		return
	var Textura: Texture2D = _DatoActivo.TileTexturas[0]
	if Textura == null:
		return
	var TileAncho: float = float(Textura.get_width())
	var TileAlto: float = float(Textura.get_height())
	if TileAncho <= 0.0 or TileAlto <= 0.0:
		return
	_TileAncho = int(ceil(_ViewportSize.x / TileAncho)) + 2
	_TileAlto = int(ceil(_ViewportSize.y / TileAlto)) + 2
	var Mostrar: bool = _IntensidadActiva > 0
	for i: int in range(_TileAncho * _TileAlto):
		var Sprite: Sprite2D = Sprite2D.new()
		Sprite.texture = _DatoActivo.TileTexturas[i % _DatoActivo.TileTexturas.size()]
		Sprite.centered = false
		Sprite.modulate.a = 1.0 if Mostrar else 0.0
		_TileRaiz.add_child(Sprite)
		_Tiles.append(Sprite)

func _ActualizarTiles(delta: float, PuedeDelta: Vector2) -> void:
	if _TileAncho <= 0 or _DatoActivo == null or _DatoActivo.TileTexturas.is_empty():
		return
	var Textura: Texture2D = _DatoActivo.TileTexturas[0]
	if Textura == null:
		return
	var TileAncho: float = float(Textura.get_width())
	var TileAlto: float = float(Textura.get_height())
	var TileDelta: Vector2 = _DatoActivo.TileDelta
	_TileX += TileDelta.x * delta - PuedeDelta.x
	_TileY += TileDelta.y * delta - PuedeDelta.y
	while _TileX < -TileAncho:
		_TileX += TileAncho
	while _TileX > 0.0:
		_TileX -= TileAncho
	while _TileY < -TileAlto:
		_TileY += TileAlto
	while _TileY > 0.0:
		_TileY -= TileAlto
	var Mostrar: bool = _IntensidadActiva > 0
	for i: int in range(_Tiles.size()):
		var Columna: int = i % _TileAncho
		@warning_ignore("integer_division")
		var Fila: int = int(i / _TileAncho)
		_Tiles[i].position = Vector2(_TileX + float(Columna) * TileAncho, _TileY + float(Fila) * TileAlto)
		_Tiles[i].modulate.a = 1.0 if Mostrar else 0.0

func _ActualizarRayos(delta: float) -> void:
	if _DatoActivo == null or not _DatoActivo.TieneRayo:
		return
	if _IntensidadActiva <= 0:
		return
	_TiempoHastaFlash -= delta
	if _TiempoHastaFlash > 0.0:
		return
	if _FlashTween != null:
		_FlashTween.kill()
	_FlashTween = create_tween()
	_FlashTween.tween_property(_TonoRect, "color:a", 0.75, 0.05)
	_FlashTween.tween_property(_TonoRect, "color:a", _TonoBaseAlfa, 0.2)
	_TiempoHastaFlash = randf_range(0.5, 6.0)

func _AplicarClimaActual() -> void:
	AplicarWeather(WeatherManager.ObtenerCurrentID(), WeatherManager.ObtenerCurrentIntensidad())

func _FinTransicion() -> void:
	_EnTransicion = false
	# Si la intensidad cambió mientras se fundía (cambios de mapa seguidos), se pone al día ahora.
	var IntensidadVigente: int = WeatherManager.ObtenerCurrentIntensidad()
	if IntensidadVigente != _IntensidadActiva:
		CambioEnIntensidad(_IntensidadActiva, IntensidadVigente)
	WeatherManager.NotificarTransicionFinalizada()

func _AplicarFundido(Valor: float) -> void:
	_Fundido = Valor
	if _TonoRect != null:
		_TonoRect.modulate.a = Valor
	if _ParticulaRaiz != null:
		_ParticulaRaiz.modulate.a = Valor
	if _TileRaiz != null:
		_TileRaiz.modulate.a = Valor
