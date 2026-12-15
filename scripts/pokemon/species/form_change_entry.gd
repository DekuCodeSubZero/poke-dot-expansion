@tool
class_name FormChangeEntry
extends Resource

enum Method {
	FORM_CHANGE_NONE = 0,
	FORM_CHANGE_ITEM_HOLD = 1,
	FORM_CHANGE_ITEM_USE = 2,
	FORM_CHANGE_MOVE = 3,
	FORM_CHANGE_WITHDRAW = 4,
	FORM_CHANGE_FAINT = 5,
	FORM_CHANGE_BEGIN_BATTLE = 6,
	FORM_CHANGE_END_BATTLE = 7,
	FORM_CHANGE_END_BATTLE_ENVIRONMENT = 8,
	FORM_CHANGE_BATTLE_SWITCH_OUT = 9,
	FORM_CHANGE_BATTLE_SWITCH_IN = 10,
	FORM_CHANGE_BATTLE_HP_PERCENT_TURN_END = 11,
	FORM_CHANGE_BATTLE_HP_PERCENT_SEND_OUT = 12,
	FORM_CHANGE_BATTLE_HP_PERCENT_DURING_MOVE = 13,
	FORM_CHANGE_BATTLE_MEGA_EVOLUTION_ITEM = 14,
	FORM_CHANGE_BATTLE_MEGA_EVOLUTION_MOVE = 15,
	FORM_CHANGE_BATTLE_PRIMAL_REVERSION = 16,
	FORM_CHANGE_BATTLE_WEATHER = 17,
	FORM_CHANGE_BATTLE_TURN_END = 18,
	FORM_CHANGE_BATTLE_ULTRA_BURST = 19,
	FORM_CHANGE_BATTLE_GIGANTAMAX = 20,
	FORM_CHANGE_TIME_OF_DAY = 21,
	FORM_CHANGE_ITEM_USE_MULTICHOICE = 22,
	FORM_CHANGE_STATUS = 23,
	FORM_CHANGE_BATTLE_HIT_BY_MOVE_CATEGORY = 24,
	FORM_CHANGE_BATTLE_HIT_BY_CONFUSION_SELF_DMG = 25,
	FORM_CHANGE_BATTLE_TERASTALLIZATION = 26,
	FORM_CHANGE_DAYS_PASSED = 27,
	FORM_CHANGE_BATTLE_BEFORE_MOVE = 28,
	FORM_CHANGE_BATTLE_AFTER_MOVE = 29,
	FORM_CHANGE_BATTLE_BOND = 30,
	FORM_CHANGE_BATTLE_BEFORE_MOVE_CATEGORY = 31,
	FORM_CHANGE_OVERWORLD_WEATHER = 32,
	FORM_CHANGE_DEPOSIT = 33,
	FORM_CHANGE_BEGIN_WILD_ENCOUNTER = 34,

	FORM_CHANGE_MEGA_EVOLUTION = FORM_CHANGE_BATTLE_MEGA_EVOLUTION_ITEM,
	FORM_CHANGE_PRIMAL_REVERSION = FORM_CHANGE_BATTLE_PRIMAL_REVERSION,
	FORM_CHANGE_ULTRA_BURST = FORM_CHANGE_BATTLE_ULTRA_BURST,
	FORM_CHANGE_GIGANTAMAX = FORM_CHANGE_BATTLE_GIGANTAMAX,
	FORM_CHANGE_TERASTALLIZATION = FORM_CHANGE_BATTLE_TERASTALLIZATION,
}

enum HPCompare {
	NONE = 0,
	HP_HIGHER_THAN = 1,
	HP_LOWER_EQ_THAN = 2,
}

enum MoveLearnArg {
	NONE = 0,
	WHEN_LEARNED = 1,
	WHEN_FORGOTTEN = 2,
}

enum ItemUseTime {
	NONE = 0,
	DAY = 1,
	NIGHT = 2,
}

enum FaintArg {
	NONE = 0,
	REVERT_FORM_AFTER_FAINTING_IN_BATTLE = 1,
	DONT_REVERT_FORM_AFTER_FAINTING_IN_BATTLE = 2,
}

enum TimeOfDay {
	NONE = 0,
	DAY = 1,
	NIGHT = 2,
	DUSK = 3,
}

@export_group("Forma")
@export var metodo: Method = Method.FORM_CHANGE_NONE
@export var especieDestino: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE

@export_group("Objeto - Movimiento - Habilidad")
## ITEM_HOLD, ITEM_USE, MEGA por objeto, BEGIN/END_BATTLE (objeto opcional), etc.
@export var item: ItemID.ID = ItemID.ID.ITEM_NONE
## MOVE, MEGA por move, BEFORE/AFTER_MOVE, move a sustituir en batalla, etc.
@export var move: MoveID.ID = MoveID.ID.MOVE_NONE
## Move nuevo al cambiar de forma (BEGIN/END_BATTLE con reemplazo de move).
@export var moveNuevo: MoveID.ID = MoveID.ID.MOVE_NONE
## SWITCH_IN/OUT, HP_PERCENT_*, ITEM_HOLD (habilidad opcional), etc.
@export var ability: AbilityID.ID = AbilityID.ID.ABILITY_NONE

@export_group("Condiciones")
## OVERWORLD_WEATHER / BATTLE_WEATHER
@export var weather: WeatherID.ID = WeatherID.ID.NONE
## FORM_CHANGE_STATUS u “estados ilegales” en ITEM_USE
@export var status: PokemonEnums.StatusID = PokemonEnums.StatusID.STATUS_NONE
## HIT_BY_MOVE_CATEGORY / BEFORE_MOVE_CATEGORY
@export var categoriaMovimiento: MoveEnums.Category = MoveEnums.Category.NONE
@export var tiempoUsoItem: ItemUseTime = ItemUseTime.NONE
@export var momentoAprendizaje: MoveLearnArg = MoveLearnArg.NONE
@export var argumentoDebilitado: FaintArg = FaintArg.NONE
@export var franjaHoraria: TimeOfDay = TimeOfDay.NONE
@export var comparadorHP: HPCompare = HPCompare.NONE
@export_range(0, 100) var porcentajeHP: int = 0
@export_range(0, 100) var nivelMinimo: int = 0
@export var diasTranscurridos: int = 0
## END_BATTLE_ENVIRONMENT u otros enteros raros sin enum propio
@export var entornoBatalla: int = 0
