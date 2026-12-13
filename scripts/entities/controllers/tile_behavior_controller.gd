class_name TileBehaviorController
extends Node

const DIR_SALTO: Dictionary = {
	TileBehaviour.BehaviourID.MB_JUMP_DOWN: Vector2.DOWN,
	TileBehaviour.BehaviourID.MB_JUMP_UP: Vector2.UP,
	TileBehaviour.BehaviourID.MB_JUMP_LEFT: Vector2.LEFT,
	TileBehaviour.BehaviourID.MB_JUMP_RIGHT: Vector2.RIGHT,
}

const DIAGONAL_ESCALERA: Dictionary = {
	TileBehaviour.BehaviourID.MB_STAIRS_RIGHT_LOWER: Vector2(1, -1),
	TileBehaviour.BehaviourID.MB_STAIRS_RIGHT_UPPER: Vector2(-1, 1),
	TileBehaviour.BehaviourID.MB_STAIRS_LEFT_LOWER: Vector2(-1, -1),
	TileBehaviour.BehaviourID.MB_STAIRS_LEFT_UPPER: Vector2(1, 1),
}

var _Saltando: bool = false

func EstaSaltando() -> bool:
	return _Saltando

static func EsEscalera(Behavior: TileBehaviour.BehaviourID) -> bool:
	return DIAGONAL_ESCALERA.has(Behavior)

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

func EvaluarPaso(Entidad: Entity, CasillaObjetivo: Vector2i, Direccion: Vector2) -> bool:
	if _Saltando:
		return true
	var Behavior: TileBehaviour.BehaviourID = ObtenerBehaviorCasilla(Entidad, CasillaObjetivo)
	if DIR_SALTO.has(Behavior):
		var DirPermitida: Vector2 = DIR_SALTO[Behavior]
		if Direccion == DirPermitida:
			var CasillaAterrizaje: Vector2i = CasillaObjetivo + Vector2i(DirPermitida)
			if _PuedeAterrizarEn(Entidad, CasillaAterrizaje, DirPermitida):
				EjecutarSaltoLedge(Entidad, CasillaAterrizaje, DirPermitida)
		return true
	return false

func _PuedeAterrizarEn(Entidad: Entity, CasillaAterrizaje: Vector2i, Direccion: Vector2) -> bool:
	if Entidad.collisionController == null:
		return true
	var CasillaReal: Vector2i = Entidad.movementController.CasillaActual
	Entidad.movementController.CasillaActual = CasillaAterrizaje - Vector2i(Direccion)
	var Bloqueado: bool = Entidad.collisionController.HayColisionEntidad(Entidad, Direccion) \
			or Entidad.collisionController.HayColisionMapa(Entidad, Direccion)
	Entidad.movementController.CasillaActual = CasillaReal
	return not Bloqueado

func EjecutarSaltoLedge(Entidad: Entity, CasillaAterrizaje: Vector2i, Direccion: Vector2) -> void:
	if _Saltando or Entidad == null:
		return
	_Saltando = true
	var EstadoAnterior: StatesController.States = Entidad.statesController.EstadoActual
	Entidad.statesController.CambiarEstado(StatesController.States.SCRIPT)
	Entidad.movementController.DireccionActual = Direccion
	var CasillaOrigen: Vector2i = Entidad.movementController.CasillaActual
	Entidad.movementController.CasillaDestino = CasillaAterrizaje
	Entidad.movementController.SeMueve = true
	Entidad.movementController.EsPrimerPaso = not Entidad.movementController.EsPrimerPaso
	Entidad.animController.AplicarAnimacion(Entidad, false)
	MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_PLAYER_JUMP)
	var PosInicio: Vector2 = Entidad.position
	var PosFin: Vector2 = Vector2(CasillaAterrizaje) * Globals.TILE_SIZE
	var SpriteOffsetBase: Vector2 = Entidad.AnimacionChar.position
	var SombraOffsetBase: Vector2 = Entidad.SombraChar.position
	var DuracionSalto: float = 0.42
	var TweenSalto: Tween = create_tween()
	TweenSalto.tween_method(func(t: float) -> void:
		Entidad.position = PosInicio.lerp(PosFin, t)
		var AlturaArco: float = sin(t * PI) * 14.0
		Entidad.AnimacionChar.position = SpriteOffsetBase + Vector2(0.0, -AlturaArco)
		Entidad.SombraChar.position = SombraOffsetBase + Vector2(0.0, AlturaArco), 0.0, 1.0, DuracionSalto)
	await TweenSalto.finished
	Entidad.AnimacionChar.position = SpriteOffsetBase
	Entidad.SombraChar.position = SombraOffsetBase
	Entidad.position = PosFin
	Entidad.movementController.SeMueve = false
	Entidad.movementController.CasillaActual = CasillaAterrizaje
	if Entidad.collisionController != null:
		Entidad.collisionController.AplicarNivelAlLlegar(Entidad, CasillaOrigen, CasillaAterrizaje)
	Entidad.animController.AplicarAnimacion(Entidad, false)
	Entidad.statesController.CambiarEstado(EstadoAnterior)
	_Saltando = false

func ResolverEscalera(Entidad: Entity, CasillaActual: Vector2i, DireccionInput: Vector2) -> Vector2:
	if DireccionInput.x == 0.0 or DireccionInput.y != 0.0:
		return Vector2.ZERO
	var CasillaFrente: Vector2i = CasillaActual + Vector2i(DireccionInput)
	var BehaviorFrente: TileBehaviour.BehaviourID = ObtenerBehaviorCasilla(Entidad, CasillaFrente)
	var Diag: Vector2 = _DiagonalParaDireccion(BehaviorFrente, DireccionInput)
	if Diag != Vector2.ZERO:
		return Diag
	var BehaviorActual: TileBehaviour.BehaviourID = ObtenerBehaviorCasilla(Entidad, CasillaActual)
	return _DiagonalParaDireccion(BehaviorActual, DireccionInput)

func _DiagonalParaDireccion(Behavior: TileBehaviour.BehaviourID, DireccionInput: Vector2) -> Vector2:
	if not DIAGONAL_ESCALERA.has(Behavior):
		return Vector2.ZERO
	var Diag: Vector2 = DIAGONAL_ESCALERA[Behavior]
	if DireccionInput.x * Diag.x > 0.0:
		return Diag
	return Vector2.ZERO
