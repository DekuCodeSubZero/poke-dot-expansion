class_name BaseTileBehavior
extends RefCounted

func ResolverDesplazamiento(_Entidad: Entity, _CasillaActual: Vector2i, _CasillaEvaluada: Vector2i, _DireccionInput: Vector2, _BehaviorID: TileBehaviour.BehaviourID) -> Vector2:
	return Vector2.ZERO

func AlEvaluarPaso(_Entidad: Entity, _CasillaObjetivo: Vector2i, _Direccion: Vector2, _BehaviorID: TileBehaviour.BehaviourID) -> bool:
	return false

func AlPisar(_Entidad: Entity, _Casilla: Vector2i, _BehaviorID: TileBehaviour.BehaviourID) -> void:
	pass

func AlExaminar(_Jugador: Player, _CasillaFrente: Vector2i, _BehaviorID: TileBehaviour.BehaviourID) -> bool:
	return false

func EstaOcupado(_Entidad: Entity) -> bool:
	return false
