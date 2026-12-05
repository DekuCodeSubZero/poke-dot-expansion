@tool
class_name MapConnectionController
extends Node

var Mapa: GameMap
var ContenedorPreview: Node2D
var CacheConexiones: Array[Dictionary] = []
## Evita que InicializarMapa se llame encima de sí mismo en el mismo mapa.
var _Actualizando: bool = false
## Cache global de tamaños para no reinstanciar siempre.
static var CacheTamanos: Dictionary = {}

func InicializarMapa(NuevoMapa: GameMap) -> void:
	if _Actualizando:
		return
	_Actualizando = true
	Mapa = NuevoMapa
	if Mapa == null:
		_Actualizando = false
		return
	_ReconstruirCache()
	ActualizarConexiones()
	_Actualizando = false

func _ReconstruirCache() -> void:
	CacheConexiones.clear()
	if Mapa == null or Mapa.mapAttributes == null:
		return
	var TamanoActual: Vector2i = Mapa.mapAttributes.mapSize
	for Conexion: MapConnection in Mapa.mapAttributes.mapConnection:
		if Conexion == null or Conexion.Mapa == MapSection.mapID.MAPSEC_NONE:
			continue
		if Conexion.Mapa == Mapa.mapAttributes.mapID:
			continue
		var TamanoVecino: Vector2i = _ObtenerTamanoMapa(Conexion.Mapa)
		if TamanoVecino.x <= 0 or TamanoVecino.y <= 0:
			continue
		var Origen: Vector2i = CalcularOrigenConexion(
			Conexion.Direccion, TamanoActual, TamanoVecino, Conexion.Offset
		)
		CacheConexiones.append({
			"MapaID": Conexion.Mapa,
			"Origen": Origen,
			"Tamano": TamanoVecino,
			"Rect": Rect2i(Origen, TamanoVecino),
		})

func _ObtenerTamanoMapa(ID: MapSection.mapID) -> Vector2i:
	if CacheTamanos.has(ID):
		return CacheTamanos[ID]
	var Ruta: String = MapSection.mapScene.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		return Vector2i.ZERO
	var Escena: PackedScene = load(Ruta) as PackedScene
	if Escena == null:
		return Vector2i.ZERO
	# instantiate() sin add_child: no entra al árbol, no debe correr InicializarMapa
	# si GameMap solo lo llama con is_inside_tree().
	var Instancia: GameMap = Escena.instantiate() as GameMap
	if Instancia == null or Instancia.mapAttributes == null:
		if Instancia != null:
			Instancia.queue_free()
		return Vector2i.ZERO
	var Tamano: Vector2i = Instancia.mapAttributes.mapSize
	CacheTamanos[ID] = Tamano
	Instancia.queue_free()
	return Tamano

func ActualizarConexiones() -> void:
	if Mapa == null or not is_inside_tree():
		return
	LimpiarPreviews()
	if CacheConexiones.is_empty():
		_ReconstruirCache()
	if CacheConexiones.is_empty():
		return
	ContenedorPreview = Node2D.new()
	ContenedorPreview.name = "ConexionesVisuales"
	ContenedorPreview.z_index = -2
	if Engine.is_editor_hint():
		ContenedorPreview.modulate = Color(1.0, 1.0, 1.0, 0.75)
	Mapa.add_child(ContenedorPreview)
	for Entrada: Dictionary in CacheConexiones:
		InstanciarVecinoVisual(Entrada)

func LimpiarPreviews() -> void:
	if is_instance_valid(ContenedorPreview):
		ContenedorPreview.queue_free()
		ContenedorPreview = null

func InstanciarVecinoVisual(Entrada: Dictionary) -> void:
	var ID: MapSection.mapID = Entrada["MapaID"]
	var Ruta: String = MapSection.mapScene.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		return
	var Escena: PackedScene = load(Ruta) as PackedScene
	if Escena == null:
		return
	var Vecino: GameMap = Escena.instantiate() as GameMap
	if Vecino == null:
		return
	var TilesVecino: Node2D = Vecino.get_node_or_null("TileSet")
	if TilesVecino != null:
		var CopiaVisual: Node2D = TilesVecino.duplicate(0) as Node2D
		CopiaVisual.name = "Vecino_%s" % MapSection.mapID.find_key(ID)
		CopiaVisual.position = Vector2(Entrada["Origen"]) * Globals.TILE_SIZE
		ContenedorPreview.add_child(CopiaVisual)
	Vecino.queue_free()

static func CalcularOrigenConexion(
	Direccion: MapConnection.DireccionConexion,
	TamanoActual: Vector2i,
	TamanoVecino: Vector2i,
	Offset: Vector2i
) -> Vector2i:
	var Base: Vector2i = Vector2i.ZERO
	match Direccion:
		MapConnection.DireccionConexion.NORTE:
			Base = Vector2i(0, -TamanoVecino.y)
		MapConnection.DireccionConexion.SUR:
			Base = Vector2i(0, TamanoActual.y)
		MapConnection.DireccionConexion.ESTE:
			Base = Vector2i(TamanoActual.x, 0)
		MapConnection.DireccionConexion.OESTE:
			Base = Vector2i(-TamanoVecino.x, 0)
	return Base + Offset

func ObtenerConexionEnCasilla(CasillaObjetivo: Vector2i) -> Dictionary:
	if CacheConexiones.is_empty() and Mapa != null:
		_ReconstruirCache()
	for Entrada: Dictionary in CacheConexiones:
		var RectVecino: Rect2i = Entrada["Rect"]
		if RectVecino.has_point(CasillaObjetivo):
			return {
				"MapaID": Entrada["MapaID"],
				"CasillaLocal": CasillaObjetivo - Entrada["Origen"],
			}
	return {}

func IntentarCambiarPorCasilla(Casilla: Vector2i) -> bool:
	if Mapa == null or Mapa.mapAttributes == null:
		return false
	var Limite: Rect2i = Rect2i(Vector2i.ZERO, Mapa.mapAttributes.mapSize)
	if Limite.has_point(Casilla):
		return false
	var Conexion: Dictionary = ObtenerConexionEnCasilla(Casilla)
	if Conexion.is_empty():
		return false
	var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
	if GameStartNodo == null:
		return false
	var PosNueva: Vector2 = Vector2(Conexion["CasillaLocal"]) * Globals.TILE_SIZE
	GameStartNodo.CargarMapa(Conexion["MapaID"], PosNueva)
	return true
