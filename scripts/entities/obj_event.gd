@tool
class_name ObjEvents
extends Resource

## IMPORTANTE: estos enums se guardan como ENTEROS dentro de los .tscn / .tres
## (por ejemplo `charGraphic = 1` en player.tscn).
## - NUNCA cambies el valor de un ID existente.
## - NUNCA insertes uno nuevo en medio: agrégalo siempre al final con el siguiente número.
## Si no, los datos ya guardados cambian de significado sin ningún error.
enum owID {
	OBJ_NONE = 0,
	OBJ_KAEL_NORMAL = 1,
	OBJ_KAEL_RUN = 2,
	OBJ_KAIDA_NORMAL = 3,
	OBJ_KAIDA_RUN = 4,
}

enum owShadowID {
	NONE = 0,
	S = 1,
	M = 2,
	L = 3,
	XL = 4,
}

enum trainerID {
	TRAINER_NONE,
	TRAINER_KAEL,
	TRAINER_KAIDA,
}

## OBJ_NONE se deja vacío a propósito (= "sin gráfico").
## OBJ_KAEL_RUN y OBJ_KAIDA_RUN NO están aquí todavía porque aún no existen sus PNG.
## Cuando los agregues, ponlos en este diccionario; mientras tanto el juego avisa.
const owGraphics: Dictionary = {
	owID.OBJ_NONE: "",
	owID.OBJ_KAEL_NORMAL: "res://graphics/obj_event/kael/normal.png",
	owID.OBJ_KAEL_RUN: "res://graphics/obj_event/kael/run.png",
	owID.OBJ_KAIDA_NORMAL: "res://graphics/obj_event/kaida/normal.png",
}

const owShadowGraphics: Dictionary = {
	owShadowID.NONE: "",
	owShadowID.S: "res://graphics/obj_event/shadow/shadow_small.png",
	owShadowID.M: "res://graphics/obj_event/shadow/shadow_medium.png",
	owShadowID.L: "res://graphics/obj_event/shadow/shadow_large.png",
	owShadowID.XL: "res://graphics/obj_event/shadow/shadow_extra_large.png",
}

const trainerGraphics: Dictionary = {
	trainerID.TRAINER_NONE: "",
	trainerID.TRAINER_KAEL: "res://graphics/ui/trainer/kael.png",
	trainerID.TRAINER_KAIDA: "res://graphics/ui/trainer/kaida.png",
}

## Modos en los que un gráfico puede tener una variante. NORMAL es el gráfico base.
## Más adelante: BICI, SURF...
enum ModoGrafico {
	NORMAL = 0,
	CORRER = 1,
}

## Variantes de un gráfico según el modo. Se declaran UNA vez por gráfico, así cualquier
## personaje que use ese gráfico (el Player siendo Kael o Kaida, un NPC) las obtiene solo,
## sin configurarlas en su CharacterGame. Un gráfico sin entrada, o cuya variante no tiene
## ruta en owGraphics todavía (OBJ_KAIDA_RUN), se queda con el gráfico normal.
const owVariantes: Dictionary = {
	owID.OBJ_KAEL_NORMAL: {ModoGrafico.CORRER: owID.OBJ_KAEL_RUN},
	owID.OBJ_KAIDA_NORMAL: {ModoGrafico.CORRER: owID.OBJ_KAIDA_RUN},
}

## true si el ID tiene una entrada en owGraphics (aunque sea vacía, como OBJ_NONE).
static func TieneGrafico(ID: owID) -> bool:
	return owGraphics.has(ID)

static func TieneSombra(ID: owShadowID) -> bool:
	return owShadowGraphics.has(ID)

static func TieneTrainerSprite(ID: trainerID) -> bool:
	return trainerGraphics.has(ID)

## Gráfico que corresponde a un gráfico base en un modo. Si no hay variante (o aún no tiene
## ruta) regresa el mismo gráfico base.
static func GraficoParaModo(Base: owID, Modo: ModoGrafico) -> owID:
	if Modo == ModoGrafico.NORMAL or not owVariantes.has(Base):
		return Base
	var Variante: owID = owVariantes[Base].get(Modo, Base)
	return Variante if TieneGrafico(Variante) else Base
