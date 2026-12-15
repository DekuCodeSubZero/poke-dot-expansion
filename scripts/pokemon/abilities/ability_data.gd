@tool
class_name AbilityData
extends Resource

@export var abilityID: AbilityID.ID = AbilityID.ID.ABILITY_NONE
@export var abilityName: String = ""
@export_multiline var description: String = ""
@export_range(-2, 10) var aiRating: int = 0
@export var cantBeCopied: bool = false
@export var cantBeSwapped: bool = false
@export var cantBeTraced: bool = false
@export var cantBeSuppressed: bool = false
@export var cantBeOverwritten: bool = false
@export var breakable: bool = false ## Ignorada por Rompemoldes (Mold Breaker)
@export var failsOnImposter: bool = false

@export_group("Efecto Habilidad")
@export var battleAbilityEffectScript: GDScript
