class_name MapConnection
extends Resource

enum DireccionConexion {NORTE = 0, SUR = 1, ESTE = 2, OESTE = 3}
@export var Direccion: DireccionConexion = DireccionConexion.NORTE:
	set(valor):
		Direccion = valor
		emit_changed()
@export var Mapa: MapSection.mapID = MapSection.mapID.MAPSEC_NONE:
	set(valor):
		Mapa = valor
		emit_changed()
@export var Offset: Vector2i = Vector2i.ZERO:
	set(valor):
		Offset = valor
		emit_changed()



