class_name StairsBehavior
extends BaseTileBehavior

const DIAGONAL_ESCALERA: Dictionary = {
	TileBehaviour.BehaviourID.MB_STAIRS_RIGHT_LOWER: Vector2(1, -1),
	TileBehaviour.BehaviourID.MB_STAIRS_RIGHT_UPPER: Vector2(-1, 1),
	TileBehaviour.BehaviourID.MB_STAIRS_LEFT_LOWER: Vector2(-1, -1),
	TileBehaviour.BehaviourID.MB_STAIRS_LEFT_UPPER: Vector2(1, 1),
}

func ResolverDesplazamiento(_Entidad: Entity, _CasillaActual: Vector2i, _CasillaEvaluada: Vector2i, DireccionInput: Vector2, BehaviorID: TileBehaviour.BehaviourID) -> Vector2:
	if DireccionInput.x == 0.0 or DireccionInput.y != 0.0:
		return Vector2.ZERO
	var Diag: Vector2 = DIAGONAL_ESCALERA.get(BehaviorID, Vector2.ZERO)
	if Diag != Vector2.ZERO and DireccionInput.x * Diag.x > 0.0:
		return Diag
	return Vector2.ZERO
