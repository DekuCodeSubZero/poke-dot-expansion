@tool
class_name MapConnectionController
extends Node

var Mapa: GameMap
var ContenedorPreview: Node2D

func InicializarMapa(NuevoMapa: GameMap) -> void:
	Mapa = NuevoMapa
	if Mapa == null:
		return
	ActualizarConexiones()

func ActualizarConexiones() -> void:
	if Mapa == null or not is_inside_tree():
		return
	LimpiarPreviews()
	if Mapa.mapAttributes == null or Mapa.mapAttributes.mapConnection.is_empty():
		return
	ContenedorPreview = Node2D.new()
	ContenedorPreview.name = "ConexionesVisuales"
	ContenedorPreview.z_index = -2
	if Engine.is_editor_hint():
		ContenedorPreview.modulate = Color(1.0, 1.0, 1.0, 0.75)
	Mapa.add_child(ContenedorPreview)
	for Conexion: MapConnection in Mapa.mapAttributes.mapConnection:
		if Conexion == null or Conexion.Mapa == MapSection.mapID.MAPSEC_NONE:
			continue
		if Conexion.Mapa == Mapa.mapAttributes.mapID:
			continue
		InstanciarVecinoVisual(Conexion)

func LimpiarPreviews() -> void:
	if is_instance_valid(ContenedorPreview):
		ContenedorPreview.queue_free()
		ContenedorPreview = null

func InstanciarVecinoVisual(Conexion: MapConnection) -> void:
	var Ruta: String = MapSection.mapScene.get(Conexion.Mapa, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		return
	var Escena: PackedScene = load(Ruta) as PackedScene
	if Escena == null:
		return
	var Vecino: GameMap = Escena.instantiate() as GameMap
	if Vecino == null or Vecino.mapAttributes == null:
		if Vecino != null:
			Vecino.queue_free()
		return
	var TamanoActual: Vector2i = Mapa.mapAttributes.mapSize
	var TamanoVecino: Vector2i = Vecino.mapAttributes.mapSize
	var CasillaOrigen: Vector2i = CalcularOrigenConexion(Conexion.Direccion, TamanoActual, TamanoVecino, Conexion.Offset)
	var TilesVecino: Node2D = Vecino.get_node_or_null("TileSet")
	if TilesVecino != null:
		var CopiaVisual: Node2D = TilesVecino.duplicate(0) as Node2D
		CopiaVisual.name = "Vecino_%s" % MapSection.mapID.find_key(Conexion.Mapa)
		CopiaVisual.position = Vector2(CasillaOrigen) * Globals.TILE_SIZE
		ContenedorPreview.add_child(CopiaVisual)
	Vecino.queue_free()

static func CalcularOrigenConexion(Direccion: MapConnection.DireccionConexion, TamanoActual: Vector2i, TamanoVecino: Vector2i, Offset: Vector2i) -> Vector2i:
	var Base: Vector2i = Vector2i.ZERO
	match Direccion:
		MapConnection.DireccionConexion.NORTE:
			Base = Vector2i(0, -TamanoVecino.y)
		MapConnection.DireccionConexion.SUR:
			Base = Vector2i(0, TamanoActual.y)
		MapConnection.DireccionConexion.ESTE:
			Base = Vector2i(-TamanoVecino.x, 0)
		MapConnection.DireccionConexion.OESTE:
			Base = Vector2i(TamanoActual.x, 0)
	return Base + Offset

func ObtenerConexionEnCasilla(CasillaObjetivo: Vector2i) -> Dictionary:
	if Mapa == null or Mapa.mapAttributes == null:
		return {}
	var TamanoActual: Vector2i = Mapa.mapAttributes.mapSize
	for Conexion: MapConnection in Mapa.mapAttributes.mapConnection:
		if Conexion == null or Conexion.Mapa == MapSection.mapID.MAPSEC_NONE:
			continue
		var Ruta: String = MapSection.mapScene.get(Conexion.Mapa, "")
		if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
			continue
		var Escena: PackedScene = load(Ruta) as PackedScene
		var Vecino: GameMap = Escena.instantiate() as GameMap
		if Vecino == null or Vecino.mapAttributes == null:
			if Vecino != null:
				Vecino.queue_free()
			continue
		var TamanoVecino: Vector2i = Vecino.mapAttributes.mapSize
		Vecino.queue_free()
		var OrigenVecino: Vector2i = CalcularOrigenConexion(Conexion.Direccion, TamanoActual, TamanoVecino, Conexion.Offset)
		var RectVecino: Rect2i = Rect2i(OrigenVecino, TamanoVecino)
		if RectVecino.has_point(CasillaObjetivo):
			return {
				"Mapa ID": Conexion.Mapa,
				"Casilla Objetivo": CasillaObjetivo - OrigenVecino
			}
	return {}
