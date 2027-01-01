extends Node

const RUTA_GUARDADO: String = "user://saves/save_01.tres"

var TiempoJugado: float = 0.0
var FechaInicio: String = ""
var _ContadorTiempo: bool = false

func _process(delta: float) -> void:
	if _ContadorTiempo:
		TiempoJugado += delta

func IniciarNuevaPartida() -> void:
	TiempoJugado = 0.0
	FechaInicio = ObtenerFechaActualFormateada()
	_ContadorTiempo = true

func PausarContadorTiempo(Pausar: bool) -> void:
	_ContadorTiempo = not Pausar

func ExistePartida() -> bool:
	return ResourceLoader.exists(RUTA_GUARDADO)

func ObtenerVistaPrevia() -> SaveData:
	if not ExistePartida():
		return null
	return ResourceLoader.load(RUTA_GUARDADO, "", ResourceLoader.CACHE_MODE_IGNORE) as SaveData

func GuardarPartida() -> bool:
	var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
	if GameStartNodo == null or GameStartNodo.EscenaPlayer == null or GameData.JugadorData == null:
		push_error("SaveManager: No se pudo guardar porque no hay partida activa en mapa.")
		return false
	var DirBase: String = RUTA_GUARDADO.get_base_dir()
	if not DirAccess.dir_exists_absolute(DirBase):
		var ErrDir: Error = DirAccess.make_dir_recursive_absolute(DirBase)
		if ErrDir != OK:
			push_error("SaveManager: No se pudo crear carpeta de guardado (%s)." % error_string(ErrDir))
			return false
	var Jugador: Player = GameStartNodo.EscenaPlayer
	var Datos: SaveData = SaveData.new()
	Datos.Jugador = GameData.JugadorData.duplicate(true)
	if GameStartNodo.MapaActual != null and GameStartNodo.MapaActual.mapAttributes != null:
		Datos.MapaID = GameStartNodo.MapaActual.mapAttributes.mapID
	if Jugador.movementController != null:
		Datos.CasillaJugador = Jugador.movementController.CasillaActual
		Datos.DireccionJugador = Jugador.movementController.DireccionActual
	Datos.NivelPisoJugador = Jugador.NvPiso
	if FechaInicio.is_empty():
		FechaInicio = ObtenerFechaActualFormateada()
	Datos.TiempoJugadoSegundos = TiempoJugado
	Datos.FechaInicio = FechaInicio
	Datos.FechaUltimoGuardado = ObtenerFechaActualFormateada()
	Datos.Flags = FlagsManager.ObtenerTodas().duplicate(true)
	Datos.Vars = VarsManager.ObtenerTodas().duplicate(true)
	var Err: Error = ResourceSaver.save(Datos, RUTA_GUARDADO)
	if Err != OK:
		push_error("SaveManager: Error al escribir archivo de guardado (%s)." % error_string(Err))
		return false
	return true


func CargarPartida() -> SaveData:
	var Datos: SaveData = ObtenerVistaPrevia()
	if Datos == null or Datos.Jugador == null:
		return null
	GameData.JugadorData = Datos.Jugador.duplicate(true)
	for Mon: Pokemon in GameData.JugadorData.charParty:
		if Mon != null:
			Mon.RecalcularStats(false)
	TiempoJugado = Datos.TiempoJugadoSegundos
	FechaInicio = Datos.FechaInicio
	FlagsManager.CargarTodas(Datos.Flags)
	VarsManager.CargarTodas(Datos.Vars)
	_ContadorTiempo = true
	return Datos

func FormatearTiempo(SegundosTotales: float) -> String:
	var TotalSeg: int = int(SegundosTotales)
	@warning_ignore("integer_division")
	var Horas: int = int(TotalSeg / 3600)
	@warning_ignore("integer_division")
	var Minutos: int = int((TotalSeg % 3600) / 60)
	return "%02d:%02d" % [Horas, Minutos]

func ObtenerFechaActualFormateada() -> String:
	var F: Dictionary = Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [F["year"], F["month"], F["day"]]
