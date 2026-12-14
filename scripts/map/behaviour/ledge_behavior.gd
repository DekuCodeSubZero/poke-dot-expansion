class_name LedgeBehavior
extends BaseTileBehavior

const DIR_SALTO: Dictionary = {
	TileBehaviour.BehaviourID.MB_JUMP_DOWN: Vector2.DOWN,
	TileBehaviour.BehaviourID.MB_JUMP_UP: Vector2.UP,
	TileBehaviour.BehaviourID.MB_JUMP_LEFT: Vector2.LEFT,
	TileBehaviour.BehaviourID.MB_JUMP_RIGHT: Vector2.RIGHT,
}

var _EntidadesSaltando: Dictionary = {}

func EstaOcupado(Entidad: Entity) -> bool:
	return _EntidadesSaltando.has(Entidad)

func AlEvaluarPaso(Entidad: Entity, CasillaObjetivo: Vector2i, Direccion: Vector2, BehaviorID: TileBehaviour.BehaviourID) -> bool:
	if EstaOcupado(Entidad):
		return true
	var DirPermitida: Vector2 = DIR_SALTO.get(BehaviorID, Vector2.ZERO)
	if DirPermitida == Vector2.ZERO:
		return false
	var PuedeSaltar: bool = (Entidad is Player) or (Entidad.statesController != null and Entidad.statesController.EstadoActual == StatesController.States.SCRIPT)
	if PuedeSaltar and Direccion == DirPermitida:
		var CasillaAterrizaje: Vector2i = CasillaObjetivo + Vector2i(DirPermitida)
		if _PuedeAterrizarEn(Entidad, CasillaAterrizaje, DirPermitida):
			_EjecutarSalto(Entidad, CasillaAterrizaje, DirPermitida)
	return true

func _PuedeAterrizarEn(Entidad: Entity, CasillaAterrizaje: Vector2i, Direccion: Vector2) -> bool:
	if Entidad.collisionController == null or Entidad.movementController == null:
		return true
	var CasillaReal: Vector2i = Entidad.movementController.CasillaActual
	var CasillaOrigenSalto: Vector2i = CasillaAterrizaje - Vector2i(Direccion)
	Entidad.movementController.CasillaActual = CasillaOrigenSalto
	var BloqueadoEntidad: bool = Entidad.collisionController.HayColisionEntidadEnCasilla(Entidad, CasillaAterrizaje)
	var BloqueadoMapa: bool = Entidad.collisionController.HayColisionMapa(Entidad, Direccion)
	Entidad.movementController.CasillaActual = CasillaReal
	return not BloqueadoEntidad and not BloqueadoMapa

func _EjecutarSalto(Entidad: Entity, CasillaAterrizaje: Vector2i, Direccion: Vector2) -> void:
	if EstaOcupado(Entidad) or Entidad == null:
		return
	_EntidadesSaltando[Entidad] = true
	var EstadoAnterior: StatesController.States = Entidad.statesController.EstadoActual
	Entidad.statesController.CambiarEstado(StatesController.States.SCRIPT)
	Entidad.movementController.DireccionActual = Direccion
	var CasillaOrigen: Vector2i = Entidad.movementController.CasillaActual
	Entidad.movementController.CasillaDestino = CasillaAterrizaje
	Entidad.movementController.SeMueve = true
	Entidad.movementController.EsPrimerPaso = not Entidad.movementController.EsPrimerPaso
	Entidad.animController.AplicarAnimacion(Entidad, false)
	if Entidad as Player:
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_PLAYER_JUMP)
	var PosInicio: Vector2 = Entidad.position
	var PosFin: Vector2 = Vector2(CasillaAterrizaje) * Globals.TILE_SIZE
	var SpriteOffsetBase: Vector2 = Entidad.AnimacionChar.position
	var SombraOffsetBase: Vector2 = Entidad.SombraChar.position
	var TweenSalto: Tween = Entidad.create_tween()
	TweenSalto.tween_method(func(t: float) -> void:
		if not is_instance_valid(Entidad):
			return
		Entidad.position = PosInicio.lerp(PosFin, t)
		var AlturaArco: float = sin(t * PI) * 14.0
		Entidad.AnimacionChar.position = SpriteOffsetBase + Vector2(0.0, -AlturaArco)
		Entidad.SombraChar.position = SombraOffsetBase + Vector2(0.0, AlturaArco)
	, 0.0, 1.0, 0.42)
	await  TweenSalto.finished
	if is_instance_valid(Entidad):
		Entidad.AnimacionChar.position = SpriteOffsetBase
		Entidad.SombraChar.position = SombraOffsetBase
		Entidad.position = PosFin
		Entidad.movementController.SeMueve = false
		Entidad.movementController.CasillaActual = CasillaAterrizaje
		if Entidad.collisionController != null:
			Entidad.collisionController.AplicarNivelAlLlegar(Entidad, CasillaOrigen, CasillaAterrizaje)
		Entidad.animController.AplicarAnimacion(Entidad, false)
		Entidad.statesController.CambiarEstado(EstadoAnterior)
	_EntidadesSaltando.erase(Entidad)
