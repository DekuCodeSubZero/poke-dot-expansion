class_name MovementController
extends Node

var SeMueve: bool = false
## Posición (en píxeles) a la que debe llegar la entidad al terminar el paso actual.
var TargetPosicion: Vector2 = Vector2.ZERO
var DireccionActual: Vector2 = Vector2.DOWN
var EsPrimerPaso: bool = false
var CasillaActual: Vector2i = Vector2i.ZERO
var CasillaDestino: Vector2i = Vector2i.ZERO
var Chocando: bool = false

func AplicarMovimiento(character: Entity, data: CharacterGame, direccion: Vector2, EstaCorriendo: bool, delta: float) -> Vector2:
	Chocando = false
	var speed: float = data.runSpeed if EstaCorriendo else data.walkSpeed
	var Presupuesto: float = speed * Globals.TILE_SIZE * delta
	var Pos: Vector2 = character.position
	if SeMueve:
		var Distancia: float = Pos.distance_to(TargetPosicion)
		if Presupuesto >= Distancia:
			Pos = TargetPosicion
			Presupuesto -= Distancia
			SeMueve = false
			CasillaActual = CasillaDestino
		else:
			Pos = Pos.move_toward(TargetPosicion, Presupuesto)
			Presupuesto = 0.0
	if not SeMueve and direccion != Vector2.ZERO:
		DireccionActual = direccion
		if character.collisionController != null:
			if character.collisionController.HayColisionEntidad(character, direccion) \
			or character.collisionController.HayColisionMapa(character, direccion):
				Chocando = true
				return Pos
		CasillaDestino = CasillaActual + Vector2i(direccion)
		if character.collisionController != null:
			character.collisionController.AplicarNivelPiso(character, CasillaDestino)
		TargetPosicion = Pos + (direccion * Globals.TILE_SIZE)
		SeMueve = true
		EsPrimerPaso = not EsPrimerPaso
		Pos = Pos.move_toward(TargetPosicion, Presupuesto)
	return Pos

func SincronizarCasilla(pos_pixeles: Vector2, character: Entity) -> void:
	CasillaActual = Vector2i((pos_pixeles / Globals.TILE_SIZE).round())
	CasillaDestino = CasillaActual
	SeMueve = false
	if character != null and character.collisionController != null:
		var NvPisoInicial: int = character.collisionController.ObtenerNivelPiso(character, CasillaActual)
		character.NvPiso = NvPisoInicial if NvPisoInicial > 0 else 0
