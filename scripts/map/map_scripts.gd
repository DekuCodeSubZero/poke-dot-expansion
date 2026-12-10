@tool
class_name MapScripts
extends Resource

## Corre al cargar el mapa, ANTES de quitar el fundido a negro (ideal para mover NPCs o cambiar clima/música).
@export var onTransition: GDScript
## Tabla [Var == Valor] que corre una sola vez justo al caer en el mapa (antes de que el jugador pueda moverse).
@export var onWarpIntoMapTable: Array[MapFrameScript] = []
## Tabla [Var == Valor] que se evalúa en cada frame mientras se cumpla la condición (ideal para cinemáticas al entrar).
@export var onFrameTable: Array[MapFrameScript] = []
##Corre al volver al Overworld tras cerrar un menu o salir de una batalla.
@export var onResume: GDScript
