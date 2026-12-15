class_name TypeChart
extends RefCounted

## Multiplicador x10 (como UQ en expansion, pero en enteros):
## 0 = inmunidad, 5 = poco eficaz, 10 = normal, 20 = super eficaz.
## Orden de columnas = TypeID (NONE .. STELLAR).
## Matchups modernos (B_UPDATED_TYPE_MATCHUPS >= GEN_6).

const T: PokemonEnums.TypeID = PokemonEnums.TypeID

## Fila = tipo del movimiento; clave interna = tipo del defensor → x10.
static var Tabla: Dictionary = {
	T.TYPE_NONE: {},
	T.TYPE_NORMAL: {
		T.TYPE_ROCK: 5, T.TYPE_GHOST: 0, T.TYPE_STEEL: 5,
	},
	T.TYPE_FIGHTING: {
		T.TYPE_NORMAL: 20, T.TYPE_FLYING: 5, T.TYPE_POISON: 5, T.TYPE_ROCK: 20,
		T.TYPE_BUG: 5, T.TYPE_GHOST: 0, T.TYPE_STEEL: 20, T.TYPE_PSYCHIC: 5,
		T.TYPE_ICE: 20, T.TYPE_DARK: 20, T.TYPE_FAIRY: 5,
	},
	T.TYPE_FLYING: {
		T.TYPE_FIGHTING: 20, T.TYPE_ROCK: 5, T.TYPE_BUG: 20, T.TYPE_STEEL: 5,
		T.TYPE_GRASS: 20, T.TYPE_ELECTRIC: 5,
	},
	T.TYPE_POISON: {
		T.TYPE_POISON: 5, T.TYPE_GROUND: 5, T.TYPE_ROCK: 5, T.TYPE_BUG: 10,
		T.TYPE_GHOST: 5, T.TYPE_STEEL: 0, T.TYPE_GRASS: 20, T.TYPE_FAIRY: 20,
	},
	T.TYPE_GROUND: {
		T.TYPE_FLYING: 0, T.TYPE_POISON: 20, T.TYPE_ROCK: 20, T.TYPE_BUG: 5,
		T.TYPE_STEEL: 20, T.TYPE_FIRE: 20, T.TYPE_GRASS: 5, T.TYPE_ELECTRIC: 20,
	},
	T.TYPE_ROCK: {
		T.TYPE_FIGHTING: 5, T.TYPE_FLYING: 20, T.TYPE_GROUND: 5, T.TYPE_BUG: 20,
		T.TYPE_STEEL: 5, T.TYPE_FIRE: 20, T.TYPE_ICE: 20,
	},
	T.TYPE_BUG: {
		T.TYPE_FIGHTING: 5, T.TYPE_FLYING: 5, T.TYPE_POISON: 5, T.TYPE_GHOST: 5,
		T.TYPE_STEEL: 5, T.TYPE_FIRE: 5, T.TYPE_GRASS: 20, T.TYPE_PSYCHIC: 20,
		T.TYPE_DARK: 20, T.TYPE_FAIRY: 5,
	},
	T.TYPE_GHOST: {
		T.TYPE_NORMAL: 0, T.TYPE_GHOST: 20, T.TYPE_STEEL: 10, T.TYPE_PSYCHIC: 20,
		T.TYPE_DARK: 5,
	},
	T.TYPE_STEEL: {
		T.TYPE_ROCK: 20, T.TYPE_STEEL: 5, T.TYPE_FIRE: 5, T.TYPE_WATER: 5,
		T.TYPE_ELECTRIC: 5, T.TYPE_ICE: 20, T.TYPE_FAIRY: 20,
	},
	T.TYPE_MYSTERY: {},
	T.TYPE_FIRE: {
		T.TYPE_ROCK: 5, T.TYPE_BUG: 20, T.TYPE_STEEL: 20, T.TYPE_FIRE: 5,
		T.TYPE_WATER: 5, T.TYPE_GRASS: 20, T.TYPE_ICE: 20, T.TYPE_DRAGON: 5,
	},
	T.TYPE_WATER: {
		T.TYPE_GROUND: 20, T.TYPE_ROCK: 20, T.TYPE_FIRE: 20, T.TYPE_WATER: 5,
		T.TYPE_GRASS: 5, T.TYPE_DRAGON: 5,
	},
	T.TYPE_GRASS: {
		T.TYPE_FLYING: 5, T.TYPE_POISON: 5, T.TYPE_GROUND: 20, T.TYPE_ROCK: 20,
		T.TYPE_BUG: 5, T.TYPE_STEEL: 5, T.TYPE_FIRE: 5, T.TYPE_WATER: 20,
		T.TYPE_GRASS: 5, T.TYPE_DRAGON: 5,
	},
	T.TYPE_ELECTRIC: {
		T.TYPE_FLYING: 20, T.TYPE_GROUND: 0, T.TYPE_WATER: 20, T.TYPE_GRASS: 5,
		T.TYPE_ELECTRIC: 5, T.TYPE_DRAGON: 5,
	},
	T.TYPE_PSYCHIC: {
		T.TYPE_FIGHTING: 20, T.TYPE_POISON: 20, T.TYPE_STEEL: 5, T.TYPE_PSYCHIC: 5,
		T.TYPE_DARK: 0,
	},
	T.TYPE_ICE: {
		T.TYPE_FLYING: 20, T.TYPE_GROUND: 20, T.TYPE_STEEL: 5, T.TYPE_FIRE: 5,
		T.TYPE_WATER: 5, T.TYPE_GRASS: 20, T.TYPE_ICE: 5, T.TYPE_DRAGON: 20,
	},
	T.TYPE_DRAGON: {
		T.TYPE_STEEL: 5, T.TYPE_DRAGON: 20, T.TYPE_FAIRY: 0,
	},
	T.TYPE_DARK: {
		T.TYPE_FIGHTING: 5, T.TYPE_GHOST: 20, T.TYPE_STEEL: 10, T.TYPE_PSYCHIC: 20,
		T.TYPE_DARK: 5, T.TYPE_FAIRY: 5,
	},
	T.TYPE_FAIRY: {
		T.TYPE_FIGHTING: 20, T.TYPE_POISON: 5, T.TYPE_STEEL: 5, T.TYPE_FIRE: 5,
		T.TYPE_DRAGON: 20, T.TYPE_DARK: 20,
	},
	T.TYPE_STELLAR: {},
}

## Un solo tipo defensor. Para dual-type: Multiplicador(A,T1) * Multiplicador(A,T2) / 10.
static func Multiplicador(TipoMovimiento: PokemonEnums.TypeID, TipoObjetivo: PokemonEnums.TypeID) -> int:
	if TipoMovimiento == T.TYPE_NONE or TipoObjetivo == T.TYPE_NONE:
		return 10
	if TipoMovimiento == T.TYPE_STELLAR or TipoObjetivo == T.TYPE_STELLAR:
		return 10
	if not Tabla.has(TipoMovimiento):
		return 10
	var Fila: Dictionary = Tabla[TipoMovimiento]
	return int(Fila.get(TipoObjetivo, 10))

static func MultiplicadorDual(TipoMovimiento: PokemonEnums.TypeID, Tipo1: PokemonEnums.TypeID, Tipo2: PokemonEnums.TypeID) -> int:
	var A: int = Multiplicador(TipoMovimiento, Tipo1)
	if Tipo2 == T.TYPE_NONE or Tipo2 == Tipo1:
		return A
	var B: int = Multiplicador(TipoMovimiento, Tipo2)
	# x10 * x10 / 10 = x10 combinado (0, 5, 10, 20, 40…)
	@warning_ignore("integer_division")
	return int((A * B) / 10)
