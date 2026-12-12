@tool
class_name GraphicsController
extends Node

static var CacheFrames: Dictionary = {}

func AplicarGraficos(Animacion: AnimatedSprite2D, Sombra: Sprite2D, Datos: CharacterGame) -> void:
	if Datos == null:
		return
	CambiarSpritesheet(Animacion, Datos.charGraphic)
	AplicarSombra(Sombra, Datos.charShadowGraphic, Datos.charShadowPos)

func CambiarSpritesheet(Animacion: AnimatedSprite2D, GraphicID: ObjEvents.owID) -> void:
	if Animacion == null:
		return
	if not ObjEvents.TieneGrafico(GraphicID):
		push_warning("GraphicsController: el ID %d (%s) no tiene ruta en ObjEvents.owGraphics, se oculta el sprite." % [GraphicID, ObjEvents.owID.find_key(GraphicID)])
		Animacion.visible = false
		return
	var RutaChar: String = ObjEvents.owGraphics[GraphicID]
	if RutaChar == "" or not ResourceLoader.exists(RutaChar) or Animacion.sprite_frames == null:
		Animacion.visible = false
		return
	Animacion.visible = true
	var Clave: String = _ClaveCache(Animacion, GraphicID)
	if not Engine.is_editor_hint() and CacheFrames.has(Clave):
		_AsignarFrames(Animacion, CacheFrames[Clave])
		return
	var NuevosFrames: SpriteFrames = Animacion.sprite_frames.duplicate(true)
	var NuevaTextura: Texture2D = load(RutaChar)
	for NombreAnim in NuevosFrames.get_animation_names():
		for i in range(NuevosFrames.get_frame_count(NombreAnim)):
			var Textura: Texture2D = NuevosFrames.get_frame_texture(NombreAnim, i)
			if Textura is AtlasTexture:
				var NuevoAtlas := (Textura as AtlasTexture).duplicate() as AtlasTexture
				NuevoAtlas.atlas = NuevaTextura
				NuevosFrames.set_frame(NombreAnim, i, NuevoAtlas, NuevosFrames.get_frame_duration(NombreAnim, i))
	if not Engine.is_editor_hint():
		CacheFrames[Clave] = NuevosFrames
	_AsignarFrames(Animacion, NuevosFrames)

## La caché se separa por escena de origen (player.tscn, npc.tscn...): cada una trae sus
## propios SpriteFrames (por ejemplo con distinto "loop") y compartirlos por gráfico haría que
## un Npc con el gráfico del Player heredara las animaciones del Player, o al revés.
func _ClaveCache(Animacion: AnimatedSprite2D, GraphicID: ObjEvents.owID) -> String:
	var Dueno: Node = Animacion.owner if Animacion.owner != null else Animacion.get_parent()
	var Escena: String = Dueno.scene_file_path if Dueno != null else ""
	return "%s|%d" % [Escena, GraphicID]

## Cambia los SpriteFrames conservando la animación, el frame y si estaba reproduciéndose,
## para que el cambio de spritesheet en pleno paso (por ejemplo al empezar a correr) no
## congele ni reinicie la animación.
func _AsignarFrames(Animacion: AnimatedSprite2D, Frames: SpriteFrames) -> void:
	var AnimActual: StringName = Animacion.animation
	var FrameActual: int = Animacion.frame
	var Jugando: bool = Animacion.is_playing()
	Animacion.sprite_frames = null
	Animacion.sprite_frames = Frames
	Animacion.animation = AnimActual
	Animacion.frame = FrameActual
	if Jugando:
		Animacion.play(AnimActual)
	Animacion.queue_redraw()

func AplicarSombra(Sombra: Sprite2D, ShadowID: ObjEvents.owShadowID, ShadowPos: Vector2) -> void:
	if Sombra == null:
		return
	var RutaSombra: String = ObjEvents.owShadowGraphics.get(ShadowID, "")
	if RutaSombra != "" and ResourceLoader.exists(RutaSombra):
		Sombra.texture = load(RutaSombra)
		Sombra.visible = true
		Sombra.position = ShadowPos
	else:
		Sombra.texture = null
		Sombra.visible = false



