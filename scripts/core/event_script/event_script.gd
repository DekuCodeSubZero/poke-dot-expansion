class_name EventScript
extends Node

var Jugador: Player
var Objetivo: Entity

func Ejecutar() -> void:
	pass

func IniciarEvento(player: Player, EntidadObjeto: Entity = null) -> void:
	Jugador = player
	Objetivo = EntidadObjeto
	_BloquearEntidades(true)
	await Ejecutar()
	_BloquearEntidades(false)

func _BloquearEntidades(Bloquear: bool) -> void:
	var NuevoEstado: StatesController.States = StatesController.States.UI if Bloquear else StatesController.States.IDLE
	if Jugador != null and Jugador.statesController != null:
		Jugador.statesController.CambiarEstado(NuevoEstado)
	if Objetivo != null and Objetivo.statesController != null:
		var EstadoNPC: StatesController.States = StatesController.States.SCRIPT if Bloquear else StatesController.States.IDLE
		Objetivo.statesController.CambiarEstado(EstadoNPC)

#--- Metodos para Scripts ---
func msgbox(Texto: Variant) -> void:
	await  DialogueBox.MostrarDialogo(Texto)

func faceplayer() -> void:
	if Jugador != null and Objetivo != null and Objetivo.movementController != null and Jugador.movementController != null:
		Objetivo.movementController.DireccionActual = -Jugador.movementController.DireccionActual

func playse(ID: MusicID.SoundEffectID) -> void:
	MusicManager.ReproducirSe(ID)

func playme(ID: MusicID.MusicEffectID) -> void:
	MusicManager.ReproducirEfectoMusical(ID)

func wait(Segundos: float) -> void:
	await get_tree().create_timer(Segundos).timeout
