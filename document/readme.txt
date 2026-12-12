Poke-Dot-Expansion:
	es un proyecto hecho en Godot 4.8 (renderer GL Compatibility) que busca
	recrear en 2D la experiencia de un juego Pokémon al estilo de la GBA,
	tomando como referencia la organización de pokeemerald (ids con prefijo,
	tilesets primary y secondary, capas de mapa, scripts de evento con comandos
	como msgbox, applymovement y setflag). Todo se hace a mano y cada sistema
	que se termina se documenta en la carpeta document/, el estado de lo que ya
	funciona y lo que falta está en document/estado.txt.

Como correrlo:
	abrir el proyecto con Godot 4.8 y ejecutarlo con F5: la escena principal
	(run/main_scene en project.godot) es scenes/game/game_start.tscn. El mapa
	inicial y la casilla de inicio se cambian desde los exports MapaInicial y
	Spawn del nodo GameStart. El juego se dibuja a 480x320 y la ventana abre al
	doble (960x640, window_width_override y window_height_override).

Estructura de carpetas:
	default_bus_layout.tres      buses de audio Music y SFX
	project.godot
	data/
		font/                    fuentes (power green)
		resources/obj_event/     SpriteFrames compartidos (npc_anim.tres)
		resources/map/collision/ TileSet de colisiones y niveles (collision.tres)
		resources/map/tileset/   TileSet de los tiles del mapa (outside.tres)
	document/                    esta documentación
	graphics/
		obj_event/               spritesheets de personajes y sombras
		tileset/                 primary, secondary y collisions
		ui/                      cartel del mapa (map_popup) y cursor (sel_arrow)
		window_skin/             cajas de diálogo y de opciones
		weather/                 texturas del clima y de las nubes
	scenes/
		entities/                escenas del Player y del Npc
		game/                    game_start.tscn (escena principal)
		map/                     map_base.tscn y un mapa por carpeta
		ui/                      map_popup, dialogue_box y multichoice (autoloads)
	scripts/
		globals.gd               Globals (constantes compartidas)
		core/music/              MusicID y MusicManager
		core/event_script/       EventScript
		core/fade_screen/        FadeScreen
		core/flags/ core/vars/   FlagsID, FlagsManager, VarsID y VarsManager
		entities/                Entity, ObjEvents y ObjEventMovement
		entities/controllers/    controladores de movimiento, animación, gráficos,
		                         colisión, estados y comportamiento
		entities/player/ npc/    Player y Npc
		entities/resources/      CharacterGame, PlayerData y NpcData
		game/                    GameStart
		map/                     GameMap, MapAttributes, MapConnection, MapScripts,
		                         MapFrameScript y MapCloud
		map/controllers/         controladores del mapa (música, cartel, borde,
		                         conexiones y rayos solares)
		map/resources/           MapSection
		map/trigger/             WarpEvent, CoordEvent y SignEvent
		map/weather/             clima y rayos solares (WeatherID, WeatherData,
		                         WeatherCatalog, WeatherController, WeatherManager,
		                         WeatherRenderer y SunbeamManager)
		ui/                      DialogueBox, Multichoice y MapPopup
	sfx/
		bgm/  me/  se/           audio en .ogg

Flujo general:
	1) GameStart._ready se agrega al grupo game_start, convierte el export
	Spawn de casillas a píxeles y llama a CargarMapa.

	2) CargarMapa busca la escena del mapa en MapSection.mapScene, comprueba
	que exista y sea un GameMap, y solo entonces libera el mapa anterior,
	instancia el nuevo dentro de MapContainer y ahí el mapa corre su _ready
	(GameMap): se agrega al grupo game_map, oculta su capa de colisión e
	inicializa sus controladores en orden: MusicController (música con
	MusicManager), PopupController (cartel con el nombre del mapa, MapPopup, si
	el mapa lo pide), BorderController (borde), ConnectionController (vecinos
	visibles), WeatherController (clima con WeatherManager) y SunbeamController
	(rayos solares), y al final avisa a MapCloud si el mapa es exterior.

	3) El Player se mueve al nodo EventObj del mapa, se coloca en el punto de
	inicio, sincroniza su casilla y su nivel de piso y se corren los scripts
	del mapa (onTransition y onWarpIntoMapTable de su MapScripts).

	4) En cada physics frame el Player lee el input y se lo pasa a su
	StatesController, que decide el estado (quieto, girando, caminando o
	chocando) y llama a MovementController para calcular la nueva posición
	(antes de iniciar cada paso le pregunta a CollisionController si la casilla
	de destino está libre, tanto de otras entidades como de la capa
	Behaviour/Collision del mapa), a la Entity para el gráfico que corresponde
	(normal o de correr) y a AnimController para la animación.

	5) Cuando el Player termina un paso revisa los triggers de su mapa: los
	WarpEvent de tipo AL_PISAR, los CoordEvent y si salió del mapa por una
	conexión. Con buttonA examina lo que tiene enfrente: un Npc o un SignEvent.

	6) Los Npc que ya estaban en EventObj corren su propio physics frame:
	MovementBehaviourController decide hacia dónde mirar o caminar según el
	npcBehaviour de su NpcData y le pasa la dirección a su StatesController,
	que usa los mismos controladores que el Player.

	7) Hablar con un Npc, examinar un cartel, pisar un CoordEvent o cargar un
	mapa con MapScripts llegan a GameStart.EjecutarEvento, que instancia el
	script (una subclase de EventScript) y corre sus comandos: cajas de diálogo
	(DialogueBox y Multichoice), movimiento de entidades, flags y variables,
	clima, música y warps con fundido (FadeScreen).

	8) Cuando el Player termina un paso fuera de su mapa, dentro de una
	conexión (MapConnection), el ConnectionController le pide a GameStart que
	cargue el mapa vecino con CargarMapa y el Player queda en la casilla
	equivalente. Un WarpEvent usa GameStart.EjecutarWarp, que hace lo mismo con
	un fundido a negro y coloca al Player en el warp de llegada.

Documentos:
	gamestart.txt (GameStart), global.txt (Globals, pantalla, input y
	autoloads), core/musicmanager.txt (MusicManager), core/musicid.txt
	(MusicID), core/eventscript.txt (EventScript y sus comandos),
	core/flags_vars.txt (flags y variables), core/fadescreen.txt (FadeScreen),
	ui/dialogue.txt (DialogueBox y Multichoice),
	entities/controllers/controllers.txt (Movement, Anim, Graphics, Collision y
	Movement Behaviour Controller, Entity, Player y Npc),
	entities/controllers/states.txt (StatesController),
	entities/controllers/collision.txt (capa de colisión, niveles de piso y
	colisión con vecinos), map/gamemap.txt (GameMap), map/mapcontrollers.txt
	(controladores del mapa: música, cartel, borde y rayos solares),
	map/conexiones.txt (MapConnection, ConnectionController y cambio de mapa),
	map/triggers.txt (WarpEvent, CoordEvent, SignEvent y MapScripts),
	map/weather.txt (clima, nubes, rayos solares y setweather),
	map/mapattributes.txt (MapAttributes y MapSection), map/mappopup.txt
	(MapPopup), resources/resources.txt (CharacterGame, PlayerData, NpcData,
	ObjEvents y ObjEventMovement, incluye como agregar un personaje), guias.txt
	(como agregar un mapa, conectar dos mapas, audio, un NPC, un gráfico de
	correr, un diálogo, un cartel, un warp y flags o variables),
	convenciones.txt (reglas de nombres y de enums) y estado.txt (que funciona
	y que falta).
