extends Node2D

@onready var monBack: Sprite2D = $Back
@onready var monFront: Sprite2D = $Front
@onready var monIcon: Sprite2D = $Icon
@onready var monName: Label = $BGnombreSpecie/Mon

@onready var Opciones: Array[Label] = [$BGdatosInferior/MonBack, $BGdatosInferior/MonFront, $BGdatosInferior/MonShadow]
@onready var Cursor: Sprite2D = $BGdatosInferior/Cursor

enum StatesEditor {VISUAL, SELECTED, EDITOR_BACK, EDITOR_FRONT}

var Slot: int = 1
var base_back_y: int
var base_front_y: int
var Shiny: bool = false
var EstadoActual: StatesEditor = StatesEditor.VISUAL
var _cacheOffsets: Dictionary = {}
var OpcionPosicion: int = 0

func _ready() -> void:
	base_back_y = monBack.position.y
	base_front_y = monFront.position.y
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
	if Input.is_action_just_pressed("buttonLeft") and EstadoActual == StatesEditor.VISUAL:
		cambio = -1
	elif Input.is_action_just_pressed("buttonRight") and EstadoActual == StatesEditor.VISUAL:
		cambio = 1
	elif Input.is_action_just_pressed("buttonDown"):
		match EstadoActual:
			StatesEditor.VISUAL:
				cambio = -10
			StatesEditor.SELECTED:
				OpcionPosicion = 1
				Cursor.position.y = 48
			StatesEditor.EDITOR_FRONT:
				Dato.frontPicYOffset -= 1
				Editado = true
			StatesEditor.EDITOR_BACK:
				Dato.backPicYOffset += 1
				Editado = true
	elif Input.is_action_just_pressed("buttonUp"):
		match EstadoActual:
			StatesEditor.VISUAL:
				cambio = 10
			StatesEditor.SELECTED:
				OpcionPosicion = 0
				Cursor.position.y = 16
			StatesEditor.EDITOR_FRONT:
				Dato.frontPicYOffset += 1
				Editado = true
			StatesEditor.EDITOR_BACK:
				Dato.backPicYOffset -= 1
				Editado = true
	elif Input.is_action_just_pressed("buttonStart"):
		Shiny = !Shiny
		ActualizarVista()
	elif Input.is_action_just_pressed("buttonA"):
		if EstadoActual == StatesEditor.VISUAL:
			EstadoActual = StatesEditor.SELECTED
			Cursor.position.y = 16 if OpcionPosicion == 0 else 48
			ActualizarVista()
		elif EstadoActual == StatesEditor.SELECTED:
			match OpcionPosicion:
				0: EstadoActual = StatesEditor.EDITOR_BACK
				1: EstadoActual = StatesEditor.EDITOR_FRONT
			ActualizarVista()
	elif Input.is_action_just_pressed("buttonB"):
		if EstadoActual in [StatesEditor.EDITOR_BACK, StatesEditor.EDITOR_FRONT]:
			EstadoActual = StatesEditor.SELECTED
			GuardarOffset(Dato)
			ActualizarVista()
		elif EstadoActual == StatesEditor.SELECTED:
			EstadoActual = StatesEditor.VISUAL
			ActualizarVista()
	if cambio != 0:
		Slot = wrapi(Slot + cambio, min_id, max_id + 1)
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
	monBack.texture = Dato.backShiny if Shiny else Dato.backNormal
	monBack.position.y = base_back_y + (Dato.backPicYOffset * 2)
	monFront.texture = Dato.frontShiny if Shiny else Dato.frontNormal
	monFront.position.y = base_front_y - (Dato.frontPicYOffset * 2)
	monIcon.texture = Dato.icon
	monName.text = "%04d - %s" % [Slot, Dato.speciesName]

func GuardarOffset(Dato: SpeciesData) -> void:
	_cacheOffsets[Slot] = {
		"back": Dato.backPicYOffset,
		"front": Dato.frontPicYOffset
	}
	if Dato.resource_path != "":
		var err: int = ResourceSaver.save(Dato, Dato.resource_path)
		if err == OK:
			print("Guardado %s -> Back: %d | Front: %d" % [Dato.speciesName, Dato.backPicYOffset, Dato.frontPicYOffset])
