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
	var FlagsDestino: Dictionary = ObtenerFlagsCasilla(Entidad, CasillaObjetivo)
	if (FlagsDestino["Bloqueo"] and not FlagsDestino["NoBloqueo"]) or FlagsDestino["Surf"]:
		return true
	var FlagsActual: Dictionary = ObtenerFlagsCasilla(Entidad, Entidad.movementController.CasillaActual)
	if FlagsActual["CambiarNvPiso"] or FlagsDestino["CambiarNvPiso"]:
		return false
	var NvDestino: int = ObtenerNivelPiso(Entidad, CasillaObjetivo)
	var NvActual: int = Entidad.NvPiso
	if NvActual > UMBRAL_PUENTE:
		return NvDestino <= UMBRAL_PUENTE
	if NvDestino > UMBRAL_PUENTE and FlagsDestino["NoBloqueo"]:
		return false
	if NvActual == 0 and NvDestino > 0 and NvDestino <= UMBRAL_PUENTE:
		return false
	if NvDestino == 0 or NvDestino == NvActual:
		return false
	if NvDestino > 0 and NvDestino <= UMBRAL_PUENTE and NvDestino != NvActual:
		return true
	return false

## Al empezar el paso. Subir se aplica ya; pisar la rampa no cambia nada.
func AplicarNivelAlSalir(Entidad: Entity, CasillaOrigen: Vector2i, CasillaDestino: Vector2i) -> void:
	var FlagsOrigen: Dictionary = ObtenerFlagsCasilla(Entidad, CasillaOrigen)
	var FlagsDestino: Dictionary = ObtenerFlagsCasilla(Entidad, CasillaDestino)
	if FlagsDestino["CambiarNvPiso"]:
		return
	if FlagsOrigen["CambiarNvPiso"]:
		var NvDestino: int = ObtenerNivelPiso(Entidad, CasillaDestino)
		if NvDestino > Entidad.NvPiso:
			Entidad.NvPiso = NvDestino
		return
	_aplicar_piso_normal(Entidad, CasillaDestino, FlagsDestino)

## Al terminar el paso. Bajar se aplica cuando ya llegaste a la casilla nueva.
func AplicarNivelAlLlegar(Entidad: Entity, CasillaOrigen: Vector2i, CasillaLlegada: Vector2i) -> void:
	var FlagsOrigen: Dictionary = ObtenerFlagsCasilla(Entidad, CasillaOrigen)
	if not FlagsOrigen["CambiarNvPiso"]:
		return
	var FlagsLlegada: Dictionary = ObtenerFlagsCasilla(Entidad, CasillaLlegada)
	if FlagsLlegada["CambiarNvPiso"]:
		return
	Entidad.NvPiso = ObtenerNivelPiso(Entidad, CasillaLlegada)

func _aplicar_piso_normal(Entidad: Entity, CasillaDestino: Vector2i, FlagsDestino: Dictionary) -> void:
	if Entidad.NvPiso > UMBRAL_PUENTE:
		return
	var NvDestino: int = ObtenerNivelPiso(Entidad, CasillaDestino)
	if NvDestino > UMBRAL_PUENTE and FlagsDestino["NoBloqueo"]:
		return
	if NvDestino > 0 and NvDestino <= UMBRAL_PUENTE:
		Entidad.NvPiso = NvDestino
		return
	Entidad.NvPiso = 0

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
