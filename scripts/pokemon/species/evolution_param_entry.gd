@tool
class_name EvolutionParamEntry
extends Resource

## Una condicion extra del metodo (IF_* de expansion).
## Rellena solo los campos que apliquen a la condicion.

@export var condicion: PokemonEnums.EvolutionCondition = PokemonEnums.EvolutionCondition.IF_MIN_FRIENDSHIP

@export_group("Valores")
## Amistad, belleza, umbral de dano, golpes criticos, veces, pasos, modulo PID, id de mapa o region.
@export var valor: int = 0
@export var valor2: int = 0
## MON_MALE, MON_FEMALE o MON_GENDERLESS.
@export var genero: int = PokemonEnums.MON_MALE
@export var franja: PokemonEnums.EvoTime = PokemonEnums.EvoTime.TIME_NONE

@export_group("Referencias")
@export var especie: SpeciesID.ID = SpeciesID.ID.SPECIES_NONE
@export var item: ItemID.ID = ItemID.ID.ITEM_NONE
@export var move: MoveID.ID = MoveID.ID.MOVE_NONE
@export var tipo: PokemonEnums.TypeID = PokemonEnums.TypeID.TYPE_NONE
@export var naturaleza: PokemonEnums.NatureID = PokemonEnums.NatureID.NATURE_HARDY
@export var weather: WeatherID.ID = WeatherID.ID.NONE
