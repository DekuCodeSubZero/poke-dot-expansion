extends Node2D

var ListaNubes: Array[Texture2D] = [preload("res://graphics/weather/clouds.png")]

var RegionesNubes: Array[Rect2] = [
	Rect2(32, 64, 128, 128),
	Rect2(352, 192, 128, 128),
	Rect2(192, 352, 128, 128),
]

@export var VelocidadMin: float = 1.5
@export var VelocidadMax: float = 4.0
@export var TiempoCreacion: float = 1.8
@export var ColorBaseNubes: Color = Color(1, 1, 1, 0.27)
@export var MaximoNubesActivas: int = 20
@export var NubesIniciales: int = 8
## Hueco mínimo entre nubes (basta con cumplirlo en X o en Y).
@export var SeparacionMinimaX: float = 60.0
@export var SeparacionMinimaY: float = 40.0
## Una nube solo nace/se reubica a más de esta distancia de la vista.
@export var MargenVisible: float = 32.0
## Hasta dónde se extiende el "cielo" activo alrededor de la vista.
@export var MargenActiva: float = 300.0
@export var DuracionTransicion: float = 0.8

var _DeseaNubes: bool = true
var Intensidad: float = 1.0
var _FadeTween: Tween
var TemporizadorNubes: Timer
var CamaraActual: Camera2D

var _Contenedor: Node2D
var _InicialesCreadas: bool = false
var _AcumConvoy: float = 0.0
var _FramesGracia: int = 0

func _ready() -> void:
	randomize()
	z_index = 50
	z_as_relative = false
	modulate.a = Intensidad
	_Contenedor = Node2D.new()
	_Contenedor.name = "Nubes"
	add_child(_Contenedor)
	TemporizadorNubes = Timer.new()
	TemporizadorNubes.wait_time = TiempoCreacion
	TemporizadorNubes.timeout.connect(CrearNube)
	TemporizadorNubes.autostart = true
	add_child(TemporizadorNubes)

func EstablecerExterior(EsExterior: bool) -> void:
	## API para controlar nubes según indoor/outdoor del mapa.
	if EsExterior == _DeseaNubes:
		return
	_DeseaNubes = EsExterior
	if _DeseaNubes:
		Activar()
	else:
		Desactivar()

## Rectángulo que ve la cámara, en coordenadas de MUNDO.
func _RectMundo() -> Rect2:
	if CamaraActual == null or not is_instance_valid(CamaraActual):
		CamaraActual = get_viewport().get_camera_2d()
	if CamaraActual == null:
		return Rect2()
	var Tam: Vector2 = get_viewport().get_visible_rect().size / CamaraActual.zoom
	var Centro: Vector2 = CamaraActual.get_screen_center_position()
	return Rect2(Centro - Tam * 0.5, Tam)

func _TamNube(Nube: Sprite2D) -> Vector2:
	if Nube.region_enabled:
		return Nube.region_rect.size * Nube.scale
	if Nube.texture:
		return Nube.texture.get_size() * Nube.scale
	return Vector2.ZERO

## Caja real de la nube (el sprite usa centered = false: position = esquina).
func _Caja(Nube: Sprite2D) -> Rect2:
	return Rect2(Nube.position, _TamNube(Nube))

## ¿La caja queda más cerca de otra nube que la separación mínima?
func _HayChoque(Caja: Rect2, Ignorar: Sprite2D = null) -> bool:
	var Sep := Vector2(SeparacionMinimaX, SeparacionMinimaY)
	var CajaExt := Rect2(Caja.position - Sep, Caja.size + Sep * 2.0)
	for Hijo: Node in _Contenedor.get_children():
		var Otra: Sprite2D = Hijo as Sprite2D
		if Otra == null or Otra == Ignorar:
			continue
		if CajaExt.intersects(_Caja(Otra)):
			return true
	return false

## Busca un sitio libre dentro del anillo activo y FUERA de la vista. Devuelve Vector2 o null.
func _BuscarPosicion(Tam: Vector2, Rect: Rect2, Ignorar: Sprite2D = null) -> Variant:
	var Campo: Rect2 = Rect.grow(MargenActiva)
	var Prohibido: Rect2 = Rect.grow(MargenVisible)
	var Libre: Vector2 = Campo.size - Tam
	if Libre.x <= 0.0 or Libre.y <= 0.0:
		return null
	for _i in 30:
		var Pos: Vector2 = Campo.position + Vector2(randf() * Libre.x, randf() * Libre.y)
		var Caja := Rect2(Pos, Tam)
		if Prohibido.intersects(Caja):
			continue
		if _HayChoque(Caja, Ignorar):
			continue
		return Pos
	return null

func CrearNube() -> bool:
	if not _DeseaNubes or ListaNubes.is_empty():
		return false
	if _Contenedor.get_child_count() >= MaximoNubesActivas:
		return false
	var Rect: Rect2 = _RectMundo()
	if Rect.size == Vector2.ZERO:
		return false
	var Nube := Sprite2D.new()
	Nube.texture = ListaNubes[randi() % ListaNubes.size()]
	Nube.centered = false
	if not RegionesNubes.is_empty():
		Nube.region_enabled = true
		Nube.region_rect = RegionesNubes[randi() % RegionesNubes.size()]
	var Escala: float = randf_range(0.6, 1.0)
	Nube.scale = Vector2.ONE * Escala
	var Brillo: float = randf_range(0.9, 1.05)
	var Alpha: float = ColorBaseNubes.a * randf_range(0.7, 1.0)
	Nube.modulate = Color(
		ColorBaseNubes.r * Brillo,
		ColorBaseNubes.g * Brillo,
		ColorBaseNubes.b * Brillo,
		Alpha
	)
	var Pos: Variant = _BuscarPosicion(_TamNube(Nube), Rect)
	if not (Pos is Vector2):
		Nube.free()
		return false
	Nube.position = Pos
	Nube.set_meta("velocidad", -randf_range(VelocidadMin, VelocidadMax))
	_Contenedor.add_child(Nube)
	return true

func CrearNubesIniciales() -> void:
	for _i in NubesIniciales:
		CrearNube()

## Mueve una nube a otro sitio libre del anillo (no se borra ni se vuelve a instanciar).
func _Reubicar(Nube: Sprite2D, Rect: Rect2) -> void:
	var Pos: Variant = _BuscarPosicion(_TamNube(Nube), Rect, Nube)
	if Pos is Vector2:
		Nube.position = Pos
		Nube.set_meta("velocidad", -randf_range(VelocidadMin, VelocidadMax))

func _process(delta: float) -> void:
	var Rect: Rect2 = _RectMundo()
	if Rect.size == Vector2.ZERO:
		return
	# Primer relleno: una sola vez, cuando ya hay cámara (siempre fuera de la vista).
	if not _InicialesCreadas and _DeseaNubes:
		_InicialesCreadas = true
		CrearNubesIniciales()
	if _FramesGracia > 0:
		_FramesGracia -= 1
		for Hijo: Node in _Contenedor.get_children():
			var N: Sprite2D = Hijo as Sprite2D
			if N != null:
				N.position.x += float(N.get_meta("velocidad", -2.5)) * delta
		return
	var Campo: Rect2 = Rect.grow(MargenActiva)
	var IntentoReubicar: bool = false
	for Hijo: Node in _Contenedor.get_children():
		var Nube: Sprite2D = Hijo as Sprite2D
		if Nube == null:
			continue
		Nube.position.x += float(Nube.get_meta("velocidad", -2.5)) * delta
		# Salió del anillo (el jugador se alejó o hubo warp): reubicar.
		# En interiores no se toca nada: al salir las nubes siguen donde estaban.
		if _DeseaNubes and not IntentoReubicar and not Campo.intersects(_Caja(Nube)):
			IntentoReubicar = true
			_Reubicar(Nube, Rect)
	_AcumConvoy += delta
	if _AcumConvoy >= 0.25:
		_AcumConvoy = 0.0
		_EvitarAlcance()

## Todas van hacia la izquierda con velocidades distintas: una rápida podría alcanzar
## a una lenta y juntarse. Si la de atrás se acerca demasiado, iguala la velocidad
## de la de adelante y la separación se mantiene.
func _EvitarAlcance() -> void:
	var Nubes: Array[Sprite2D] = []
	for Hijo: Node in _Contenedor.get_children():
		if Hijo is Sprite2D:
			Nubes.append(Hijo as Sprite2D)
	var Sep := Vector2(SeparacionMinimaX, SeparacionMinimaY)
	for i in Nubes.size():
		for j in range(i + 1, Nubes.size()):
			var A: Sprite2D = Nubes[i]
			var B: Sprite2D = Nubes[j]
			var CA: Rect2 = _Caja(A)
			var Ext := Rect2(CA.position - Sep, CA.size + Sep * 2.0)
			if not Ext.intersects(_Caja(B)):
				continue
			var Delante: Sprite2D = A if A.position.x < B.position.x else B
			var Detras: Sprite2D = B if Delante == A else A
			var VDel: float = float(Delante.get_meta("velocidad", -2.5))
			var VDet: float = float(Detras.get_meta("velocidad", -2.5))
			if VDet < VDel:  # la de atrás es más rápida (más negativa)
				Detras.set_meta("velocidad", VDel)

func Activar() -> void:
	if TemporizadorNubes:
		TemporizadorNubes.paused = false
	_FadeA(1.0)

func Desactivar() -> void:
	if TemporizadorNubes:
		TemporizadorNubes.paused = true
	# No borra nubes: solo fade (como en el original)
	_FadeA(0.0)

func _FadeA(Objetivo: float) -> void:
	if _FadeTween:
		_FadeTween.kill()
	_FadeTween = create_tween()
	_FadeTween.tween_method(_SetIntensidadVisual, Intensidad, Objetivo, DuracionTransicion)

func _SetIntensidadVisual(V: float) -> void:
	Intensidad = V
	modulate.a = Intensidad

func DesplazarMundo(Delta: Vector2) -> void:
	if _Contenedor == null or Delta == Vector2.ZERO:
		return
	for Hijo: Node in _Contenedor.get_children():
		var Nube: Sprite2D = Hijo as Sprite2D
		if Nube != null:
			Nube.position += Delta
	_FramesGracia = 3
