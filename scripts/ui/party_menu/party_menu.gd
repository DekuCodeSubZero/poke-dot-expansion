class_name PartyMenu
extends Node2D

signal menu_cerrado

const TEX_BOX_MALE: Texture2D = preload("res://graphics/ui/party_menu/box_male_normal.png")
const TEX_BOX_FEMALE: Texture2D = preload("res://graphics/ui/party_menu/box_female_normal.png")

const TEX_BOX_MALE_SEL: Texture2D = preload("res://graphics/ui/party_menu/box_male_select.png")
const TEX_BOX_FEMALE_SEL: Texture2D = preload("res://graphics/ui/party_menu/box_female_select.png")

const HPBAR_X: float = 16.0
const HPBAR_ESCALA: float = 1.3333334

const TEX_SHOW_MALE: Texture2D = preload("res://graphics/ui/party_menu/mon_show_male.png")
const TEX_SHOW_FEMALE: Texture2D = preload("res://graphics/ui/party_menu/mon_show_female.png")

const MAPA_STATUS_PNG: Dictionary = {
	PokemonEnums.StatusID.STATUS_BURN: preload("res://graphics/ui/status/burn.png"),
	PokemonEnums.StatusID.STATUS_FREEZE: preload("res://graphics/ui/status/freeze.png"),
	PokemonEnums.StatusID.STATUS_PARALYSIS: preload("res://graphics/ui/status/paralysis.png"),
	PokemonEnums.StatusID.STATUS_POISON: preload("res://graphics/ui/status/poison.png"),
	PokemonEnums.StatusID.STATUS_TOXIC: preload("res://graphics/ui/status/badly_poisoned.png"),
	PokemonEnums.StatusID.STATUS_SLEEP: preload("res://graphics/ui/status/sleep.png"),
}

@onready var BGanim: AnimationPlayer = $BGanim
@onready var MonAnim: AnimationPlayer = $MonAnim
@onready var MonShow: Sprite2D = $MonShow
@onready var ShadowMon: Sprite2D = $MonShow/ShadowMon
@onready var FrontMon: Sprite2D = $MonShow/ShadowMon/Mon
@onready var Slots: Array[Node2D] = [
	$Party/PartySlot,
	$Party/PartySlot2,
	$Party/PartySlot3,
	$Party/PartySlot4,
	$Party/PartySlot5,
	$Party/PartySlot6,
]
@onready var BtnSalir: Sprite2D = $Party/Salir

var _Party: Array[Pokemon] = []
var _IndiceActual: int = 0
var _TimerIconos: float = 0.0
var _Activo: bool = false
var _FrameApertura: int = -1

func _ready() -> void:
	if BGanim != null:
		BGanim.play("MovimientoBG")
	if MonAnim != null:
		MonAnim.play("Slide")
	if get_parent() == get_tree().root:
		var EquipoPrueba: Array[Pokemon] = []
		if GameData != null and GameData.JugadorData != null and not GameData.JugadorData.charParty.is_empty():
			EquipoPrueba = GameData.JugadorData.charParty
		else:
			EquipoPrueba = [
				Pokemon.Crear(SpeciesID.ID.SPECIES_BLAZIKEN, 67),
				Pokemon.Crear(SpeciesID.ID.SPECIES_TERAPAGOS_NORMAL, 50),
				Pokemon.Crear(SpeciesID.ID.SPECIES_CERULEDGE, 45),
			]
		IniciarParty(EquipoPrueba)

func IniciarParty(Equipo: Array[Pokemon]) -> void:
	_Party = Equipo
	_IndiceActual = 0
	_Activo = true
	_FrameApertura = Engine.get_process_frames()
	_RellenarSlots()
	_ActualizarSeleccion()

func _process(delta: float) -> void:
	_AnimarIconoSeleccionado(delta)
	if not _Activo or Engine.get_process_frames() == _FrameApertura:
		return

	var TotalOpciones: int = _Party.size() + 1
	var Anterior: int = _IndiceActual

	if Input.is_action_just_pressed("buttonUp"):
		_IndiceActual = wrapi(_IndiceActual - 1, 0, TotalOpciones)
	elif Input.is_action_just_pressed("buttonDown"):
		_IndiceActual = wrapi(_IndiceActual + 1, 0, TotalOpciones)
	elif Input.is_action_just_pressed("buttonRight"):
		_IndiceActual = TotalOpciones - 1
	elif Input.is_action_just_pressed("buttonLeft") and _IndiceActual == TotalOpciones - 1 and not _Party.is_empty():
		_IndiceActual = 0
	elif Input.is_action_just_pressed("buttonA"):
		if _IndiceActual == TotalOpciones - 1:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
			_Cerrar()
		else:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
			_AbrirOpcionesPokemon(_IndiceActual)
		return
	elif Input.is_action_just_pressed("buttonB"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		_Cerrar()
		return
	if _IndiceActual != Anterior:
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
		_ActualizarSeleccion()

func _RellenarSlots() -> void:
	for i in range(Slots.size()):
		var Slot: Node2D = Slots[i]
		if i >= _Party.size() or _Party[i] == null:
			Slot.visible = false
			continue
		Slot.visible = true
		var Mon: Pokemon = _Party[i]
		Mon.RecalcularStats(false)
		var DatosEspecie: SpeciesData = Mon.ObtenerEspecieData()
		var Box: Sprite2D = Slot.get_node("Box")
		var MonIcon: Sprite2D = Box.get_node("MonIcon")
		var MonName: Label = Box.get_node("MonName")
		var MonGender: Label = Box.get_node("MonGender")
		var HpBar: Sprite2D = Box.get_node("HpBar")
		var HpNumber: Label = Box.get_node("HpNumber")
		var MonNv: Label = Box.get_node("MonNv")
		var MonItem: Sprite2D = Box.get_node("MonItem")
		var Status: Sprite2D = Box.get_node("Status")
		var EsTemaChica: bool = _EsJugadoraFemenina()
		Box.texture = TEX_BOX_FEMALE if EsTemaChica else TEX_BOX_MALE
		if Mon.isEgg:
			MonGender.text = ""
		elif Mon.gender == PokemonEnums.MON_FEMALE:
			MonGender.text = "♀"
			MonGender.modulate = Color(1.0, 0.35, 0.45, 1.0)
		elif Mon.gender == PokemonEnums.MON_MALE:
			MonGender.text = "♂"
			MonGender.modulate = Color(0.25, 0.55, 1.0, 1.0)
		else:
			MonGender.text = ""
		MonName.text = Mon.ObtenerNombreVisible()
		MonNv.text = "Nv.%d" % Mon.level if not Mon.isEgg else ""
		HpNumber.text = "%d/%d" % [Mon.currentHP, Mon.maxHP] if not Mon.isEgg else ""
		var RatioHP: float = float(Mon.currentHP) / float(maxi(1, Mon.maxHP))
		HpBar.visible = not Mon.isEgg
		_AjustarBarraHP(HpBar, RatioHP)
		if RatioHP > 0.5:
			HpBar.frame = 0
		elif RatioHP > 0.2:
			HpBar.frame = 1
		else:
			HpBar.frame = 2
		if DatosEspecie != null:
			var EsHembra: bool = (Mon.gender == PokemonEnums.MON_FEMALE and DatosEspecie.iconFem != null)
			MonIcon.texture = DatosEspecie.iconFem if EsHembra else DatosEspecie.icon
			MonIcon.frame = 0
		# No hay gráfico de huevo todavía: se oculta para no revelar la especie.
		MonIcon.visible = not Mon.isEgg
		MonItem.visible = (Mon.heldItem != ItemID.ID.ITEM_NONE)
		if MAPA_STATUS_PNG.has(Mon.status) and not Mon.isEgg:
			Status.texture = MAPA_STATUS_PNG[Mon.status]
			Status.visible = true
		else:
			Status.visible = false

## El Sprite2D está centrado: al escalarlo hay que moverlo para que el borde izquierdo quede fijo.
func _AjustarBarraHP(HpBar: Sprite2D, Ratio: float) -> void:
	var Ancho: float = float(HpBar.texture.get_width()) / HpBar.hframes
	var R: float = clampf(Ratio, 0.0, 1.0)
	if R > 0.0:
		R = maxf(R, 1.0 / (Ancho * HPBAR_ESCALA)) # con vida, al menos 1 píxel
	HpBar.scale.x = HPBAR_ESCALA * R
	HpBar.position.x = HPBAR_X - Ancho * HPBAR_ESCALA * (1.0 - R) * 0.5

func _ActualizarSeleccion() -> void:
	var IndiceSalir: int = _Party.size()
	var EnSalir: bool = (_IndiceActual == IndiceSalir)
	BtnSalir.modulate = Color.WHITE if EnSalir else Color(0.65, 0.65, 0.65, 1.0)
	for i in range(_Party.size()):
		var Slot: Node2D = Slots[i]
		var Seleccionado: bool = (i == _IndiceActual)
		Slot.modulate = Color.WHITE if Seleccionado else Color(0.72, 0.72, 0.72, 1.0)
		Slot.position.x = 20.0 if Seleccionado else 12.0
		var Box: Sprite2D = Slot.get_node("Box")
		if _EsJugadoraFemenina():
			Box.texture = TEX_BOX_FEMALE_SEL if Seleccionado else TEX_BOX_FEMALE
		else:
			Box.texture = TEX_BOX_MALE_SEL if Seleccionado else TEX_BOX_MALE
		if not Seleccionado:
			var MonIcon: Sprite2D = Slot.get_node("Box/MonIcon")
			if MonIcon != null:
				MonIcon.frame = 0
	if EnSalir or _Party.is_empty():
		MonShow.visible = false
		return
	MonShow.visible = true
	var MonActivo: Pokemon = _Party[_IndiceActual]
	var Datos: SpeciesData = MonActivo.ObtenerEspecieData()
	if MonActivo.isEgg or MonActivo.gender == PokemonEnums.MON_GENDERLESS:
		MonShow.texture = TEX_SHOW_FEMALE if _EsJugadoraFemenina() else TEX_SHOW_MALE
	elif MonActivo.gender == PokemonEnums.MON_FEMALE:
		MonShow.texture = TEX_SHOW_FEMALE
	else:
		MonShow.texture = TEX_SHOW_MALE
	FrontMon.visible = not MonActivo.isEgg
	ShadowMon.visible = not MonActivo.isEgg
	if Datos != null:
		var TexFront: Texture2D
		if MonActivo.gender == PokemonEnums.MON_FEMALE:
			if MonActivo.isShiny:
				TexFront = Datos.frontShinyFem if Datos.frontShinyFem != null else Datos.frontShiny
			else:
				TexFront = Datos.frontNormalFem if Datos.frontNormalFem != null else Datos.frontNormal
		else:
			TexFront = Datos.frontShiny if MonActivo.isShiny else Datos.frontNormal
		ShadowMon.texture = TexFront
		FrontMon.texture = TexFront

func _AnimarIconoSeleccionado(delta: float) -> void:
	if _IndiceActual < 0 or _IndiceActual >= _Party.size():
		return
	_TimerIconos += delta
	var Mon: Pokemon = _Party[_IndiceActual]
	if Mon.isEgg or Mon.currentHP <= 0:
		return
	var RatioHP: float = float(Mon.currentHP) / float(maxi(1, Mon.maxHP))
	var Intervalo: float = 0.14 if RatioHP > 0.5 else (0.28 if RatioHP > 0.2 else 0.45)
	if _TimerIconos < Intervalo:
		return
	_TimerIconos = 0.0
	var MonIcon: Sprite2D = Slots[_IndiceActual].get_node_or_null("Box/MonIcon") as Sprite2D
	if MonIcon != null and MonIcon.vframes > 1:
		MonIcon.frame = 1 - MonIcon.frame

func _AbrirOpcionesPokemon(Indice: int) -> void:
	_Activo = false
	var Mon: Pokemon = _Party[Indice]
	var Opciones: Array[String] = ["Datos", "Mover", "Objeto", "Cancelar"]
	var Eleccion: int = await Multichoice.MostrarOpciones(Opciones, true, 0)
	match Eleccion:
		0:
			print("Abrir Summary Screen de: ", Mon.ObtenerNombreVisible())
		1:
			print("Modo intercambiar posición de: ", Mon.ObtenerNombreVisible())
		2:
			print("Gestionar objeto de: ", Mon.ObtenerNombreVisible())
	_Activo = true

func _EsJugadoraFemenina() -> bool:
	if GameData != null and GameData.JugadorData != null:
		return GameData.JugadorData.PlayerGender == PlayerData.PlayerGenderID.FEMALE
	return false

func _Cerrar() -> void:
	if not _Activo:
		return
	_Activo = false
	menu_cerrado.emit()
	if get_parent() != get_tree().root:
		queue_free()
