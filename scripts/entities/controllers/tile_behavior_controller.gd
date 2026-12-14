class_name TileBehaviorController
extends Node

func ObtenerBehaviorCasilla(Entidad: Entity, Casilla: Vector2i) -> TileBehaviour.BehaviourID:
	if Entidad == null or Entidad.get_parent() == null:
		return TileBehaviour.BehaviourID.MB_NORMAL
	var Mapa: Node = Entidad.get_parent().get_parent()
	if Mapa == null:
		return TileBehaviour.BehaviourID.MB_NORMAL
	var Capa: TileMapLayer = Mapa.get_node_or_null("Behaviour/TileBehavior") as TileMapLayer
	if Capa == null or Capa.get_cell_source_id(Casilla) == -1:
		return TileBehaviour.BehaviourID.MB_NORMAL
	var Datos: TileData = Capa.get_cell_tile_data(Casilla)
	if Datos == null:
		return TileBehaviour.BehaviourID.MB_NORMAL
	return int(Datos.get_custom_data("Behavior")) as TileBehaviour.BehaviourID

func EstaOcupado(Entidad: Entity) -> bool:
	for Handler: BaseTileBehavior in TileBehaviour._Instancias.values():
		if Handler.EstaOcupado(Entidad):
			return true
	return false

func ResolverDesplazamiento(Entidad: Entity, CasillaActual: Vector2i, DireccionInput: Vector2) -> Vector2:
	var CasillaFrente: Vector2i = CasillaActual + Vector2i(DireccionInput)
	var IdFrente: TileBehaviour.BehaviourID = ObtenerBehaviorCasilla(Entidad, CasillaFrente)
	var HandlerFrente: BaseTileBehavior = TileBehaviour.ObtenerHandler(IdFrente)
	if HandlerFrente != null:
		var Res: Vector2 = HandlerFrente.ResolverDesplazamiento(Entidad, CasillaActual, CasillaFrente, DireccionInput, IdFrente)
		if Res != Vector2.ZERO:
			return Res
	var IdActual: TileBehaviour.BehaviourID = ObtenerBehaviorCasilla(Entidad, CasillaActual)
	var HandlerActual: BaseTileBehavior = TileBehaviour.ObtenerHandler(IdActual)
	if HandlerActual != null:
		var Res: Vector2 = HandlerActual.ResolverDesplazamiento(Entidad, CasillaActual, CasillaActual, DireccionInput, IdActual)
		if Res != Vector2.ZERO:
			return Res
	return DireccionInput

func EvaluarPaso(Entidad: Entity, CasillaObjetivo: Vector2i, Direccion: Vector2) -> bool:
	if EstaOcupado(Entidad):
		return true
	var ID: TileBehaviour.BehaviourID = ObtenerBehaviorCasilla(Entidad, CasillaObjetivo)
	var Handler: BaseTileBehavior = TileBehaviour.ObtenerHandler(ID)
	if Handler != null:
		return Handler.AlEvaluarPaso(Entidad, CasillaObjetivo, Direccion, ID)
	return false

func NotificarAlPisar(Entidad: Entity, Casilla: Vector2i) -> void:
	var ID: TileBehaviour.BehaviourID = ObtenerBehaviorCasilla(Entidad, Casilla)
	var Handler: BaseTileBehavior = TileBehaviour.ObtenerHandler(ID)
	if Handler != null:
		Handler.AlPisar(Entidad, Casilla, ID)

func IntentarExaminarFrente(jugador: Player, CasillaFrente: Vector2i) -> bool:
	var ID: TileBehaviour.BehaviourID = ObtenerBehaviorCasilla(jugador, CasillaFrente)
	var Handler: BaseTileBehavior = TileBehaviour.ObtenerHandler(ID)
	if Handler != null:
		return Handler.AlExaminar(jugador, CasillaFrente, ID)
	return false
