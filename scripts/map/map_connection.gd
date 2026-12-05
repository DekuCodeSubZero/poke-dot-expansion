class_name MapConnection
extends Resource

enum DireccionConexion {NORTE, SUR, ESTE, OESTE}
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
