class_name MapSunbeamController
extends Node

var Mapa: GameMap

## El resplandor ya no vive dentro del mapa (se destruía con él y cortaba de golpe): lo dibuja
## el autoload SunbeamManager, y este controlador solo le dice si el mapa actual lo quiere.
func InicializarMapa(NuevoMapa: GameMap) -> void:
	Mapa = NuevoMapa
	if Mapa == null or Engine.is_editor_hint():
		return
	Activar()

func Activar() -> void:
	if Mapa == null or Mapa.mapAttributes == null:
		return
	var Quiere: bool = Mapa.mapAttributes.showSunbeams and not Mapa.mapAttributes.isIndoor
	# Instantáneo solo en la primera carga del juego; entre mapas se funde.
	var Primera: bool = Mapa.get_tree().get_first_node_in_group("game_start") == null
	SunbeamManager.EstablecerActivo(Quiere, Primera)
