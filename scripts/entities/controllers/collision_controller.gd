class_name CollisionController
extends Node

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
