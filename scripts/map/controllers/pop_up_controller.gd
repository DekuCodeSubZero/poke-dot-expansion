class_name MapPopupController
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
	if Mapa.mapAttributes.showLocationName and not Mapa.mapAttributes.isIndoor:
		MapPopup.IniciarPopUp(Mapa.mapAttributes.mapName)
