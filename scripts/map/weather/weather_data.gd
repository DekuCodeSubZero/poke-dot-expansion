class_name WeatherData
extends Resource

enum Category {
	NONE,
	RAIN,
	SNOW,
	SAND,
	FOG,
	SUN
}

@export var Id: WeatherID.ID = WeatherID.ID.NONE
@export var category: Category = Category.NONE

## Particulas
@export var ParticulaTexturas: Array[Texture2D] = []
@export var ParticulaDelta: Vector2 = Vector2.ZERO
@export var ParticulaOpacidadDelta: float = 0.0
@export var MaxParticulas: int = 40

## Overlay en Tiles
@export var TileTexturas:Array[Texture2D] = []
@export var TileDelta: Vector2 = Vector2.ZERO

## Tono en Pantalla
@export var Tono: Color = Color(0.0, 0.0, 0.0, 0.0)

## Extras
@export var TieneRayo: bool = false
@export var SalpicarTexturas: Texture2D
