class_name NatureModifiers
extends RefCounted

## +1 = ×1.1, 0 = ×1.0, -1 = ×0.9
## Orden: Atk, Def, SpA, SpD, Spe (HP no se ve afectado).

static var Tabla: Dictionary = {
	PokemonEnums.NatureID.NATURE_HARDY:   [0, 0, 0, 0, 0],
	PokemonEnums.NatureID.NATURE_LONELY:  [1, -1, 0, 0, 0],
	PokemonEnums.NatureID.NATURE_BRAVE:   [1, 0, 0, 0, -1],
	PokemonEnums.NatureID.NATURE_ADAMANT: [1, 0, -1, 0, 0],
	PokemonEnums.NatureID.NATURE_NAUGHTY: [1, 0, 0, -1, 0],
	PokemonEnums.NatureID.NATURE_BOLD:    [-1, 1, 0, 0, 0],
	PokemonEnums.NatureID.NATURE_DOCILE:  [0, 0, 0, 0, 0],
	PokemonEnums.NatureID.NATURE_RELAXED: [0, 1, 0, 0, -1],
	PokemonEnums.NatureID.NATURE_IMPISH:  [0, 1, -1, 0, 0],
	PokemonEnums.NatureID.NATURE_LAX:     [0, 1, 0, -1, 0],
	PokemonEnums.NatureID.NATURE_TIMID:   [-1, 0, 0, 0, 1],
	PokemonEnums.NatureID.NATURE_HASTY:   [0, -1, 0, 0, 1],
	PokemonEnums.NatureID.NATURE_SERIOUS: [0, 0, 0, 0, 0],
	PokemonEnums.NatureID.NATURE_JOLLY:   [0, 0, -1, 0, 1],
	PokemonEnums.NatureID.NATURE_NAIVE:   [0, 0, 0, -1, 1],
	PokemonEnums.NatureID.NATURE_MODEST:  [-1, 0, 1, 0, 0],
	PokemonEnums.NatureID.NATURE_MILD:    [0, -1, 1, 0, 0],
	PokemonEnums.NatureID.NATURE_QUIET:   [0, 0, 1, 0, -1],
	PokemonEnums.NatureID.NATURE_BASHFUL: [0, 0, 0, 0, 0],
	PokemonEnums.NatureID.NATURE_RASH:    [0, 0, 1, -1, 0],
	PokemonEnums.NatureID.NATURE_CALM:    [-1, 0, 0, 1, 0],
	PokemonEnums.NatureID.NATURE_GENTLE:  [0, -1, 0, 1, 0],
	PokemonEnums.NatureID.NATURE_SASSY:   [0, 0, 0, 1, -1],
	PokemonEnums.NatureID.NATURE_CAREFUL: [0, 0, -1, 1, 0],
	PokemonEnums.NatureID.NATURE_QUIRKY:  [0, 0, 0, 0, 0],
}

static func Modificador(Naturaleza: PokemonEnums.NatureID, Stat: PokemonEnums.statID) -> int:
	if Stat == PokemonEnums.statID.STAT_HP:
		return 0
	if not Tabla.has(Naturaleza):
		return 0
	var Fila: Array = Tabla[Naturaleza]
	var Indice: int = int(Stat) - 1
	if Indice < 0 or Indice >= Fila.size():
		return 0
	return int(Fila[Indice])

## Multiplicador real para el cálculo de stats (0.9 / 1.0 / 1.1).
static func Multiplicador(Naturaleza: PokemonEnums.NatureID, Stat: PokemonEnums.statID) -> float:
	match Modificador(Naturaleza, Stat):
		1:
			return 1.1
		-1:
			return 0.9
		_:
			return 1.0
