extends Node2D

@onready var monBack: Sprite2D = $Back
@onready var monFront: Sprite2D = $Front
@onready var monShadow: Sprite2D = $ShadowFront
@onready var monIcon: Sprite2D = $Icon
@onready var monName: Label = $BGnombreSpecie/Mon
@onready var monCry: AudioStreamPlayer = $CryMon

@onready var Opciones: Array[Label] = [$BGdatosInferior/MonBack, $BGdatosInferior/MonFront, $BGdatosInferior/MonShadow]
@onready var Cursor: Sprite2D = $BGdatosInferior/Cursor

enum StatesEditor {VISUAL, SELECTED, EDITOR_BACK, EDITOR_FRONT, EDITOR_SHADOW, DIALOG_OPEN}

const CURSOR_Y_POSITIONS: Array[float] = [16.0, 48.0, 80.0]

const MAPA_ARCHIVOS_SPRITE: Dictionary = {
	"back": "backNormal",
	"back_shiny": "backShiny",
	"front": "frontNormal",
	"front_shiny": "frontShiny",
	"icon": "icon",
	"footprint": "footprint",
	"back_female": "backNormalFem",
	"back_female_shiny": "backShinyFem",
	"front_female": "frontNormalFem",
	"front_female_shiny": "frontShinyFem",
	"icon_female": "iconFem",
	"footprint_female": "footprintFem",
}

var Slot: int = 1
var base_back_y: int
var base_front_y: int
var base_shadow_pos: Vector2
var Shiny: bool = false
var VerFemenino: bool = false
var EstadoActual: StatesEditor = StatesEditor.VISUAL
var _cacheOffsets: Dictionary = {}
var OpcionPosicion: int = 0
var _FileDialog: FileDialog

func _ready() -> void:
	base_back_y = monBack.position.y
	base_front_y = monFront.position.y
	base_shadow_pos = monShadow.position
	Cursor.visible = false
	_ConfigurarFileDialog()
	ActualizarVista()
	ReproducirGrito()

func _ConfigurarFileDialog() -> void:
	_FileDialog = FileDialog.new()
	_FileDialog.use_native_dialog = true
	_FileDialog.access = FileDialog.ACCESS_RESOURCES
	_FileDialog.current_dir = "res://graphics/pokemon"
	_FileDialog.filters = PackedStringArray(["*.png ; Imagenes PNG"])
	_FileDialog.min_size = Vector2i(360, 220)
	_FileDialog.size = Vector2i(420, 270)
	_FileDialog.dir_selected.connect(_AlSeleccionarCarpeta)
	_FileDialog.file_selected.connect(_AlSeleccionarArchivoIndividual)
	_FileDialog.canceled.connect(_AlCerrarDialogo)
	add_child(_FileDialog)

func _process(_delta: float) -> void:
	if EstadoActual == StatesEditor.DIALOG_OPEN:
		return
	var min_id: int = SpeciesID.ID.SPECIES_BULBASAUR
	var max_id: int = SpeciesID.ID.SPECIES_CUSTOM_END
	var cambio: int = 0
	var Dato: SpeciesData = SpeciesDT.ObtenerDatos(Slot)
	if Dato == null:
		return
	var Editado: bool = false
	if Input.is_action_just_pressed("buttonL") and EstadoActual == StatesEditor.VISUAL:
		AbrirSelectorCarpeta(Dato)
		return
	elif Input.is_action_just_pressed("buttonR") and EstadoActual == StatesEditor.VISUAL:
		AbrirSelectorArchivo(Dato)
		return
	elif Input.is_action_just_pressed("buttonSelect"):
		VerFemenino = !VerFemenino
		ActualizarVista()
		return
	if Input.is_action_just_pressed("buttonLeft"):
		match EstadoActual:
			StatesEditor.VISUAL:
				cambio = -1
			StatesEditor.SELECTED:
				if OpcionPosicion == 2:
					Dato.enemyMonShadow = posmod(int(Dato.enemyMonShadow) - 1, 4) as PokemonEnums.EnemyMonShadow
					Editado = true
			StatesEditor.EDITOR_SHADOW:
				Dato.enemyMonOffset.x -= 1
				Editado = true
	elif Input.is_action_just_pressed("buttonRight"):
		match EstadoActual:
			StatesEditor.VISUAL:
				cambio = 1
			StatesEditor.SELECTED:
				if OpcionPosicion == 2:
					Dato.enemyMonShadow = posmod(int(Dato.enemyMonShadow) + 1, 4) as PokemonEnums.EnemyMonShadow
					Editado = true
			StatesEditor.EDITOR_SHADOW:
				Dato.enemyMonOffset.x += 1
				Editado = true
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
	elif Input.is_action_just_pressed("buttonStart"):
		Shiny = !Shiny
		ActualizarVista()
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
	elif Input.is_action_just_pressed("buttonB"):
		if EstadoActual in [StatesEditor.EDITOR_BACK, StatesEditor.EDITOR_FRONT, StatesEditor.EDITOR_SHADOW]:
			EstadoActual = StatesEditor.SELECTED
			GuardarRecurso(Dato)
			ActualizarVista()
		elif EstadoActual == StatesEditor.SELECTED:
			EstadoActual = StatesEditor.VISUAL
			GuardarRecurso(Dato)
			ActualizarVista()
	if cambio != 0:
		Slot = wrapi(Slot + cambio, min_id, max_id - 1)
		ActualizarVista()
		ReproducirGrito()
	if Editado:
		ActualizarVista()

func AbrirSelectorCarpeta(Dato: SpeciesData) -> void:
	EstadoActual = StatesEditor.DIALOG_OPEN
	_FileDialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	_FileDialog.title = "Seleccionar carpeta de sprites para %s" % Dato.speciesName
	var RutaSugerida: String = "res://graphics/pokemon/%s" % Dato.speciesName.to_lower()
	if DirAccess.dir_exists_absolute(RutaSugerida):
		_FileDialog.current_dir = RutaSugerida
	_FileDialog.popup_centered(Vector2i(420, 270))

func AbrirSelectorArchivo(Dato: SpeciesData) -> void:
	EstadoActual = StatesEditor.DIALOG_OPEN
	_FileDialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_FileDialog.title = "Seleccionar sprite individual para %s" % Dato.speciesName
	var RutaSugerida: String = "res://graphics/pokemon/%s" % Dato.speciesName.to_lower()
	if DirAccess.dir_exists_absolute(RutaSugerida):
		_FileDialog.current_dir = RutaSugerida
	_FileDialog.popup_centered(Vector2i(420, 270))

func _AlCerrarDialogo() -> void:
	EstadoActual = StatesEditor.VISUAL

func _AlSeleccionarCarpeta(RutaCarpeta: String) -> void:
	EstadoActual = StatesEditor.VISUAL
	var Dato: SpeciesData = SpeciesDT.ObtenerDatos(Slot)
	if Dato == null:
		return

	var RutaRes: String = ProjectSettings.localize_path(RutaCarpeta)
	var Cargados: int = 0
	for NombreArchivo: String in MAPA_ARCHIVOS_SPRITE.keys():
		var Propiedad: String = MAPA_ARCHIVOS_SPRITE[NombreArchivo]
		var RutaPng: String = RutaRes.path_join(NombreArchivo + ".png")
		if ResourceLoader.exists(RutaPng):
			var Tex: Texture2D = load(RutaPng) as Texture2D
			if Tex != null:
				Dato.set(Propiedad, Tex)
				Cargados += 1

	print("Carpeta '%s': se vincularon %d sprites a %s." % [RutaRes, Cargados, Dato.speciesName])
	GuardarRecurso(Dato)
	ActualizarVista()

func _AlSeleccionarArchivoIndividual(RutaArchivo: String) -> void:
	EstadoActual = StatesEditor.VISUAL
	var Dato: SpeciesData = SpeciesDT.ObtenerDatos(Slot)
	if Dato == null:
		return
	var RutaRes: String = ProjectSettings.localize_path(RutaArchivo)
	var NombreBase: String = RutaRes.get_file().get_basename().to_lower()
	if not MAPA_ARCHIVOS_SPRITE.has(NombreBase):
		push_warning("Nombre de archivo '%s' no reconocido. Usa: %s" % [NombreBase, MAPA_ARCHIVOS_SPRITE.keys()])
		return
	var Propiedad: String = MAPA_ARCHIVOS_SPRITE[NombreBase]
	var Tex: Texture2D = load(RutaRes) as Texture2D
	if Tex != null:
		Dato.set(Propiedad, Tex)
		print("Sprite '%s' asignado a %s.%s" % [NombreBase, Dato.speciesName, Propiedad])
		GuardarRecurso(Dato)
		ActualizarVista()

func ActualizarVista() -> void:
	var Dato: SpeciesData = SpeciesDT.ObtenerDatos(Slot)
	if Dato == null:
		return
	Cursor.visible = (EstadoActual != StatesEditor.VISUAL and EstadoActual != StatesEditor.DIALOG_OPEN)
	Opciones[0].modulate = Color.YELLOW if EstadoActual == StatesEditor.EDITOR_BACK else Color.WHITE
	Opciones[1].modulate = Color.YELLOW if EstadoActual == StatesEditor.EDITOR_FRONT else Color.WHITE
	Opciones[2].modulate = Color.YELLOW if EstadoActual == StatesEditor.EDITOR_SHADOW else Color.WHITE
	Opciones[0].text = "BACK SPRITE (%d)" % Dato.backPicYOffset
	Opciones[1].text = "FRONT SPRITE (%d)" % Dato.frontPicYOffset
	var NombreTamano: String = PokemonEnums.EnemyMonShadow.keys()[Dato.enemyMonShadow]
	Opciones[2].text = "SHADOW [%s] (%d, %d)" % [NombreTamano, Dato.enemyMonOffset.x, Dato.enemyMonOffset.y]
	var TexBack: Texture2D
	var TexFront: Texture2D
	if VerFemenino:
		if Shiny:
			TexBack = Dato.backShinyFem if Dato.backShinyFem != null else Dato.backShiny
			TexFront = Dato.frontShinyFem if Dato.frontShinyFem != null else Dato.frontShiny
		else:
			TexBack = Dato.backNormalFem if Dato.backNormalFem != null else Dato.backNormal
			TexFront = Dato.frontNormalFem if Dato.frontNormalFem != null else Dato.frontNormal
	else:
		TexBack = Dato.backShiny if Shiny else Dato.backNormal
		TexFront = Dato.frontShiny if Shiny else Dato.frontNormal
	monBack.texture = TexBack
	monBack.position.y = base_back_y + (Dato.backPicYOffset * 2)
	monFront.texture = TexFront
	monFront.position.y = base_front_y - (Dato.frontPicYOffset * 2)
	monShadow.frame = int(Dato.enemyMonShadow)
	monShadow.position = base_shadow_pos + Vector2(Dato.enemyMonOffset * 2)
	monIcon.texture = Dato.iconFem if (VerFemenino and Dato.iconFem != null) else Dato.icon
	var SufijoGenero: String = " [F]" if VerFemenino else ""
	monName.text = "%04d - %s%s" % [Slot, Dato.speciesName, SufijoGenero]

func ReproducirGrito() -> void:
	var Dato: SpeciesData = SpeciesDT.ObtenerDatos(Slot)
	if Dato == null and Dato.cryID == null:
		return
	monCry.stream = Dato.cryID
	monCry.play()

func GuardarRecurso(Dato: SpeciesData) -> void:
	_cacheOffsets[Slot] = {
		"back": Dato.backPicYOffset,
		"front": Dato.frontPicYOffset,
		"shadow_size": Dato.enemyMonShadow,
		"shadow_offset": Dato.enemyMonOffset
	}
	if Dato.resource_path != "":
		var err: int = ResourceSaver.save(Dato, Dato.resource_path)
		if err == OK:
			print("Guardado %s en %s" % [Dato.speciesName, Dato.resource_path])
