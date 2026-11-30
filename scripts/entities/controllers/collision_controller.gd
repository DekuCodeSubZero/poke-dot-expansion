class_name CollisionController
extends Node

const UMBRAL_PUENTE: int = 10

func HayColisionEntidad(Entidad: Entity, Direccion: Vector2) -> bool:
	if Direccion == Vector2.ZERO or Entidad.movementController == null:
		return false
	var CasillaObjetivo: Vector2i = Entidad.movementController.CasillaActual + Vector2i(Direccion)
	var ContenedorEventos: Node = Entidad.get_parent()
	if ContenedorEventos == null:
		return false
	for Otro in ContenedorEventos.get_children():
		if Otro == Entidad or not Otro is Entity:
			continue
		var OtroMov: MovementController = (Otro as Entity).movementController
		if OtroMov == null:
			continue
		if OtroMov.CasillaActual == CasillaObjetivo or OtroMov.CasillaDestino == CasillaObjetivo:
			return true
	return false

func HayColisionMapa(Entidad: Entity, Direccion: Vector2) -> bool:
	if Direccion == Vector2.ZERO or Entidad.movementController == null:
		return false
	var CasillaObjetivo: Vector2i = Entidad.movementController.CasillaActual + Vector2i(Direccion)
	var Mapa: GameMap = null
	if Entidad.get_parent() != null:
		Mapa = Entidad.get_parent().get_parent() as GameMap
	if Mapa != null and Mapa.mapAttributes != null:
		var Limite: Rect2i = Rect2i(Vector2i.ZERO, Mapa.mapAttributes.mapSize)
		if not Limite.has_point(CasillaObjetivo):
			return true
	var Flags: Dictionary = ObtenerFlagsCasilla(Entidad, CasillaObjetivo)
	var NvDestino: int = ObtenerNivelPiso(Entidad, CasillaObjetivo)
	var NvActual: int = Entidad.NvPiso
	if Flags["Bloqueo"] and not Flags["NoBloqueo"]:
		return true
	if Flags["Surf"]:
		return true
	# Conector: siempre se puede; el nivel se aplica en AplicarNivelPiso
	if Flags["CambiarNvPiso"]:
		return false
	var DestinoEsAlto: bool = NvDestino > UMBRAL_PUENTE
	var EstamosArriba: bool = NvActual > UMBRAL_PUENTE
	# Ya estamos arriba (tras un CambiarNvPiso)
	if EstamosArriba:
		# Seguir en lo alto: mismo nivel de puente (o cualquier > umbral si todos los tramos comparten capa)
		if DestinoEsAlto:
			return false
		# Bajar solo con conector (ya permitido arriba) → sin conector, choca
		return true
	# Aún abajo: tiles altos con NoBloqueo se cruzan sin cambiar de nivel
	if DestinoEsAlto and Flags["NoBloqueo"]:
		return false
	# Pisos normales (0..UMBRAL)
	if NvActual == 0 and NvDestino > 0 and NvDestino <= UMBRAL_PUENTE:
		return false
	if NvDestino == 0 or NvDestino == NvActual:
		return false
	if NvDestino > 0 and NvDestino <= UMBRAL_PUENTE and NvDestino != NvActual:
		return true
	return false

func AplicarNivelPiso(Entidad: Entity, CasillaDestino: Vector2i) -> void:
	var Flags: Dictionary = ObtenerFlagsCasilla(Entidad, CasillaDestino)
	var NvDestino: int = ObtenerNivelPiso(Entidad, CasillaDestino)
	# Único sitio donde el nivel cambia a propósito
	if Flags["CambiarNvPiso"]:
		Entidad.NvPiso = NvDestino if NvDestino > 0 else 0
		return
	# Si ya estamos arriba, pisar más tiles altos NO nos tira
	if Entidad.NvPiso > UMBRAL_PUENTE:
		return
	# Si aún estamos abajo, cruzar un tile alto con NoBloqueo tampoco nos sube
	if NvDestino > UMBRAL_PUENTE and Flags["NoBloqueo"]:
		return
	# Pisos normales 1..UMBRAL
	if NvDestino > 0 and NvDestino <= UMBRAL_PUENTE:
		Entidad.NvPiso = NvDestino
		return
	# Suelo base
	Entidad.NvPiso = 0

# -- Helpers --

func ObtenerNivelPiso(Entidad: Entity, Casilla: Vector2i) -> int:
	var Datos: TileData = TileDeCasilla(Entidad, Casilla)
	if Datos == null:
		return 0
	return int(Datos.get_custom_data("NvPiso"))

func ObtenerFlagsCasilla(Entidad: Entity, Casilla: Vector2i) -> Dictionary:
	var Datos: TileData = TileDeCasilla(Entidad, Casilla)
	if Datos == null:
		return {
			"Bloqueo": false,
			"NoBloqueo": true,
			"CambiarNvPiso": false,
			"Surf": false,
		}
	return {
		"Bloqueo": bool(Datos.get_custom_data("Bloqueo")),
		"NoBloqueo": bool(Datos.get_custom_data("NoBloqueo")),
		"CambiarNvPiso": bool(Datos.get_custom_data("CambiarNvPiso")),
		"Surf": bool(Datos.get_custom_data("Surf")),
	}

func TileDeCasilla(Entidad: Entity, Casilla: Vector2i) -> TileData:
	if Entidad == null:
		return null
	var Contenedor: Node = Entidad.get_parent()
	if Contenedor == null:
		return null
	var Mapa: Node = Contenedor.get_parent()
	if Mapa == null:
		return null
	var Capa: TileMapLayer = Mapa.get_node_or_null("Behaviour/Collision") as TileMapLayer
	if Capa == null:
		return null
	if Capa.get_cell_source_id(Casilla) == -1:
		return null
	return Capa.get_cell_tile_data(Casilla)
