Poke-Dot-Expansion:
	es un proyecto hecho en Godot 4.7 (renderer GL Compatibility) que busca
	recrear en 2D la experiencia de un juego Pokémon al estilo de la GBA,
	tomando como referencia la organización de pokeemerald (ids con prefijo,
	tilesets primary y secondary, capas de mapa). Todo se hace a mano y cada
	sistema que se termina se documenta en la carpeta document/, el estado de lo
	que ya funciona y lo que falta está en document/estado.txt.

Como correrlo:
	abrir el proyecto con Godot 4.7, abrir la escena scenes/game/game_start.tscn
	y ejecutarla con F6 (ejecutar escena actual). Todavía no hay una escena
	principal definida en project.godot, por eso F5 pregunta cuál usar, si se
	elige game_start.tscn queda guardada. El mapa inicial y la casilla de inicio
	se cambian desde los exports MapaInicial y Spawn del nodo GameStart.

Estructura de carpetas:
	default_bus_layout.tres      buses de audio Music y SFX
	project.godot
	data/
		font/                    fuentes
		resources/obj_event/     SpriteFrames compartidos (npc_anim.tres)
		resources/map/collision/ TileSet de colisiones y niveles (collision.tres)
		resources/map/tileset/   TileSet de los tiles del mapa (outside.tres)
	document/                    esta documentación
	graphics/
		obj_event/               spritesheets de personajes y sombras
		tileset/                 primary, secondary y collisions
		ui/map_popup/            imágenes del cartel del mapa
		weather/                 texturas del clima y de las nubes
	scenes/
		entities/                escenas del Player y del Npc
		game/                    game_start.tscn
		map/                     map_base.tscn y un mapa por carpeta
		ui/map_popup/            escena del cartel (autoload MapPopup)
	scripts/
		core/music/              MusicID y MusicManager
		core/event_script/       EventScript
		entities/                Entity, controladores, Player, Npc, recursos y
								 catálogos (ObjEvents y ObjEventMovement)
		game/                    GameStart
		map/                     GameMap, MapAttributes, MapConnection y MapCloud
		map/controllers/         controladores del mapa (música, cartel, borde
								 y conexiones)
		map/resources/           MapSection
		map/weather/             clima (WeatherID, WeatherData, WeatherCatalog,
								 WeatherController, WeatherManager, WeatherRenderer y SunBeam)
		ui/map_popup/            MapPopup
	sfx/
		bgm/  me/  se/           audio en .ogg

Flujo general:
	1) GameStart._ready convierte el export Spawn de casillas a píxeles y llama a
	CargarMapa.
	2) CargarMapa busca la escena del mapa en MapSection.mapScene, la instancia
	dentro de MapContainer y ahí el mapa corre su _ready (GameMap), que
	inicializa sus controladores en orden: MusicController (música con
	MusicManager), PopupController (cartel con el nombre del mapa, MapPopup, si
	el mapa lo pide), BorderController (borde), ConnectionController (vecinos
	visibles) y WeatherController (clima con WeatherManager).
	3) El Player se mueve al nodo EventObj del mapa, se coloca en el punto de
	inicio y sincroniza su casilla y su nivel de piso.
	4) En cada physics frame el Player lee el input y se lo pasa a su
	StatesController, que decide el estado (quieto, girando, caminando o chocando)
	y llama a MovementController para calcular la nueva posición (antes de iniciar
	cada paso le pregunta a CollisionController si la casilla de destino está
	libre, tanto de otras entidades como de la capa Behaviour/Collision del mapa),
	a la Entity para el gráfico que corresponde (normal o de correr) y a
	AnimController para la animación.
	5) Los Npc que ya estaban en EventObj corren su propio physics frame:
	NpcController decide hacia dónde mirar o caminar según el npcBehaviour de su
	NpcData y le pasa la dirección a su StatesController, que usa los mismos
	controladores que el Player.
	6) Cuando el Player termina un paso fuera de su mapa, dentro de una
	conexión (MapConnection), el ConnectionController le pide a GameStart que
	cargue el mapa vecino con CargarMapa y el Player queda en la casilla
	equivalente. Es el mismo camino del paso 2.

Documentos:
	gamestart.txt (GameStart), global.txt (Globals, pantalla, input y
	autoloads), core/musicmanager.txt (MusicManager), core/musicid.txt
	(MusicID), entities/controllers/controllers.txt (Movement, Anim, Graphics y
	Collision Controller, NpcController, Entity, Player y Npc),
	entities/controllers/states.txt (StatesController),
	entities/controllers/collision.txt (capa de colisión, niveles de piso y
	colisión con vecinos), map/gamemap.txt (GameMap), map/mapcontrollers.txt
	(controladores del mapa: música, cartel y borde), map/conexiones.txt
	(MapConnection, ConnectionController y cambio de mapa), map/weather.txt
	(clima y nubes), map/mapattributes.txt (MapAttributes y MapSection),
	resources/resources.txt (CharacterGame, PlayerData, NpcData, ObjEvents y
	ObjEventMovement, incluye como agregar un personaje), map/mappopup.txt
	(MapPopup), guias.txt (como agregar un mapa, conectar dos mapas, audio, un
	NPC y un gráfico de correr), convenciones.txt (reglas de nombres y de
	enums) y estado.txt (que funciona y que falta). 
	core/eventscript.txt (EventScript), map/weather.txt (clima, nubes y
	setweather),
