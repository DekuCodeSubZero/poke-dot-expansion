extends Node

signal WeatherCambio(ViejoID: WeatherID.ID, NuevoID: WeatherID.ID)
signal WeatherIntensidad(ViejoValor: int, NuevoValor: int)
## Se emite cuando termina un fundido, o cuando otro cambio de clima lo deja superado.
## Sirve para esperarlo con await (por ejemplo desde EventScript.setweather).
signal TransicionTerminada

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
	# Cambia el clima en sí (o se fuerza). Si solo cambia la intensidad no hay fundido ni se
	# reinician las partículas: el renderer solo ajusta cuántas se ven y el tono.
	var CambiaClima: bool = Forzar or ID != ViejoID
	# Si había un fundido en curso y este cambio lo deja superado, se libera a quien lo esperaba.
	if CambiaClima and _EsTransicion:
		_EsTransicion = false
		TransicionTerminada.emit()
	_CurrentID = ID
	_CurrentIntensidad = Intensidad
	_TargetID = ID
	_TargetIntensidad = Intensidad
	if CambiaClima:
		_EsTransicion = Fade and ViejoID != ID
		WeatherCambio.emit(ViejoID, ID)
	if ViejaIntensidad != Intensidad:
		WeatherIntensidad.emit(ViejaIntensidad, Intensidad)

func LimpiarWeather(Fade: bool = true) -> void:
	AplicarWeather(WeatherID.ID.NONE, 0, Fade)

func NotificarTransicionFinalizada() -> void:
	_EsTransicion = false
	_TargetID = _CurrentID
	_TargetIntensidad = _CurrentIntensidad
	TransicionTerminada.emit()
