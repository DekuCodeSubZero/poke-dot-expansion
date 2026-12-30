class_name EventScript
extends Node

enum MsgBoxType {
	DEFAULT = 0,
	NPC = 1,
	SIGN = 2,
	AUTOCLOSE = 3,
	NAME = 4,
	NPC_NAME = 5,
}
## Msgbox Type
const MSGBOX_DEFAULT = MsgBoxType.DEFAULT
const MSGBOX_NPC = MsgBoxType.NPC
const MSGBOX_SIGN = MsgBoxType.SIGN
const MSGBOX_AUTOCLOSE = MsgBoxType.AUTOCLOSE
const MSGBOX_NAME = MsgBoxType.NAME
const MSGBOX_NPC_NAME = MsgBoxType.NPC_NAME
## Movimientos
const FACE_DOWN = ObjEventMovement.ActionID.FACE_DOWN
const FACE_UP = ObjEventMovement.ActionID.FACE_UP
const FACE_LEFT = ObjEventMovement.ActionID.FACE_LEFT
const FACE_RIGHT = ObjEventMovement.ActionID.FACE_RIGHT
const WALK_DOWN = ObjEventMovement.ActionID.WALK_DOWN
const WALK_UP = ObjEventMovement.ActionID.WALK_UP
const WALK_LEFT = ObjEventMovement.ActionID.WALK_LEFT
const WALK_RIGHT = ObjEventMovement.ActionID.WALK_RIGHT
const RUN_DOWN = ObjEventMovement.ActionID.RUN_DOWN
const RUN_UP = ObjEventMovement.ActionID.RUN_UP
const RUN_LEFT = ObjEventMovement.ActionID.RUN_LEFT
const RUN_RIGHT = ObjEventMovement.ActionID.RUN_RIGHT
const WALK_IN_PLACE_DOWN = ObjEventMovement.ActionID.WALK_IN_PLACE_DOWN
const WALK_IN_PLACE_UP = ObjEventMovement.ActionID.WALK_IN_PLACE_UP
const WALK_IN_PLACE_LEFT = ObjEventMovement.ActionID.WALK_IN_PLACE_LEFT
const WALK_IN_PLACE_RIGHT = ObjEventMovement.ActionID.WALK_IN_PLACE_RIGHT
const DELAY_SHORT = ObjEventMovement.ActionID.DELAY_SHORT
const DELAY_MEDIUM = ObjEventMovement.ActionID.DELAY_MEDIUM
const DELAY_LONG = ObjEventMovement.ActionID.DELAY_LONG
## Climas
const WEATHER_NONE = WeatherID.ID.NONE
const WEATHER_RAIN = WeatherID.ID.RAIN
const WEATHER_HEAVY_RAIN = WeatherID.ID.HEAVY_RAIN
const WEATHER_STORM = WeatherID.ID.STORM
const WEATHER_SNOW = WeatherID.ID.SNOW
const WEATHER_HAIL = WeatherID.ID.HAIL
const WEATHER_BLIZZARD = WeatherID.ID.BLIZZARD
const WEATHER_SANDSTORM = WeatherID.ID.SANDSTORM
const WEATHER_FOG = WeatherID.ID.FOG
const WEATHER_SUN = WeatherID.ID.SUN

var Jugador: Player
var Objetivo: Entity
var EstadosBloqueados: Dictionary = {}
var _Finalizado: bool = false

func Ejecutar() -> void:
	pass

func IniciarEvento(player: Player, EntidadObjeto: Entity = null) -> void:
	Jugador = player
	Objetivo = EntidadObjeto
	_Finalizado = false
	await Ejecutar()
	if not _Finalizado:
		await end()

func lock() -> void:
	if is_instance_valid(Jugador) and Jugador.statesController != null:
		Jugador.statesController.CambiarEstado(StatesController.States.UI)
	if is_instance_valid(Objetivo) and Objetivo.statesController != null:
		Objetivo.statesController.CambiarEstado(StatesController.States.SCRIPT)

func release() -> void:
	if is_instance_valid(Jugador) and Jugador.statesController != null:
		Jugador.statesController.CambiarEstado(StatesController.States.IDLE)
	if is_instance_valid(Objetivo) and Objetivo.statesController != null:
		Objetivo.statesController.CambiarEstado(StatesController.States.IDLE)

func lockall() -> void:
	EstadosBloqueados.clear()
	var Mapa: GameMap = _ObtenerMapaActual()
	if Mapa == null:
		return
	if Jugador != null and Jugador.statesController != null:
		EstadosBloqueados[Jugador] = Jugador.statesController.EstadoActual
		Jugador.statesController.CambiarEstado(StatesController.States.UI)
	for Nodo: Node2D in Mapa.ObtenerObjEvents():
		var Entidad: Entity = Nodo as Entity
		if Entidad == null or Entidad == Jugador:
			continue
		if Entidad.statesController == null:
			continue
		EstadosBloqueados[Entidad] = Entidad.statesController.EstadoActual
		Entidad.statesController.CambiarEstado(StatesController.States.SCRIPT)

func releaseall() -> void:
	# La clave se lee como Variant: tipar el bucle (Entity) falla si la entidad ya fue liberada.
	for Clave: Variant in EstadosBloqueados.keys():
		if not is_instance_valid(Clave):
			continue
		var Entidad: Entity = Clave as Entity
		if Entidad == null or Entidad.statesController == null:
			continue
		var EstadoAnterior: StatesController.States = EstadosBloqueados[Entidad]
		if EstadoAnterior == StatesController.States.SCRIPT \
				or EstadoAnterior == StatesController.States.UI:
			EstadoAnterior = StatesController.States.IDLE
		Entidad.statesController.CambiarEstado(EstadoAnterior)
	EstadosBloqueados.clear()

func end() -> void:
	if _Finalizado:
		return
	_Finalizado = true
	await closemessage()
	if not EstadosBloqueados.is_empty():
		releaseall()
	else:
		release()

func _ObtenerMapaActual() -> GameMap:
	if is_instance_valid(Jugador):
		var Padre: Node = Jugador.get_parent()
		if Padre != null:
			var Mapa: GameMap = Padre.get_parent() as GameMap
			if Mapa != null:
				return Mapa
	var Inicio: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
	if Inicio != null and is_instance_valid(Inicio.MapaActual):
		return Inicio.MapaActual
	return get_tree().get_first_node_in_group("game_map") as GameMap

# --- Comandos de Diálogo y Audio ---
func msgbox(Texto: Variant, Tipo: MsgBoxType = MsgBoxType.DEFAULT, NombreManual: String = "") -> void:
	var Nombre: String = ""
	var AutoCerrar: bool = false
	match Tipo:
		MsgBoxType.NPC:
			faceplayer()
		MsgBoxType.SIGN:
			lock()
		MsgBoxType.AUTOCLOSE:
			AutoCerrar = true
		MsgBoxType.NAME:
			Nombre = _ResolverNombreHablante(NombreManual)
		MsgBoxType.NPC_NAME:
			faceplayer()
			Nombre = _ResolverNombreHablante(NombreManual)
	await DialogueBox.MostrarDialogo(Texto, Nombre, AutoCerrar)

func closemessage() -> void:
	if DialogueBox.visible or DialogueBox.EstaActivo():
		await DialogueBox.CerrarCaja()

func playse(ID: MusicID.SoundEffectID) -> void:
	MusicManager.ReproducirSe(ID)

func playme(ID: MusicID.MusicEffectID, Esperar: bool = true) -> void:
	MusicManager.ReproducirEfectoMusical(ID)
	if Esperar and MusicManager.Me != null and MusicManager.Me.playing:
		await MusicManager.Me.finished

func playbgm(ID: MusicID.MapMusicID) -> void:
	MusicManager.ReproducirMapa(ID)

func restorebgm() -> void:
	var Mapa: GameMap = _ObtenerMapaActual()
	if Mapa != null and Mapa.mapAttributes != null:
		MusicManager.ReproducirMapa(Mapa.mapAttributes.mapMusic)

func wait(Segundos: float) -> void:
	await get_tree().create_timer(Segundos).timeout

func yesnobox(Pregunta: Variant, Tipo: MsgBoxType = MsgBoxType.DEFAULT, NombreManual: String = "", DefaultNo: bool = false) -> bool:
	var Nombre: String = ""
	if Tipo == MsgBoxType.NPC or Tipo == MsgBoxType.NPC_NAME:
		faceplayer()
	if Tipo == MsgBoxType.NAME or Tipo == MsgBoxType.NPC_NAME:
		Nombre = _ResolverNombreHablante(NombreManual)
	await DialogueBox.MostrarDialogo(Pregunta, Nombre, false, true)
	var Eleccion: int = await Multichoice.MostrarOpciones(["Si", "No"], true, 1 if DefaultNo else 0)
	await DialogueBox.CerrarCaja()
	var Acepto: bool = (Eleccion == 0)
	setvar(VarsID.ID.VAR_RESULT, 1 if Acepto else 0)
	return Acepto

func multichoice(Opciones: Array, PermitirCancelar: bool = true, IndiceInicial: int = 0) -> int:
	var Indice: int = await Multichoice.MostrarOpciones(Opciones, PermitirCancelar, IndiceInicial)
	if DialogueBox.visible:
		await DialogueBox.CerrarCaja()
	setvar(VarsID.ID.VAR_RESULT, Indice)
	return Indice

func msgboxmultichoice(Texto: String, Opciones: Array, PermitirCancelar: bool = true, IndiceInicial: int = 0) -> int:
	# El texto queda abierto: la A elige la opción, no cierra además el diálogo.
	await DialogueBox.MostrarDialogo(Texto, "", false, true)
	var Indice: int = await Multichoice.MostrarOpciones(Opciones, PermitirCancelar, IndiceInicial)
	if DialogueBox.visible:
		await DialogueBox.CerrarCaja()
	setvar(VarsID.ID.VAR_RESULT, Indice)
	return Indice

func _ResolverNombreHablante(NombreManual: String) -> String:
	if not NombreManual.strip_edges().is_empty():
		return NombreManual
	if is_instance_valid(Objetivo) and Objetivo.character != null:
		return Objetivo.character.charName
	return ""

# --- Comandos de Movimiento y Giro ---
func faceplayer() -> void:
	if Jugador != null and Objetivo != null and Objetivo.movementController != null and Jugador.movementController != null:
		turn(Objetivo, -Jugador.movementController.DireccionActual)

func turn(Entidad: Entity, Dir: Variant) -> void:
	var VecDir: Vector2 = _ResolverDireccion(Dir)
	if Entidad != null and Entidad.movementController != null and VecDir != Vector2.ZERO:
		Entidad.movementController.DireccionActual = VecDir
		if Entidad.animController != null:
			Entidad.animController.AplicarAnimacion(Entidad, false)

func applymovement(Entidad: Entity, Acciones: Array[ObjEventMovement.ActionID]) -> void:
	if Entidad == null or Entidad.movementBehaviour == null or Entidad.statesController == null:
		return
	# Un NPC oculto no procesa física: la secuencia no terminaría nunca.
	if Entidad is Npc and not Entidad.visible:
		return
	var EstadoAnterior: StatesController.States = Entidad.statesController.EstadoActual
	Entidad.statesController.CambiarEstado(StatesController.States.SCRIPT)
	await Entidad.movementBehaviour.EjecutarSecuencia(Entidad, Acciones)
	if is_instance_valid(Entidad):
		Entidad.statesController.CambiarEstado(EstadoAnterior)

func _ResolverDireccion(Dir: Variant) -> Vector2:
	if Dir is Vector2:
		return Dir
	if Dir is String:
		match (Dir as String).to_lower().strip_edges():
			"up", "arriba": return Vector2.UP
			"down", "abajo": return Vector2.DOWN
			"left", "izquierda": return Vector2.LEFT
			"right", "derecha": return Vector2.RIGHT
	return Vector2.ZERO

# --- Comandos de Mundo y Progreso ---
func warp(MapaID: MapSection.mapID, Casilla: Vector2i, ConFade: bool = true) -> void:
	var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
	if GameStartNodo == null:
		return
	if ConFade:
		await FadeScreen.FadeOut(0.35)
	await GameStartNodo.CargarMapa(MapaID, Vector2(Casilla) * Globals.TILE_SIZE)
	if ConFade:
		await FadeScreen.FadeIn(0.35)

## Cambia el clima: setweather(WEATHER_RAIN, 7). Siempre se aplica (Forzar), aunque ya esté
## ese clima. Con Fade en false cambia de golpe, y con Esperar en true el evento espera a que
## termine el fundido (await setweather(...)). Dura hasta que se carga otro mapa, que aplica
## el suyo, o hasta resetweather().
func setweather(ClimaID: WeatherID.ID, Intensidad: int = 5, Fade: bool = true, Esperar: bool = false) -> void:
	if ClimaID != WeatherID.ID.NONE and Intensidad <= 0:
		Intensidad = WeatherController.INTENSIDAD_DEFECTO
	WeatherManager.AplicarWeather(ClimaID, Intensidad, Fade, true)
	if Esperar and WeatherManager.EsTransicion():
		await WeatherManager.TransicionTerminada

## Regresa al clima que define el MapAttributes del mapa actual.
func resetweather(Fade: bool = true, Esperar: bool = false) -> void:
	var Mapa: GameMap = _ObtenerMapaActual()
	if Mapa == null or Mapa.mapAttributes == null or Mapa.weatherController == null:
		return
	Mapa.weatherController.Aplicar(Mapa.mapAttributes, Fade)
	if Esperar and WeatherManager.EsTransicion():
		await WeatherManager.TransicionTerminada

func givemoney(Cantidad: int) -> void:
	if Jugador != null and Jugador.character != null:
		Jugador.character.charMoney = maxi(0, Jugador.character.charMoney + Cantidad)

## Fundido de pantalla: Oscurecer = true (FadeOut), false (FadeIn).
func fadescreen(Oscurecer: bool, Duracion: float = 0.268, ColorFade: Color = Color.BLACK) -> void:
	if Oscurecer:
		await FadeScreen.FadeOut(Duracion, ColorFade)
	else:
		await FadeScreen.FadeIn(Duracion)

## Flags
func setflag(ID: FlagsID.ID) -> void:
	FlagsManager.SetFlag(ID)

func clearflag(ID: FlagsID.ID) -> void:
	FlagsManager.ClearFlag(ID)

func checkflag(ID: FlagsID.ID) -> bool:
	return FlagsManager.CheckFlag(ID)

## Vars
func setvar(ID: VarsID.ID, Valor: int) -> void:
	VarsManager.SetVar(ID, Valor)

func addvar(ID: VarsID.ID, Cantidad: int) -> void:
	VarsManager.AddVar(ID, Cantidad)

func getvar(ID: VarsID.ID) -> int:
	return VarsManager.GetVar(ID)

func getnpc(IDoNombre: String) -> Npc:
	var Mapa: GameMap = _ObtenerMapaActual()
	if Mapa == null:
		return null
	for Nodo: Node2D in Mapa.ObtenerObjEvents():
		if Nodo is Npc:
			var npc: Npc = Nodo as Npc
			if (npc.LocalID != &"" and str(npc.LocalID) == IDoNombre) or npc.name == IDoNombre:
				return npc
	return null

func setobjectxy(Entidad: Entity, Casilla: Vector2i, Direccion: Variant = null) -> void:
	if Entidad == null:
		return
	Entidad.position = Vector2(Casilla) * Globals.TILE_SIZE
	if Entidad.movementController != null:
		Entidad.movementController.SincronizarCasilla(Entidad.position, Entidad)
	if Direccion != null:
		turn(Entidad, Direccion)



