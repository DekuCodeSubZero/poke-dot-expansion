class_name WeatherCatalog
extends Object

const BASE_PATH: String = "res://graphics/weather/"

static var _cache: Dictionary = {}

static func ObtenerDatos(ID: WeatherID.ID) -> WeatherData:
	if _cache.has(ID):
		return _cache[ID] as WeatherData
	var Data: WeatherData = _Build(ID)
	_cache[ID] = Data
	return Data

static func _CargarTexto(Name: String) -> Texture2D:
	var Path: String = BASE_PATH + Name
	if not ResourceLoader.exists(Path):
		push_warning("WeatherCatalog: no existe %s" % Path)
		return null
	return load(Path) as Texture2D

static func _Build(ID: WeatherID.ID) -> WeatherData:
	var Data: WeatherData = WeatherData.new()
	Data.Id = ID
	match ID:
		WeatherID.ID.NONE:
			Data.category = WeatherData.Category.NONE
		WeatherID.ID.RAIN:
			Data.category = WeatherData.Category.RAIN
			Data.ParticulaDelta = Vector2(-600.0, 2400.0)
			Data.ParticulaOpacidadDelta = 0.0
			Data.MaxParticulas = 60
			Data.Tono = Color(-0.5, -0.5, -0.5, 10.0 / 255.0)
			Data.ParticulaTexturas = [
				_CargarTexto("rain_1.png"),
				_CargarTexto("rain_2.png"),
				_CargarTexto("rain_3.png"),
				_CargarTexto("rain_4.png"),
			]
		WeatherID.ID.HEAVY_RAIN:
			Data.category = WeatherData.Category.RAIN
			Data.ParticulaDelta = Vector2(-3600.0, 3600.0)
			Data.ParticulaOpacidadDelta = 0.0
			Data.MaxParticulas = 60
			Data.Tono = Color(-0.75, -0.75, -0.75, 10.0 / 255.0)
			Data.ParticulaTexturas = [
				_CargarTexto("storm_1.png"),
				_CargarTexto("storm_2.png"),
				_CargarTexto("storm_3.png"),
				_CargarTexto("storm_4.png"),
			]
		WeatherID.ID.STORM:
			Data.category = WeatherData.Category.RAIN
			Data.ParticulaDelta = Vector2(-3600.0, 3600.0)
			Data.ParticulaOpacidadDelta = 0.0
			Data.MaxParticulas = 60
			Data.Tono = Color(-0.75, -0.75, -0.75, 10.0 / 255.0)
			Data.TieneRayo = true
			Data.ParticulaTexturas = [
				_CargarTexto("storm_1.png"),
				_CargarTexto("storm_2.png"),
				_CargarTexto("storm_3.png"),
				_CargarTexto("storm_4.png"),
			]
		WeatherID.ID.SNOW:
			Data.category = WeatherData.Category.SNOW
			Data.ParticulaDelta = Vector2(-240.0, 240.0)
			Data.ParticulaOpacidadDelta = 0.0
			Data.MaxParticulas = 60
			Data.Tono = Color(0.5, 0.5, 0.5, 0.0)
			Data.ParticulaTexturas = [
				_CargarTexto("hail_1.png"),
				_CargarTexto("hail_2.png"),
				_CargarTexto("hail_3.png"),
			]
		WeatherID.ID.BLIZZARD:
			Data.category = WeatherData.Category.SNOW
			Data.ParticulaDelta = Vector2(-720.0, 240.0)
			Data.ParticulaOpacidadDelta = 0.0
			Data.MaxParticulas = 60
			Data.TileDelta = Vector2(-1200.0, 600.0)
			Data.Tono = Color(0.75, 0.75, 0.75, 0.0)
			Data.ParticulaTexturas = [
				_CargarTexto("blizzard_1.png"),
				_CargarTexto("blizzard_2.png"),
				_CargarTexto("blizzard_3.png"),
				_CargarTexto("blizzard_4.png"),
			]
			Data.TileTexturas = [_CargarTexto("blizzard_tile.png")]
		WeatherID.ID.SANDSTORM:
			Data.category = WeatherData.Category.SAND
			Data.ParticulaDelta = Vector2(-1200.0, 640.0)
			Data.ParticulaOpacidadDelta = 0.0
			Data.MaxParticulas = 60
			Data.TileDelta = Vector2(-800.0, 400.0)
			Data.Tono = Color(0.5, 0.0, -0.5, 0.0)
			Data.ParticulaTexturas = [
				_CargarTexto("sandstorm_1.png"),
				_CargarTexto("sandstorm_2.png"),
				_CargarTexto("sandstorm_3.png"),
				_CargarTexto("sandstorm_4.png"),
			]
			Data.TileTexturas = [_CargarTexto("sandstorm_tile.png")]
		WeatherID.ID.FOG:
			Data.category = WeatherData.Category.FOG
			Data.MaxParticulas = 0
			Data.TileDelta = Vector2(-32.0, 0.0)
			Data.Tono = Color(0.0, 0.0, 0.0, 0.0)
			Data.TileTexturas = [_CargarTexto("fog_tile.png")]
		WeatherID.ID.HAIL:
			Data.category = WeatherData.Category.SNOW
			Data.ParticulaDelta = Vector2(-120.0, 720.0)
			Data.ParticulaOpacidadDelta = 0.0
			Data.MaxParticulas = 60
			Data.Tono = Color(0.4, 0.4, 0.5, 0.0)
			Data.ParticulaTexturas = [
				_CargarTexto("hail_1.png"),
				_CargarTexto("hail_2.png"),
				_CargarTexto("hail_3.png"),
			]
		WeatherID.ID.SUN:
			Data.category = WeatherData.Category.SUN
			Data.MaxParticulas = 0
			Data.Tono = Color(0.941, 0.741, 0.322, 0.243)
	var LimpiarParticulas: Array[Texture2D] = []
	for Textura: Texture2D in Data.ParticulaTexturas:
		if Textura != null:
			LimpiarParticulas.append(Textura)
	Data.ParticulaTexturas = LimpiarParticulas
	var LimpiarTiles: Array[Texture2D] = []
	for Textura: Texture2D in Data.TileTexturas:
		if Textura != null:
			LimpiarTiles.append(Textura)
	Data.TileTexturas = LimpiarTiles
	return Data
