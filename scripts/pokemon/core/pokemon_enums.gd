class_name PokemonEnums
extends RefCounted

const MON_MALE: int = 0
const MON_FEMALE: int = 254
const MON_GENDERLESS: int = 255

enum TypeID {
	TYPE_NONE = 0,
	TYPE_NORMAL = 1,
	TYPE_FIGHTING = 2,
	TYPE_FLYING = 3,
	TYPE_POISON = 4,
	TYPE_GROUND = 5,
	TYPE_ROCK = 6,
	TYPE_BUG = 7,
	TYPE_GHOST = 8,
	TYPE_STEEL = 9,
	TYPE_MYSTERY = 10,
	TYPE_FIRE = 11,
	TYPE_WATER = 12,
	TYPE_GRASS = 13,
	TYPE_ELECTRIC = 14,
	TYPE_PSYCHIC = 15,
	TYPE_ICE = 16,
	TYPE_DRAGON = 17,
	TYPE_DARK = 18,
	TYPE_FAIRY = 19,
	TYPE_STELLAR = 20,
}

enum statID {
	STAT_HP = 0,
	STAT_ATK = 1,
	STAT_DEF = 2,
	STAT_SPEED = 3,
	STAT_SPATK = 4,
	STAT_SPDEF = 5,
}

enum NatureID {
	NATURE_HARDY = 0,
	NATURE_LONELY = 1,
	NATURE_BRAVE = 2,
	NATURE_ADAMANT = 3,
	NATURE_NAUGHTY = 4,
	NATURE_BOLD = 5,
	NATURE_DOCILE = 6,
	NATURE_RELAXED = 7,
	NATURE_IMPISH = 8,
	NATURE_LAX = 9,
	NATURE_TIMID = 10,
	NATURE_HASTY = 11,
	NATURE_SERIOUS = 12,
	NATURE_JOLLY = 13,
	NATURE_NAIVE = 14,
	NATURE_MODEST = 15,
	NATURE_MILD = 16,
	NATURE_QUIET = 17,
	NATURE_BASHFUL = 18,
	NATURE_RASH = 19,
	NATURE_CALM = 20,
	NATURE_GENTLE = 21,
	NATURE_SASSY = 22,
	NATURE_CAREFUL = 23,
	NATURE_QUIRKY = 24,
}

enum GrowthRateID {
	GROWTH_MEDIUM_FAST = 0,
	GROWTH_ERRATIC = 1,
	GROWTH_FLUCTUATING = 2,
	GROWTH_MEDIUM_SLOW = 3,
	GROWTH_FAST = 4,
	GROWTH_SLOW = 5,
}

enum EggGroupID {
	EGG_GROUP_NONE = 0,
	EGG_GROUP_MONSTER = 1,
	EGG_GROUP_WATER_1 = 2,
	EGG_GROUP_BUG = 3,
	EGG_GROUP_FLYING = 4,
	EGG_GROUP_FIELD = 5,
	EGG_GROUP_FAIRY = 6,
	EGG_GROUP_GRASS = 7,
	EGG_GROUP_HUMAN_LIKE = 8,
	EGG_GROUP_WATER_3 = 9,
	EGG_GROUP_MINERAL = 10,
	EGG_GROUP_AMORPHOUS = 11,
	EGG_GROUP_WATER_2 = 12,
	EGG_GROUP_DITTO = 13,
	EGG_GROUP_DRAGON = 14,
	EGG_GROUP_NO_EGGS_DISCOVERED = 15,
}

enum EvolutionMethod {
	NONE = 0,                # Offspring que no puede evolucionar (formas regionales)  
	LEVEL = 1,               # Alcanza un nivel  
	TRADE = 2,               # Intercambio  
	ITEM = 3,                # Usar objeto (piedras)  
	SPLIT_FROM_EVO = 4,      # Se genera un clon al evolucionar otro (Shedinja)  
	SCRIPT_TRIGGER = 5,      # Trigger de overworld  
	LEVEL_BATTLE_ONLY = 6,   # Subir de nivel, solo en batalla (Tandemaus)  
	BATTLE_END = 7,          # Al terminar combate  
	SPIN = 8,                # Girar en el overworld (Milcery)  
}

enum EvolutionCondition {
	NONE = 0,
	GENDER_MALE = 1,
	GENDER_FEMALE = 2,
	TIME_DAY = 3,
	TIME_NIGHT = 4,
	TIME_DUSK = 5,
	FRIENDSHIP_MIN = 6,        # arg1 = umbral  
	HELD_ITEM = 7,             # arg1 = item id  
	KNOWS_MOVE = 8,            # arg1 = move id  
	KNOWS_MOVE_TYPE = 9,       # arg1 = type id  
	LOCATION = 10,              # arg1 = map/zone id  
	IN_REGION = 11,             # arg1 = region id  
	NOT_IN_REGION = 12,  
	WEATHER = 13,               # arg1 = weather id  
	LEVEL_UP_IN_BATTLE = 14,  
	TRADE_FOR_SPECIES = 15,     # arg1 = species id (Karrablast <-> Shelmet)  
	TRADE_WITH_ITEM = 16,       # arg1 = item id  
	STAT_ATK_GT_DEF = 17,       # Hitmonlee  
	STAT_ATK_LT_DEF = 18,       # Hitmonchan  
	STAT_ATK_EQ_DEF = 19,       # Hitmontop  
	BEAUTY_MIN = 20,            # arg1 = umbral (Feebas)  
	CRITICAL_HITS_IN_BATTLE = 21, # arg1 = cantidad (Sirfetch'd)  
	DAMAGE_TAKEN = 22,          # arg1 = cantidad (Galarian Yamask)  
	USE_MOVE_TIMES = 23,        # arg1 = move id, arg2 = veces (Bisharp->Kingambit style)  
	SPIN_DIRECTION = 24,        # arg1 = dirección, arg2 = duración  
	ITEM_IS_TYPE = 25,          # arg1 = type id (piedras genéricas)  
	RANDOM = 26,                # arg1 = probabilidad / personalidad (Wurmple)  
	AMBIENT_TERASTAL = 27,      # condiciones especiales}
}

enum BodyColor {
	BODY_COLOR_RED = 0,
	BODY_COLOR_BLUE = 1,
	BODY_COLOR_YELLOW = 2,
	BODY_COLOR_GREEN = 3,
	BODY_COLOR_BLACK = 4,
	BODY_COLOR_BROWN = 5,
	BODY_COLOR_PURPLE = 6,
	BODY_COLOR_GRAY = 7,
	BODY_COLOR_WHITE = 8,
	BODY_COLOR_PINK = 9,
}

enum JumpType {
	PKMN_JUMP_TYPE_NONE = 0,
	PKMN_JUMP_TYPE_NORMAL = 1,
	PKMN_JUMP_TYPE_FAST = 2,
	PKMN_JUMP_TYPE_SLOW = 3,
}

enum EggID {
	EGG_NONE = 0,
	EGG_NORMAL = 1,
	EGG_MANAPHY = 2,
}


enum StatusID {
	STATUS_NONE = 0,
	STATUS_SLEEP = 1,
	STATUS_POISON = 2,
	STATUS_BURN = 3,
	STATUS_FREEZE = 4,
	STATUS_PARALYSIS = 5,
	STATUS_TOXIC = 6,
	STATUS_FROSTBITE = 7,
}

enum EnemyMonShadow {
	S,
	M,
	L,
	XL
}
