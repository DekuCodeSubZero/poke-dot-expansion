class_name SaveData
extends Resource

@export var Jugador: PlayerData
@export var MapaID: MapSection.mapID = MapSection.mapID.MAPSEC_PRADO_NATAL
@export var CasillaJugador: Vector2i = Vector2i.ZERO
@export var DireccionJugador: Vector2 = Vector2.DOWN
@export var NivelPisoJugador: int = 0
@export var TiempoJugadoSegundos: int = 0
@export var FechaInicio: String = ""
@export var FechaUltimoGuardado: String = ""
@export var Flags: Dictionary = {}
@export var Vars: Dictionary = {}
