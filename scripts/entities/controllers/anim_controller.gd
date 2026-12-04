class_name AnimController
extends Node

func AplicarAnimacion(Entidad: Entity, EstaCorriendo: bool) -> void:
	if Entidad == null or Entidad.AnimacionChar == null or Entidad.movementController == null:
		return
	if Entidad.AnimacionChar.sprite_frames == null:
		return
	var Animacion: AnimatedSprite2D = Entidad.AnimacionChar
	var Mov: MovementController = Entidad.movementController
	var Datos: CharacterGame = Entidad.character

	var Estado: String = "idle"
	if Mov.SeMueve:
		Estado = "first_step" if Mov.EsPrimerPaso else "second_step"
	var NombreAnim: String = Estado + "_" + ObtenerNombre(Mov.DireccionActual)
	if Animacion.animation != NombreAnim:
		Animacion.play(NombreAnim)

	if not Mov.SeMueve or Datos == null:
		Animacion.speed_scale = 1.0
		return

	var Vel: float = Datos.runSpeed if EstaCorriendo else Datos.walkSpeed
	var TiempoPaso: float = 1.0 / maxf(Vel, 0.001)
	var Frames: int = Animacion.sprite_frames.get_frame_count(NombreAnim)
	var SpeedBase: float = Animacion.sprite_frames.get_animation_speed(NombreAnim)
	if Frames <= 0 or SpeedBase <= 0.0:
		Animacion.speed_scale = 1.0
		return
	Animacion.speed_scale = (float(Frames) / SpeedBase) / TiempoPaso

func ObtenerNombre(Direccion: Vector2) -> String:
	if Direccion == Vector2.UP:
		return "up"
	if Direccion == Vector2.DOWN:
		return "down"
	if Direccion == Vector2.LEFT:
		return "left"
	return "right"
