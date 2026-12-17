extends Node2D

@onready var monBack: Sprite2D = $Back
@onready var monFront: Sprite2D = $Front
@onready var monShadow: Sprite2D = $ShadowFront
@onready var monIcon: Sprite2D = $Icon
@onready var monName: Label = $BGnombreSpecie/Mon

@onready var Opciones: Array[Label] = [$BGdatosInferior/MonBack, $BGdatosInferior/MonFront, $BGdatosInferior/MonShadow]
@onready var Cursor: Sprite2D = $BGdatosInferior/Cursor

enum StatesEditor {VISUAL, SELECTED, EDITOR_BACK, EDITOR_FRONT, EDITOR_SHADOW}

const CURSOR_Y_POSITIONS: Array[float] = [16.0, 48.0, 80.0]

var Slot: int = 1
var base_back_y: int
var base_front_y: int
var base_shadow_pos: Vector2
var Shiny: bool = false
var EstadoActual: StatesEditor = StatesEditor.VISUAL
var _cacheOffsets: Dictionary = {}
var OpcionPosicion: int = 0

func _ready() -> void:
	base_back_y = monBack.position.y
	base_front_y = monFront.position.y
	base_shadow_pos = monShadow.position
	Cursor.visible = false
	ActualizarVista()

func _process(_delta: float) -> void:
	var min_id: int = SpeciesID.ID.SPECIES_BULBASAUR
	var max_id: int = SpeciesID.ID.SPECIES_CUSTOM_END
	var cambio: int = 0
	var Dato: SpeciesData = SpeciesDT.ObtenerDatos(Slot)
	if Dato == null:
		return
	var Editado: bool = false
	# --- IZQUIERDA ---
	if Input.is_action_just_pressed("buttonLeft"):
		match EstadoActual:
			StatesEditor.VISUAL:
				cambio = -1
			StatesEditor.SELECTED:
				if OpcionPosicion == 2: # Cambiar tamaño de sombra (S, M, L, XL)
					Dato.enemyMonShadow = posmod(int(Dato.enemyMonShadow) - 1, 4) as PokemonEnums.EnemyMonShadow
					Editado = true
			StatesEditor.EDITOR_SHADOW:
				Dato.enemyMonOffset.x -= 1
				Editado = true
	# --- DERECHA ---
	elif Input.is_action_just_pressed("buttonRight"):
		match EstadoActual:
			StatesEditor.VISUAL:
				cambio = 1
			StatesEditor.SELECTED:
				if OpcionPosicion == 2: # Cambiar tamaño de sombra (S, M, L, XL)
					Dato.enemyMonShadow = posmod(int(Dato.enemyMonShadow) + 1, 4) as PokemonEnums.EnemyMonShadow
					Editado = true
			StatesEditor.EDITOR_SHADOW:
				Dato.enemyMonOffset.x += 1
				Editado = true
	# --- ABAJO ---
	elif Input.is_action_just_pressed("buttonDown"):
		match EstadoActual:
			StatesEditor.VISUAL:
				cambio = -10
			StatesEditor.SELECTED:
				OpcionPosicion = posmod(OpcionPosicion + 1, Opciones.size())
				Cursor.position.y = CURSOR_Y_POSITIONS[OpcionPosicion]
			StatesEditor.EDITOR_FRONT:
				Dato.frontPicYOffset -= 1
				Editado = true
			StatesEditor.EDITOR_BACK:
				Dato.backPicYOffset += 1
				Editado = true
			StatesEditor.EDITOR_SHADOW:
				Dato.enemyMonOffset.y += 1
				Editado = true
	# --- ARRIBA ---
	elif Input.is_action_just_pressed("buttonUp"):
		match EstadoActual:
			StatesEditor.VISUAL:
				cambio = 10
			StatesEditor.SELECTED:
				OpcionPosicion = posmod(OpcionPosicion - 1, Opciones.size())
				Cursor.position.y = CURSOR_Y_POSITIONS[OpcionPosicion]
			StatesEditor.EDITOR_FRONT:
				Dato.frontPicYOffset += 1
				Editado = true
			StatesEditor.EDITOR_BACK:
				Dato.backPicYOffset -= 1
				Editado = true
			StatesEditor.EDITOR_SHADOW:
				Dato.enemyMonOffset.y -= 1
				Editado = true
	# --- SHINY ---
	elif Input.is_action_just_pressed("buttonStart"):
		Shiny = !Shiny
		ActualizarVista()
	# --- BOTÓN A (Entrar a selección o edición) ---
	elif Input.is_action_just_pressed("buttonA"):
		if EstadoActual == StatesEditor.VISUAL:
			EstadoActual = StatesEditor.SELECTED
			Cursor.position.y = CURSOR_Y_POSITIONS[OpcionPosicion]
			ActualizarVista()
		elif EstadoActual == StatesEditor.SELECTED:
			match OpcionPosicion:
				0: EstadoActual = StatesEditor.EDITOR_BACK
				1: EstadoActual = StatesEditor.EDITOR_FRONT
				2: EstadoActual = StatesEditor.EDITOR_SHADOW
			ActualizarVista()
	# --- BOTÓN B (Guardar y salir) ---
	elif Input.is_action_just_pressed("buttonB"):
		if EstadoActual in [StatesEditor.EDITOR_BACK, StatesEditor.EDITOR_FRONT, StatesEditor.EDITOR_SHADOW]:
			EstadoActual = StatesEditor.SELECTED
			GuardarOffset(Dato)
			ActualizarVista()
		elif EstadoActual == StatesEditor.SELECTED:
			EstadoActual = StatesEditor.VISUAL
			GuardarOffset(Dato) # Guarda también si solo cambiaste el tamaño S/M/L/XL sin entrar a editar X/Y
			ActualizarVista()
	if cambio != 0:
		Slot = wrapi(Slot + cambio, min_id, max_id + 2)
		ActualizarVista()
	if Editado:
		ActualizarVista()

func ActualizarVista() -> void:
	var Dato: SpeciesData = SpeciesDT.ObtenerDatos(Slot)
	if Dato == null:
		return
	Cursor.visible = (EstadoActual != StatesEditor.VISUAL)
	Opciones[0].modulate = Color.YELLOW if EstadoActual == StatesEditor.EDITOR_BACK else Color.WHITE
	Opciones[1].modulate = Color.YELLOW if EstadoActual == StatesEditor.EDITOR_FRONT else Color.WHITE
	Opciones[2].modulate = Color.YELLOW if EstadoActual == StatesEditor.EDITOR_SHADOW else Color.WHITE
	# Actualizar textos informativos con los valores actuales
	Opciones[0].text = "BACK SPRITE (%d)" % Dato.backPicYOffset
	Opciones[1].text = "FRONT SPRITE (%d)" % Dato.frontPicYOffset
	var NombreTamano: String = PokemonEnums.EnemyMonShadow.keys()[Dato.enemyMonShadow]
	Opciones[2].text = "SHADOW [%s] (%d, %d)" % [NombreTamano, Dato.enemyMonOffset.x, Dato.enemyMonOffset.y]
	# Sprites y posiciones
	monBack.texture = Dato.backShiny if Shiny else Dato.backNormal
	monBack.position.y = base_back_y + (Dato.backPicYOffset * 2)
	monFront.texture = Dato.frontShiny if Shiny else Dato.frontNormal
	monFront.position.y = base_front_y - (Dato.frontPicYOffset * 2)
	monShadow.frame = int(Dato.enemyMonShadow)
	monShadow.position = base_shadow_pos + Vector2(Dato.enemyMonOffset * 2)
	monIcon.texture = Dato.icon
	monName.text = "%04d - %s" % [Slot, Dato.speciesName]

func GuardarOffset(Dato: SpeciesData) -> void:
	_cacheOffsets[Slot] = {
		"back": Dato.backPicYOffset,
		"front": Dato.frontPicYOffset,
		"shadow_size": Dato.enemyMonShadow,
		"shadow_offset": Dato.enemyMonOffset
	}
	if Dato.resource_path != "":
		var err: int = ResourceSaver.save(Dato, Dato.resource_path)
		if err == OK:
			print("Guardado %s -> Back: %d | Front: %d | Shadow: %s %s" % [
				Dato.speciesName,
				Dato.backPicYOffset,
				Dato.frontPicYOffset,
				PokemonEnums.EnemyMonShadow.keys()[Dato.enemyMonShadow],
				Dato.enemyMonOffset
			])
