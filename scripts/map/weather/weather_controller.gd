class_name WeatherController
extends Node

const INTENSIDAD_DEFECTO: int = 5 ## Intensidad por Defecto

func InicializarMapa(Mapa: GameMap) -> void:
	if Mapa == null or Mapa.mapAttributes == null:
		return
	Aplicar(Mapa.mapAttributes)

func Activar() -> void:
	var Mapa: GameMap = get_parent() as GameMap
	if Mapa == null or Mapa.mapAttributes == null:
		return
	Aplicar(Mapa.mapAttributes)

func Aplicar(Atributos: MapAttributes, Fade: bool = true) -> void:
	var Intensidad: int = Atributos.mapWeatherIntensidad
	if Atributos.mapWeather != WeatherID.ID.NONE and Intensidad <= 0:
		Intensidad = INTENSIDAD_DEFECTO
	WeatherManager.AplicarWeather(Atributos.mapWeather, Intensidad, Fade)
