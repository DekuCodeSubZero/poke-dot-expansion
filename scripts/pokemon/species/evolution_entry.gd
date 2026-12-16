@tool
class_name EvolutionEntry
extends Resource

@export var metodo: PokemonEnums.EvolutionMethod = PokemonEnums.EvolutionMethod.NONE
@export var param: int = 0 ## nivel requerido, item_id, etc.
@export var especieDestino: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE

## Condiciones adicionales: cada entrada es un {condicion, arg1, arg2, arg3}
@export var conditions: Dictionary[PokemonEnums.EvolutionCondition, int] = {}
