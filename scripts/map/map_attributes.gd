@tool
class_name MapAttributes
extends Resource

@export var mapName: String = ""
@export var mapID: MapSection.mapID = MapSection.mapID.MAPSEC_NONE
@export var mapRegionID: MapSection.mapRegionID = MapSection.mapRegionID.REGION_NONE
@export var mapSize: Vector2i = Vector2i.ZERO:
	set(valor):
		mapSize = valor
		emit_changed()
@export var mapScripts: String ## --para más adelante--
@export var mapConnection: Array[MapConnection] = []:
	set(valor):
		for conn in mapConnection:
			if is_instance_valid(conn) and conn.changed.is_connected(emit_changed):
				conn.changed.disconnect(emit_changed)
		mapConnection = valor
		for conn in mapConnection:
			if is_instance_valid(conn) and not conn.changed.is_connected(emit_changed):
				conn.changed.connect(emit_changed)
		emit_changed()
@export var mapMusic: MusicID.MapMusicID = MusicID.MapMusicID.BGM_NONE
@export var mapWeather: WeatherID.ID = WeatherID.ID.NONE
@export_range(0, 9) var mapWeatherIntensidad: int = 5
@export var mapBattleType: String ## --para más adelante--
@export var mapWildEncounter: String ## --para más adelante--

@export var showLocationName: bool = false
@export var isIndoor: bool = false
@export var allowDigEscapeRope: bool = false
@export var allowFly: bool = false
@export var requiresFlash: bool = false
@export var showSunbeams: bool = false
