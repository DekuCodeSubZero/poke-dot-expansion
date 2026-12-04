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

func _ready() -> void:
	if character != null and not character.changed.is_connected(AlCambiarCharacter):
		character.changed.connect(AlCambiarCharacter)
	z_as_relative = true
	ActualizarGraficos()
	_previsualizar_nivel_en_editor()
	if not Engine.is_editor_hint() and movementController != null:
		movementController.SincronizarCasilla(position, self)

func _process(_delta: float) -> void:
	if not Engine.is_editor_hint() or character == null:
		return
	var Version: int = int(character.charGraphic) * 1000 + int(character.charShadowGraphic)
	if Version == UltimaVersionGrafica:
		return
	UltimaVersionGrafica = Version
	ActualizarGraficos()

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
