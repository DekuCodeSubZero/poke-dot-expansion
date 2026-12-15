@tool
class_name EvolutionEntry
extends Resource

@export var metodo: PokemonEnums.EvolutionMethod = PokemonEnums.EvolutionMethod.EVO_NONE
@export var especieDestino: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE

@export_group("Parametro del metodo")
## EVO_LEVEL, EVO_LEVEL_BATTLE_ONLY y umbrales parecidos.
@export_range(0, 100) var nivel: int = 0
## EVO_ITEM.
@export var item: ItemID.ID = ItemID.ID.ITEM_NONE
## EVO_SPIN.
@export var giro: PokemonEnums.EvoSpin = PokemonEnums.EvoSpin.SPIN_NONE
## EVO_SCRIPT_TRIGGER.
@export var disparador: PokemonEnums.EvoTrigger = PokemonEnums.EvoTrigger.EVO_TRIGGER_NONE

@export_group("Condiciones")
@export var condiciones: Array[EvolutionParamEntry] = []
