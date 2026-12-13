@tool
class_name Entity
extends Node2D

@export var character: CharacterGame:
	set(value):
		if character != null and character.changed.is_connected(AlCambiarCharacter):
			character.changed.disconnect(AlCambiarCharacter)
		character = value
		if character != null and not character.changed.is_connected(AlCambiarCharacter):
			character.changed.connect(AlCambiarCharacter)
		ActualizarGraficos()

@export_group("Controladores")
@export var movementController: MovementController
@export var animController: AnimController
@export var graphicsController: GraphicsController
@export var collisionController: CollisionController
@export var statesController: StatesController
@export var movementBehaviour: MovementBehaviourController
@export var tileBehaviorController: TileBehaviorController

@export_group("Piso")
## Nivel de suelo con el que aparece la entidad. -1 = automático (lo toma del tile de la capa
## Behaviour/Collision de su casilla). 0 o más = nivel fijo, por ejemplo 12 para ponerla sobre
## un puente (mayor que UMBRAL_PUENTE). En el editor se dibuja con ese z_index.
@export_range(-1, 14) var NvPisoInicial: int = -1:
	set(value):
		NvPisoInicial = value
		_previsualizar_nivel_en_editor()

@onready var AnimacionChar: AnimatedSprite2D = $Sprite
@onready var SombraChar: Sprite2D = $Sprite/Shadow

var UltimaVersionGrafica: int = -1
var GraficoAplicado: ObjEvents.owID = ObjEvents.owID.OBJ_NONE ## Gráfico que se está mostrando ahora
var NvPiso: int = 0:
	set(value):
		NvPiso = value
		z_index = value

static var _MaterialSombraSolar: ShaderMaterial
var SombraSolar: Sprite2D
var _SolInicializado: bool = false
var _ObjetivoSol: float = 0.0
var _FactorSol: float = 0.0
var _TieneSombraBase: bool = false
var _TweenSol: Tween

func _ready() -> void:
	if character != null and not character.changed.is_connected(AlCambiarCharacter):
		character.changed.connect(AlCambiarCharacter)
	z_as_relative = true
	ActualizarGraficos()
	_previsualizar_nivel_en_editor()
	if not Engine.is_editor_hint() and movementController != null:
		movementController.SincronizarCasilla(position, self)
	if not Engine.is_editor_hint():
		_CrearSombraSolar()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if character == null:
			return
		var Version: int = int(character.charGraphic) * 1000 + int(character.charShadowGraphic)
		if Version == UltimaVersionGrafica:
			return
		UltimaVersionGrafica = Version
		ActualizarGraficos()
		return
	# En juego: sincronizamos el frame de la sombra con la animación actual del personaje
	if SombraSolar != null and AnimacionChar != null and AnimacionChar.sprite_frames != null:
		SombraSolar.texture = AnimacionChar.sprite_frames.get_frame_texture(AnimacionChar.animation, AnimacionChar.frame)

func AlCambiarCharacter() -> void:
	ActualizarGraficos()

func ActualizarGraficos() -> void:
	if not is_inside_tree():
		return
	# Refresca el triángulo amarillo del árbol de escena (solo hace algo en el editor).
	update_configuration_warnings()
	if character == null or graphicsController == null or AnimacionChar == null:
		return
	UltimaVersionGrafica = int(character.charGraphic) * 1000 + int(character.charShadowGraphic)
	graphicsController.AplicarGraficos(AnimacionChar, SombraChar, character)
	GraficoAplicado = character.charGraphic
	ActualizarSombraSolar()

## Gráfico que corresponde al modo actual (normal o corriendo). La variante la define el
## catálogo ObjEvents.owVariantes según el gráfico base del personaje, así no hay que
## configurarla en cada CharacterGame y funciona igual si el Player es Kael o Kaida.
func ObtenerGraficoActivo(Corriendo: bool) -> ObjEvents.owID:
	if character == null:
		return ObjEvents.owID.OBJ_NONE
	var Modo: ObjEvents.ModoGrafico = ObjEvents.ModoGrafico.CORRER if Corriendo else ObjEvents.ModoGrafico.NORMAL
	return ObjEvents.GraficoParaModo(character.charGraphic, Modo)

## Cambia el spritesheet según el modo, sin modificar el CharacterGame. Solo trabaja cuando el
## gráfico realmente cambia, así que se puede llamar en cada tick.
func AplicarGraficoPorEstado(Corriendo: bool) -> void:
	if character == null or graphicsController == null or AnimacionChar == null:
		return
	var Nuevo: ObjEvents.owID = ObtenerGraficoActivo(Corriendo)
	if Nuevo == GraficoAplicado:
		return
	GraficoAplicado = Nuevo
	graphicsController.CambiarSpritesheet(AnimacionChar, Nuevo)

## En el editor dibuja la entidad con el z_index de su NvPisoInicial usando el RenderingServer,
## así se ve por encima o por debajo de las capas de tiles sin cambiar el z_index guardado en
## la escena. En juego el z_index lo maneja NvPiso.
func _previsualizar_nivel_en_editor() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	var ZVisual: int = NvPisoInicial if NvPisoInicial >= 0 else z_index
	RenderingServer.canvas_item_set_z_index(get_canvas_item(), ZVisual)

func _CrearSombraSolar() -> void:
	if AnimacionChar == null:
		return
	SombraSolar = Sprite2D.new()
	SombraSolar.name = "SunShadow"
	SombraSolar.z_index = -1
	# Pivote exacto en los pies del personaje (sprite 32x32, sombra redonda en y = +11)
	SombraSolar.centered = false
	SombraSolar.offset = Vector2(-16.0, -27.0)
	SombraSolar.position = Vector2(0.0, 11.0)
	# Volteada hacia abajo y estirada en diagonal hacia la derecha
	SombraSolar.scale = Vector2(1.0, -0.45)
	SombraSolar.skew = deg_to_rad(-42.0)
	# Reutilizamos el mismo ShaderMaterial para todos los personajes (Player y NPCs)
	if _MaterialSombraSolar == null:
		var ShaderSombra: Shader = Shader.new()
		ShaderSombra.code = """
		shader_type canvas_item;
		void fragment() {
			vec4 tex = texture(TEXTURE, UV);
			COLOR = vec4(0.05, 0.08, 0.12, tex.a * 0.32);
		}
		"""
		_MaterialSombraSolar = ShaderMaterial.new()
		_MaterialSombraSolar.shader = ShaderSombra
	SombraSolar.material = _MaterialSombraSolar
	AnimacionChar.add_child(SombraSolar)
	ActualizarSombraSolar()

## Activa la sombra solar si el mapa tiene showSunbeams y no es interior; si no, deja la sombra redonda.
func ActualizarSombraSolar() -> void:
	if SombraSolar == null:
		return
	var TieneSol: bool = false
	var Hay_Mapa: bool = false
	var Contenedor: Node = get_parent()
	if Contenedor != null:
		var Mapa: GameMap = Contenedor.get_parent() as GameMap
		if Mapa != null and Mapa.mapAttributes != null:
			Hay_Mapa = true
			TieneSol = Mapa.mapAttributes.showSunbeams and not Mapa.mapAttributes.isIndoor

	if TieneSol:
		match SunbeamManager.ObtenerFranjaActual():
			SunbeamManager.Franja.MANANA:
				SombraSolar.scale = Vector2(1.0, -0.45)
				SombraSolar.skew = deg_to_rad(-38.0)
			SunbeamManager.Franja.DIA:
				SombraSolar.scale = Vector2(1.0, -0.35)
				SombraSolar.skew = deg_to_rad(-30.0)
			SunbeamManager.Franja.TARDE:
				SombraSolar.scale = Vector2(1.0, -0.62)
				SombraSolar.skew = deg_to_rad(-50.0)
			SunbeamManager.Franja.NOCHE:
				SombraSolar.scale = Vector2(1.0, -0.45)
				SombraSolar.skew = deg_to_rad(-42.0)

	_TieneSombraBase = character != null \
			and character.charShadowGraphic != ObjEvents.owShadowID.NONE \
			and SombraChar != null and SombraChar.texture != null
	var Objetivo: float = 1.0 if TieneSol else 0.0
	if not _SolInicializado:
		if _TweenSol != null:
			_TweenSol.kill()
		_ObjetivoSol = Objetivo
		_AplicarFactorSol(Objetivo)
		_SolInicializado = Hay_Mapa
		return
	if Objetivo != _ObjetivoSol:
		_ObjetivoSol = Objetivo
		if _TweenSol != null:
			_TweenSol.kill()
		var Duracion: float = maxf(1.2 * absf(Objetivo - _FactorSol), 0.01)
		_TweenSol = create_tween()
		_TweenSol.tween_method(_AplicarFactorSol, _FactorSol, Objetivo, Duracion)
	else:
		_AplicarFactorSol(_FactorSol)

func _AplicarFactorSol(Factor: float) -> void:
	_FactorSol = Factor
	if SombraSolar != null:
		var AlfaNoche: float = 0.75 if SunbeamManager.ObtenerFranjaActual() == SunbeamManager.Franja.NOCHE else 1.0
		SombraSolar.modulate.a = Factor * AlfaNoche
		SombraSolar.visible = Factor > 0.001
	if SombraChar != null:
		SombraChar.self_modulate.a = 1.0 - Factor
		SombraChar.visible = _TieneSombraBase and Factor < 0.999

## Avisos visibles en el editor: reemplazan al printerr que se repetía 60 veces por segundo.
func _get_configuration_warnings() -> PackedStringArray:
	var Avisos: PackedStringArray = PackedStringArray()
	if character == null:
		Avisos.append("Falta asignar un CharacterGame en 'character'.")
	elif not ObjEvents.TieneGrafico(character.charGraphic):
		Avisos.append("charGraphic no tiene ruta en ObjEvents.owGraphics; el sprite se ocultará.")
	if movementController == null:
		Avisos.append("Falta asignar movementController.")
	if animController == null:
		Avisos.append("Falta asignar animController.")
	if graphicsController == null:
		Avisos.append("Falta asignar graphicsController.")
	if statesController == null:
		Avisos.append("Falta asignar statesController.")
	return Avisos
