class_name MapSunbeamController
extends Node

const LAYER_INDEX: int = 20 ## Debajo de MapPopup (50) y WeatherRenderer (90)

var Mapa: GameMap
var _Capa: CanvasLayer
var _Resplandor: TextureRect

func InicializarMapa(NuevoMapa: GameMap) -> void:
	Mapa = NuevoMapa
	if Mapa == null or Engine.is_editor_hint():
		return
	Activar()

func Activar() -> void:
	if Mapa.mapAttributes == null:
		return
	if not Mapa.mapAttributes.showSunbeams or Mapa.mapAttributes.isIndoor:
		return
	_CrearResplandor()

func _CrearResplandor() -> void:
	_Capa = CanvasLayer.new()
	_Capa.name = "SunGlowLayer"
	_Capa.layer = LAYER_INDEX
	Mapa.add_child(_Capa)

	var MaterialSuma := CanvasItemMaterial.new()
	MaterialSuma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_Resplandor = TextureRect.new()
	_Resplandor.name = "SunGlow"
	_Resplandor.material = MaterialSuma
	_Resplandor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_Resplandor.set_anchors_preset(Control.PRESET_FULL_RECT)
	_Resplandor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_Resplandor.texture = _GenerarDegradadoEsquina()
	_Resplandor.modulate = Color(1.0, 1.0, 1.0, 0.85)
	_Capa.add_child(_Resplandor)

	_AnimarResplandor()

func _GenerarDegradadoEsquina() -> GradientTexture2D:
	var Grad := Gradient.new()
	Grad.offsets = PackedFloat32Array([0.0, 0.35, 0.75, 1.0])
	Grad.colors = PackedColorArray([
		Color(1.0, 0.96, 0.78, 0.55), # Blanco amarillento brillante en la esquina
		Color(1.0, 0.92, 0.65, 0.25), # Calidez suave a media pantalla
		Color(1.0, 0.88, 0.55, 0.06), # Casi desvanecido
		Color(1.0, 0.88, 0.55, 0.0)   # Totalmente transparente en la esquina opuesta
	])

	var Tex := GradientTexture2D.new()
	Tex.gradient = Grad
	Tex.width = 480
	Tex.height = 320
	Tex.fill = GradientTexture2D.FILL_RADIAL
	# Esquina superior izquierda (0,0) -> se expande hacia la esquina inferior derecha (1,1)
	Tex.fill_from = Vector2(0.0, 0.0)
	Tex.fill_to = Vector2(0.95, 0.95)
	return Tex

func _AnimarResplandor() -> void:
	# Respira muy despacio para que se sienta vivo sin molestar la vista
	var Anim: Tween = create_tween().set_loops()
	Anim.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Anim.tween_property(_Resplandor, "modulate:a", 1.0, 4.0)
	Anim.tween_property(_Resplandor, "modulate:a", 0.65, 4.0)
