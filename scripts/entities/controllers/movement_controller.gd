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
var PasoTerminado: bool = false

func AplicarMovimiento(character: Entity, data: CharacterGame, direccion: Vector2, EstaCorriendo: bool, delta: float) -> Vector2:
	Chocando = false
	PasoTerminado = false
	var speed: float = data.runSpeed if EstaCorriendo else data.walkSpeed
	var Presupuesto: float = speed * Globals.TILE_SIZE * delta
	var Pos: Vector2 = character.position
	if SeMueve:
		var Distancia: float = Pos.distance_to(TargetPosicion)
		if Presupuesto >= Distancia:
			Pos = TargetPosicion
			Presupuesto -= Distancia
			SeMueve = false
			PasoTerminado = true
			var CasillaOrigen: Vector2i = CasillaActual
			CasillaActual = CasillaDestino
			if character.collisionController != null:
				character.collisionController.AplicarNivelAlLlegar(character, CasillaOrigen, CasillaActual)
			if character.tileBehaviorController != null:
				character.tileBehaviorController.NotificarAlPisar(character, CasillaActual)
		else:
			Pos = Pos.move_toward(TargetPosicion, Presupuesto)
			Presupuesto = 0.0
	if not SeMueve and direccion != Vector2.ZERO:
		DireccionActual = direccion
		var Desplazamiento: Vector2 = direccion
		if character.tileBehaviorController != null:
				Desplazamiento = character.tileBehaviorController.ResolverDesplazamiento(character, CasillaActual, direccion)
		var EsTransicionEscalera: bool = Desplazamiento != direccion
		var CasillaObjetivo: Vector2i = CasillaActual + Vector2i(Desplazamiento)
		if character.collisionController != null:
			if character.collisionController.HayColisionEntidadEnCasilla(character, CasillaObjetivo) \
			or character.collisionController.HayColisionMapa(character, Desplazamiento, EsTransicionEscalera):
				Chocando = true
				return Pos
		CasillaDestino = CasillaObjetivo
		if character.collisionController != null:
			character.collisionController.AplicarNivelAlSalir(character, CasillaActual, CasillaDestino)
		TargetPosicion = Pos + (Desplazamiento * Globals.TILE_SIZE)
		SeMueve = true
		EsPrimerPaso = not EsPrimerPaso
		Pos = Pos.move_toward(TargetPosicion, Presupuesto)
	return Pos

func SincronizarCasilla(pos_pixeles: Vector2, character: Entity) -> void:
	CasillaActual = Vector2i((pos_pixeles / Globals.TILE_SIZE).round())
	CasillaDestino = CasillaActual
	SeMueve = false
	PasoTerminado = false
	Chocando = false
	if character == null:
		return
	if character is Player:
		(character as Player)._UltimaCasillaRevisada = Vector2i(-999, -999)
	character.ActualizarSombraSolar()
	# Nivel fijado en el Inspector (NvPisoInicial): manda sobre el del tile.
	if character.NvPisoInicial >= 0:
		character.NvPiso = character.NvPisoInicial
		return
	if character.collisionController == null:
		return
	var Flags: Dictionary = character.collisionController.ObtenerFlagsCasilla(character, CasillaActual)
	var Nv: int = character.collisionController.ObtenerNivelPiso(character, CasillaActual)
	if Nv > CollisionController.UMBRAL_PUENTE and Flags["NoBloqueo"] and not Flags["CambiarNvPiso"]:
		character.NvPiso = 0
		return
	character.NvPiso = Nv if Nv > 0 else 0
