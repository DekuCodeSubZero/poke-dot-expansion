class_name CollisionController
extends Node

const UMBRAL_PUENTE: int = 10

func HayColisionEntidad(Entidad: Entity, Direccion: Vector2) -> bool:
	if Direccion == Vector2.ZERO or Entidad.movementController == null:
		return false
	var CasillaObjetivo: Vector2i = Entidad.movementController.CasillaActual + Vector2i(Direccion)
	return HayColisionEntidadEnCasilla(Entidad, CasillaObjetivo)

func HayColisionEntidadEnCasilla(Entidad: Entity, CasillaObjetivo: Vector2i) -> bool:
	if Entidad == null or Entidad.movementController == null:
		return false
	var ContenedorEventos: Node = Entidad.get_parent()
	if ContenedorEventos == null:
		return false
	var MiNivel: int = NivelAlTerminarPaso(Entidad, Entidad.movementController.CasillaActual, CasillaObjetivo)
	for Otro in ContenedorEventos.get_children():
		if Otro == Entidad or not Otro is Entity:
			continue
		if not (Otro as Entity).visible:
			continue
		var OtroMov: MovementController = (Otro as Entity).movementController
		if OtroMov == null:
			continue
		if OtroMov.CasillaActual == CasillaObjetivo or OtroMov.CasillaDestino == CasillaObjetivo:
			if NivelesCompatibles(MiNivel, NivelOcupante(Otro as Entity, CasillaObjetivo)):
				return true
	return false

## Dos entidades solo chocan si están en la misma capa: las dos sobre un puente
## (NvPiso > UMBRAL_PUENTE) o las dos a nivel de suelo. Una que camina sobre un puente y
## otra que está debajo, en la misma casilla, no se bloquean.
static func NivelesCompatibles(NvA: int, NvB: int) -> bool:
	return (NvA > UMBRAL_PUENTE) == (NvB > UMBRAL_PUENTE)

## Nivel con el que otra entidad ocupa una casilla: si va llegando a ella, el que tendrá al
## terminar su paso; si ya está ahí (o se está yendo de ahí), el que tiene ahora.
func NivelOcupante(Otro: Entity, Casilla: Vector2i) -> int:
	var Mov: MovementController = Otro.movementController
	if Mov.SeMueve and Mov.CasillaDestino == Casilla and Otro.collisionController != null:
		return Otro.collisionController.NivelAlTerminarPaso(Otro, Mov.CasillaActual, Mov.CasillaDestino)
	return Otro.NvPiso

## Calcula SIN modificar nada el NvPiso que tendrá la entidad cuando termine el paso de
## Origen a Destino. Sigue las mismas reglas que AplicarNivelAlSalir y AplicarNivelAlLlegar,
## si cambias una, revisa también esta.
func NivelAlTerminarPaso(Entidad: Entity, Origen: Vector2i, Destino: Vector2i) -> int:
	var FlagsOrigen: Dictionary = ObtenerFlagsCasilla(Entidad, Origen)
	var FlagsDestino: Dictionary = ObtenerFlagsCasilla(Entidad, Destino)
	var NvActual: int = Entidad.NvPiso
	if FlagsDestino["CambiarNvPiso"]:
		return NvActual
	var NvDestino: int = ObtenerNivelPiso(Entidad, Destino)
	if FlagsOrigen["CambiarNvPiso"]:
		return NvDestino
	if NvActual > UMBRAL_PUENTE:
		return NvActual
	if NvDestino > UMBRAL_PUENTE and FlagsDestino["NoBloqueo"]:
		return NvActual
	if NvDestino > 0 and NvDestino <= UMBRAL_PUENTE:
		return NvDestino
	return 0

func HayColisionMapa(Entidad: Entity, Direccion: Vector2, EsTransicionEscalera: bool = false) -> bool:
	if Direccion == Vector2.ZERO or Entidad.movementController == null:
		return false
	var CasillaObjetivo: Vector2i = Entidad.movementController.CasillaActual + Vector2i(Direccion)
	var Mapa: GameMap = null
	if Entidad.get_parent() != null:
		Mapa = Entidad.get_parent().get_parent() as GameMap
	if Mapa != null and Mapa.mapAttributes != null:
		var Limite: Rect2i = Rect2i(Vector2i.ZERO, Mapa.mapAttributes.mapSize)
		if not Limite.has_point(CasillaObjetivo):
			# Fuera del mapa: solo el player puede entrar a una conexión, y solo si el vecino lo permite.
			if Entidad is Player and Mapa.ConnectionController != null:
				var Conn: Dictionary = Mapa.ConnectionController.ObtenerConexionEnCasilla(CasillaObjetivo)
				if not Conn.is_empty():
					var FlagsVecino: Dictionary = Mapa.ConnectionController.ObtenerFlagsVecino(CasillaObjetivo)
					if FlagsVecino.is_empty():
						return true
					if (FlagsVecino["Bloqueo"] and not FlagsVecino["NoBloqueo"]) or FlagsVecino["Surf"]:
						return true
					return false
			return true
	var FlagsDestino: Dictionary = ObtenerFlagsCasilla(Entidad, CasillaObjetivo)
	if (FlagsDestino["Bloqueo"] and not FlagsDestino["NoBloqueo"]) or FlagsDestino["Surf"]:
		return true
	if Entidad.tileBehaviorController != null:
		if Entidad.tileBehaviorController.EvaluarPaso(Entidad, CasillaObjetivo, Direccion):
			return true
	var FlagsActual: Dictionary = ObtenerFlagsCasilla(Entidad, Entidad.movementController.CasillaActual)
	if EsTransicionEscalera or FlagsActual["CambiarNvPiso"] or FlagsDestino["CambiarNvPiso"]:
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

func ObtenerEntidadFrente(Entidad: Entity) -> Entity:
	if Entidad == null or Entidad.movementController == null:
		return null
	var ContenedorEventos: Node = Entidad.get_parent()
	if ContenedorEventos == null:
		return null
	var CasillaFrente: Vector2i = Entidad.movementController.CasillaActual + Vector2i(Entidad.movementController.DireccionActual)
	for Otro in ContenedorEventos.get_children():
		if Otro == Entidad or not Otro is Entity:
			continue
		var OtroEnt: Entity = Otro as Entity
		if not OtroEnt.visible or OtroEnt.movementController == null:
			continue
		if OtroEnt.movementController == null:
			continue
		if not OtroEnt.movementController.SeMueve and OtroEnt.movementController.CasillaActual == CasillaFrente:
			if NivelesCompatibles(Entidad.NvPiso, OtroEnt.NvPiso):
				return OtroEnt
	return null
