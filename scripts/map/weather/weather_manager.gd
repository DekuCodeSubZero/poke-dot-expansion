extends Node

signal WeatherCambio(ViejoID: WeatherID.ID, NuevoID: WeatherID.ID)
signal WeatherIntensidad(ViejoValor: int, NuevoValor: int)

var _CurrentID: WeatherID.ID = WeatherID.ID.NONE
var _CurrentIntensidad: int = 0
var _TargetID: WeatherID.ID = WeatherID.ID.NONE
var _TargetIntensidad: int = 0
var _EsTransicion: bool = false

func ObtenerCurrentID() -> WeatherID.ID:
	return _CurrentID

func ObtenerCurrentIntensidad() -> int:
	return _CurrentIntensidad

func EsTransicion() -> bool:
	return _EsTransicion

func AplicarWeather(ID: WeatherID.ID, Intensidad: int = 0, Fade: bool = true, Forzar: bool = false) -> void:
	Intensidad = clampi(Intensidad, 0, 9)
	if ID == WeatherID.ID.NONE:
		Intensidad = 0
	if not Forzar and ID == _CurrentID and Intensidad == _CurrentIntensidad and not _EsTransicion:
		return
	var ViejoID: WeatherID.ID = _CurrentID
	var ViejaIntensidad: int = _CurrentIntensidad
	_CurrentID = ID
	_CurrentIntensidad = Intensidad
	_TargetID = ID
	_TargetIntensidad = Intensidad
	if Fade and ViejoID != ID:
		_EsTransicion = true
	else:
		_EsTransicion = false
	WeatherCambio.emit(ViejoID, ID)
	if ViejaIntensidad != Intensidad:
		WeatherIntensidad.emit(ViejaIntensidad, Intensidad)

func LimpiarWeather(Fade: bool = true) -> void:
	AplicarWeather(WeatherID.ID.NONE, 0, Fade)

func NotificarTransicionFinalizada() -> void:
	_EsTransicion = false
	_TargetID = _CurrentID
	_TargetIntensidad = _CurrentIntensidad
