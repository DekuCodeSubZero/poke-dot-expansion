class_name ObjEventMovement
extends RefCounted

enum MovementTypeID {
	NONE = 0,
	LOOK_AROUND = 1,
	WANDER_AROUND = 2,
	WANDER_UP_AND_DOWN = 3,
	WANDER_DOWN_AND_UP = 4,
	WANDER_LEFT_AND_RIGHT = 5,
	WANDER_RIGHT_AND_LEFT = 6,
	FACE_UP = 7,
	FACE_DOWN = 8,
	FACE_LEFT = 9,
	FACE_RIGHT = 10,
	PLAYER = 11,
	FACE_DOWN_AND_UP = 12,
	FACE_LEFT_AND_RIGHT = 13,
	FACE_UP_AND_LEFT = 14,
	FACE_UP_AND_RIGHT = 15,
	FACE_DOWN_AND_LEFT = 16,
	FACE_DOWN_AND_RIGHT = 17,
	FACE_DOWN_UP_AND_LEFT = 18,
	FACE_DOWN_UP_AND_RIGHT = 19,
	FACE_UP_LEFT_AND_RIGHT = 20,
	FACE_DOWN_LEFT_AND_RIGHT = 21,
	ROTATE_COUNTERCLOCKWISE = 22,
	ROTATE_CLOCKWISE = 23,
}

enum ActionID {
	FACE_DOWN,
	FACE_UP,
	FACE_LEFT,
	FACE_RIGHT,
	WALK_DOWN,
	WALK_UP,
	WALK_LEFT,
	WALK_RIGHT,
	RUN_DOWN,
	RUN_UP,
	RUN_LEFT,
	RUN_RIGHT,
	WALK_IN_PLACE_DOWN,
	WALK_IN_PLACE_UP,
	WALK_IN_PLACE_LEFT,
	WALK_IN_PLACE_RIGHT,
	DELAY_SHORT, # 0.25s
	DELAY_MEDIUM, # 0.5s
	DELAY_LONG, # 1.0s
}

const DIRECCIONES_PERMITIDAS: Dictionary = {
	MovementTypeID.LOOK_AROUND: [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT],
	MovementTypeID.FACE_UP: [Vector2.UP],
	MovementTypeID.FACE_DOWN: [Vector2.DOWN],
	MovementTypeID.FACE_LEFT: [Vector2.LEFT],
	MovementTypeID.FACE_RIGHT: [Vector2.RIGHT],
	MovementTypeID.FACE_DOWN_AND_UP: [Vector2.DOWN, Vector2.UP],
	MovementTypeID.FACE_LEFT_AND_RIGHT: [Vector2.LEFT, Vector2.RIGHT],
	MovementTypeID.FACE_UP_AND_LEFT: [Vector2.UP, Vector2.LEFT],
	MovementTypeID.FACE_UP_AND_RIGHT: [Vector2.UP, Vector2.RIGHT],
	MovementTypeID.FACE_DOWN_AND_LEFT: [Vector2.DOWN, Vector2.LEFT],
	MovementTypeID.FACE_DOWN_AND_RIGHT: [Vector2.DOWN, Vector2.RIGHT],
	MovementTypeID.FACE_DOWN_UP_AND_LEFT: [Vector2.DOWN, Vector2.UP, Vector2.LEFT],
	MovementTypeID.FACE_DOWN_UP_AND_RIGHT: [Vector2.DOWN, Vector2.UP, Vector2.RIGHT],
	MovementTypeID.FACE_UP_LEFT_AND_RIGHT: [Vector2.UP, Vector2.LEFT, Vector2.RIGHT],
	MovementTypeID.FACE_DOWN_LEFT_AND_RIGHT: [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT],
}

## Secuencia de direcciones de los NPC que rotan, vista en pantalla (como las agujas de un reloj:
## abajo 6, izquierda 9, arriba 12, derecha 3). Horario = abajo, izquierda, arriba, derecha.
## Antihorario = abajo, derecha, arriba, izquierda.
const DIRECCION_HORARIA: Dictionary = {
	MovementTypeID.ROTATE_COUNTERCLOCKWISE: [Vector2.DOWN, Vector2.RIGHT, Vector2.UP, Vector2.LEFT],
	MovementTypeID.ROTATE_CLOCKWISE: [Vector2.DOWN, Vector2.LEFT, Vector2.UP, Vector2.RIGHT]
}

const DIRECCIONES_WANDER: Dictionary = {
	MovementTypeID.WANDER_AROUND: [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT],
	MovementTypeID.WANDER_UP_AND_DOWN: [Vector2.UP, Vector2.DOWN],
	MovementTypeID.WANDER_DOWN_AND_UP: [Vector2.DOWN, Vector2.UP],
	MovementTypeID.WANDER_LEFT_AND_RIGHT: [Vector2.LEFT, Vector2.RIGHT],
	MovementTypeID.WANDER_RIGHT_AND_LEFT: [Vector2.RIGHT, Vector2.LEFT],
}
