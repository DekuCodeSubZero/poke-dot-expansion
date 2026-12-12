class_name WeatherController
extends Node

const INTENSIDAD_DEFECTO: int = 5 ## Intensidad por Defecto
var _Mapa: GameMap

func InicializarMapa(NuevoMapa: GameMap) -> void:
	_Mapa = NuevoMapa
	if _Mapa == null or _Mapa.mapAttributes == null:
		return
	Aplicar(_Mapa.mapAttributes)

func Activar() -> void:
	if _Mapa == null or _Mapa.mapAttributes == null:
		return
	Aplicar(_Mapa.mapAttributes)

func Aplicar(Atributos: MapAttributes, Fade: bool = true) -> void:
	var Intensidad: int = Atributos.mapWeatherIntensidad
	if Atributos.mapWeather != WeatherID.ID.NONE and Intensidad <= 0:
		Intensidad = INTENSIDAD_DEFECTO
	WeatherManager.AplicarWeather(Atributos.mapWeather, Intensidad, Fade)
