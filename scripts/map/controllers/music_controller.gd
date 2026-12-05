class_name MapMusicController
extends Node

var Mapa: GameMap

func InicializarMapa(NuevoMapa: GameMap) -> void:
	Mapa = NuevoMapa
	if Mapa == null:
		return
	Activar()

func Activar() -> void:
	if Engine.is_editor_hint():
		return
	if Mapa == null or Mapa.mapAttributes == null:
		return
	MusicManager.ReproducirMapa(Mapa.mapAttributes.mapMusic)
