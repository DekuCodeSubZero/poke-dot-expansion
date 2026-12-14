class_name TileBehaviour
extends RefCounted

enum BehaviourID {
	MB_NORMAL = 0,
	MB_TALL_GRASS = 1,
	MB_LONG_GRASS = 2,
	MB_SHORT_GRASS = 3,
	MB_CAVE = 4,
	MB_INDOOR_ENCOUNTER = 5,
	MB_NO_RUNNING = 6,

	MB_WATER = 10,
	MB_DEEP_WATER = 11,
	MB_WATERFALL = 12,
	MB_SHALLOW_WATER = 13,
	MB_SAND = 14,
	MB_DEEP_SAND = 15,
	MB_ASHGRASS = 16,
	MB_ROCK_CLIMB = 17,
	MB_BERRY_TREE_SOIL = 18,

	MB_JUMP_DOWN = 20,
	MB_JUMP_UP = 21,
	MB_JUMP_LEFT = 22,
	MB_JUMP_RIGHT = 23,

	MB_ICE = 30,
	MB_THIN_ICE = 31,
	MB_CRACKED_FLOOR = 32,
	MB_STRENGTH_BUTTON = 33,
	MB_MUDDY_SLOPE = 34,
	MB_SPIN_DOWN = 35,
	MB_SPIN_UP = 36,
	MB_SPIN_LEFT = 37,
	MB_SPIN_RIGHT = 38,
	MB_STOP_SPINNING = 39,
	MB_WALK_DOWN = 40,
	MB_WALK_UP = 41,
	MB_WALK_LEFT = 42,
	MB_WALK_RIGHT = 43,
	MB_STAIRS_RIGHT_LOWER = 44,
	MB_STAIRS_RIGHT_UPPER = 45,
	MB_STAIRS_LEFT_LOWER = 46,
	MB_STAIRS_LEFT_UPPER = 47,

	MB_PC = 50,
	MB_TELEVISION = 51,
	MB_BOOKSHELF = 52,
	MB_SHOP_SHELF = 53,
	MB_TRASH_CAN = 54,
	MB_REGION_MAP = 55,
	MB_POKEMON_CENTER_SIGN = 56,
	MB_POKEMART_SIGN = 57,
}

const BEHAVIOUR_SCRIPTS: Dictionary = {
	BehaviourID.MB_JUMP_DOWN: "res://scripts/map/behaviour/ledge_behavior.gd",
	BehaviourID.MB_JUMP_UP: "res://scripts/map/behaviour/ledge_behavior.gd",
	BehaviourID.MB_JUMP_LEFT: "res://scripts/map/behaviour/ledge_behavior.gd",
	BehaviourID.MB_JUMP_RIGHT: "res://scripts/map/behaviour/ledge_behavior.gd",
	BehaviourID.MB_STAIRS_RIGHT_LOWER: "res://scripts/map/behaviour/stairs_behavior.gd",
	BehaviourID.MB_STAIRS_RIGHT_UPPER: "res://scripts/map/behaviour/stairs_behavior.gd",
	BehaviourID.MB_STAIRS_LEFT_LOWER: "res://scripts/map/behaviour/stairs_behavior.gd",
	BehaviourID.MB_STAIRS_LEFT_UPPER: "res://scripts/map/behaviour/stairs_behavior.gd",
}


static var _Instancias: Dictionary = {}

static func ObtenerHandler(ID: BehaviourID) -> BaseTileBehavior:
	var Ruta: String = BEHAVIOUR_SCRIPTS.get(ID, "")
	if Ruta.is_empty():
		return null
	if not _Instancias.has(Ruta):
		var Clase: GDScript = load(Ruta) as GDScript
		if Clase == null:
			return null
		_Instancias[Ruta] = Clase.new()
	return _Instancias[Ruta] as BaseTileBehavior
