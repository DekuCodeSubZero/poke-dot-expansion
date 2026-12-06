@tool
class_name MapConnectionController
extends Node

var Mapa: GameMap
var ContenedorPreview: Node2D
var CacheConexiones: Array[Dictionary] = []
var _Actualizando: bool = false

static var CacheTamanos: Dictionary = {}
static var CacheColision: Dictionary = {}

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
		var Datos: Dictionary = _ObtenerDatosVecino(Conexion.Mapa)
		var TamanoVecino: Vector2i = Datos["Tamano"]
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
			"Colision": Datos["Colision"],
		})

func _ObtenerDatosVecino(ID: MapSection.mapID) -> Dictionary:
	if CacheTamanos.has(ID) and CacheColision.has(ID):
		return { "Tamano": CacheTamanos[ID], "Colision": CacheColision[ID] }
	var Ruta: String = MapSection.mapScene.get(ID, "")
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		return { "Tamano": Vector2i.ZERO, "Colision": {} }
	var Escena: PackedScene = load(Ruta) as PackedScene
	if Escena == null:
		return { "Tamano": Vector2i.ZERO, "Colision": {} }
	# Sin add_child: no entra al árbol (evita recursión con InicializarMapa).
	var Instancia: GameMap = Escena.instantiate() as GameMap
	if Instancia == null or Instancia.mapAttributes == null:
		if Instancia != null:
			Instancia.queue_free()
		return { "Tamano": Vector2i.ZERO, "Colision": {} }
	var Tamano: Vector2i = Instancia.mapAttributes.mapSize
	var Colision: Dictionary = _ExtraerColision(Instancia)
	CacheTamanos[ID] = Tamano
	CacheColision[ID] = Colision
	Instancia.queue_free()
	return { "Tamano": Tamano, "Colision": Colision }

func _ExtraerColision(Instancia: GameMap) -> Dictionary:
	var Resultado: Dictionary = {}
	var Capa: TileMapLayer = Instancia.get_node_or_null("Behaviour/Collision") as TileMapLayer
	if Capa == null:
		return Resultado
	for Celda: Vector2i in Capa.get_used_cells():
		var Datos: TileData = Capa.get_cell_tile_data(Celda)
		if Datos == null:
			continue
		Resultado[Celda] = {
			"Bloqueo": bool(Datos.get_custom_data("Bloqueo")),
			"NoBloqueo": bool(Datos.get_custom_data("NoBloqueo")),
			"CambiarNvPiso": bool(Datos.get_custom_data("CambiarNvPiso")),
			"Surf": bool(Datos.get_custom_data("Surf")),
			"NvPiso": int(Datos.get_custom_data("NvPiso")),
		}
	return Resultado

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
		if (Entrada["Rect"] as Rect2i).has_point(CasillaObjetivo):
			return {
				"MapaID": Entrada["MapaID"],
				"CasillaLocal": CasillaObjetivo - Entrada["Origen"],
			}
	return {}

## Flags de colisión del vecino en coordenadas de mundo del mapa actual.
## Vacío = esa casilla no pertenece a ninguna conexión.
func ObtenerFlagsVecino(CasillaMundo: Vector2i) -> Dictionary:
	if CacheConexiones.is_empty() and Mapa != null:
		_ReconstruirCache()
	for Entrada: Dictionary in CacheConexiones:
		if not (Entrada["Rect"] as Rect2i).has_point(CasillaMundo):
			continue
		var Local: Vector2i = CasillaMundo - Entrada["Origen"]
		var Colision: Dictionary = Entrada["Colision"]
		if Colision.has(Local):
			return Colision[Local]
		# Sin tile de colisión = no caminable
		return {
			"Bloqueo": true,
			"NoBloqueo": false,
			"CambiarNvPiso": false,
			"Surf": false,
			"NvPiso": 0,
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
