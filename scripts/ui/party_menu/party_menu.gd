class_name PartyMenu
extends Node2D

const ESCENA_SUMMARY: PackedScene = preload("res://scenes/ui/summary_screen/summary_screen.tscn")

const TEX_BOX_MALE: Texture2D = preload("res://graphics/ui/party_menu/box_male_normal.png")
const TEX_BOX_FEMALE: Texture2D = preload("res://graphics/ui/party_menu/box_female_normal.png")
const TEX_BOX_MALE_SEL: Texture2D = preload("res://graphics/ui/party_menu/box_male_select.png")
const TEX_BOX_FEMALE_SEL: Texture2D = preload("res://graphics/ui/party_menu/box_female_select.png")
const TEX_BOX_SWITCH1: Texture2D = preload("res://graphics/ui/party_menu/box_switch_1.png")
const TEX_BOX_SWITCH2: Texture2D = preload("res://graphics/ui/party_menu/box_switch_2.png")

const TEX_SHOW_MALE: Texture2D = preload("res://graphics/ui/party_menu/mon_show_male.png")
const TEX_SHOW_FEMALE: Texture2D = preload("res://graphics/ui/party_menu/mon_show_female.png")

const HPBAR_X: float = 16.0
const HPBAR_ESCALA: float = 1.3333334

enum Estado { CERRADO, INICIANDO, NAVEGANDO, SUBMENU, INTERCAMBIANDO, SUBPANTALLA }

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

var _EstadoActual: Estado = Estado.CERRADO
var _Party: Array[Pokemon] = []
var _MenuPadre: Node = null
var _IndiceActual: int = 0
var _IndiceOrigenMover: int = -1
var _TimerIconos: float = 0.0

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

func IniciarParty(Equipo: Array[Pokemon], MenuPadre: Node = null) -> void:
	_Party = Equipo
	_MenuPadre = MenuPadre
	_IndiceActual = 0
	_IndiceOrigenMover = -1
	_EstadoActual = Estado.INICIANDO
	MonShow.visible = true
	MonShow.texture = GameData.TexturaPorGenero(TEX_SHOW_MALE, TEX_SHOW_FEMALE)
	_RellenarSlots()
	_ActualizarSeleccion()

func _process(delta: float) -> void:
	_AnimarIconos(delta)
	match _EstadoActual:
		Estado.INICIANDO:
			_EstadoActual = Estado.NAVEGANDO
		Estado.NAVEGANDO:
			_ProcesarNavegacion()
		Estado.INTERCAMBIANDO:
			_ProcesarIntercambio()
		Estado.SUBMENU, Estado.SUBPANTALLA, Estado.CERRADO:
			pass

func _ProcesarNavegacion() -> void:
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

func _ProcesarIntercambio() -> void:
	if _Party.is_empty():
		_EstadoActual = Estado.NAVEGANDO
		return
	var Anterior: int = _IndiceActual
	if Input.is_action_just_pressed("buttonUp"):
		_IndiceActual = wrapi(_IndiceActual - 1, 0, _Party.size())
	elif Input.is_action_just_pressed("buttonDown"):
		_IndiceActual = wrapi(_IndiceActual + 1, 0, _Party.size())
	elif Input.is_action_just_pressed("buttonA"):
		if _IndiceActual != _IndiceOrigenMover:
			var Temp: Pokemon = _Party[_IndiceOrigenMover]
			_Party[_IndiceOrigenMover] = _Party[_IndiceActual]
			_Party[_IndiceActual] = Temp
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
		else:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		_IndiceOrigenMover = -1
		_EstadoActual = Estado.NAVEGANDO
		_RellenarSlots()
		_ActualizarSeleccion()
		return
	elif Input.is_action_just_pressed("buttonB"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		_IndiceOrigenMover = -1
		_EstadoActual = Estado.NAVEGANDO
		_ActualizarSeleccion()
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
		var Box: Sprite2D = Slot.get_node("Box")
		var MonIcon: Sprite2D = Box.get_node("MonIcon")
		var MonName: Label = Box.get_node("MonName")
		var MonGender: Label = Box.get_node("MonGender")
		var HpBar: Sprite2D = Box.get_node("HpBar")
		var HpNumber: Label = Box.get_node("HpNumber")
		var MonNv: Label = Box.get_node("MonNv")
		var MonItem: Sprite2D = Box.get_node("MonItem")
		var Status: Sprite2D = Box.get_node("Status")
		GameData.AplicarSombraTema([MonName, MonGender, HpNumber, MonNv], false)
		Mon.AplicarGeneroALabel(MonGender)
		MonName.text = Mon.ObtenerNombreVisible()
		MonNv.text = "Nv.%d" % Mon.level if not Mon.isEgg else ""
		HpNumber.text = "%d/%d" % [Mon.currentHP, Mon.maxHP] if not Mon.isEgg else ""
		var RatioHP: float = float(Mon.currentHP) / float(maxi(1, Mon.maxHP))
		HpBar.visible = not Mon.isEgg
		_AjustarBarraHP(HpBar, RatioHP)
		HpBar.frame = 0 if RatioHP > 0.5 else (1 if RatioHP > 0.2 else 2)
		MonIcon.texture = Mon.ObtenerIcono()
		MonIcon.frame = i % 2 if MonIcon.vframes > 1 else 0
		MonIcon.visible = not Mon.isEgg
		MonItem.visible = (Mon.heldItem != ItemID.ID.ITEM_NONE)
		Mon.AplicarStatusASprite(Status)

func _AjustarBarraHP(HpBar: Sprite2D, Ratio: float) -> void:
	var Ancho: float = float(HpBar.texture.get_width()) / HpBar.hframes
	var R: float = clampf(Ratio, 0.0, 1.0)
	if R > 0.0:
		R = maxf(R, 1.0 / (Ancho * HPBAR_ESCALA))
	HpBar.scale.x = HPBAR_ESCALA * R
	HpBar.position.x = HPBAR_X - Ancho * HPBAR_ESCALA * (1.0 - R) * 0.5

func _ActualizarSeleccion() -> void:
	var EnSalir: bool = (_IndiceActual == _Party.size())
	BtnSalir.modulate = Color.WHITE if EnSalir else Color(0.65, 0.65, 0.65, 1.0)
	var TexNormal: Texture2D = GameData.TexturaPorGenero(TEX_BOX_MALE, TEX_BOX_FEMALE)
	var TexSel: Texture2D = GameData.TexturaPorGenero(TEX_BOX_MALE_SEL, TEX_BOX_FEMALE_SEL)
	for i in range(_Party.size()):
		var Slot: Node2D = Slots[i]
		var Seleccionado: bool = (i == _IndiceActual)
		var EsOrigenMover: bool = (_EstadoActual == Estado.INTERCAMBIANDO and i == _IndiceOrigenMover)
		Slot.modulate = Color.WHITE if (Seleccionado or EsOrigenMover) else Color(0.72, 0.72, 0.72, 1.0)
		Slot.position.x = 20.0 if (Seleccionado or EsOrigenMover) else 12.0
		var Box: Sprite2D = Slot.get_node("Box")
		if EsOrigenMover:
			Box.texture = TEX_BOX_SWITCH1
		elif _EstadoActual == Estado.INTERCAMBIANDO and Seleccionado:
			Box.texture = TEX_BOX_SWITCH2
		else:
			Box.texture = TexSel if Seleccionado else TexNormal
	if EnSalir or _Party.is_empty():
		FrontMon.visible = false
		ShadowMon.visible = false
		return
	var MonActivo: Pokemon = _Party[_IndiceActual]
	FrontMon.visible = not MonActivo.isEgg
	ShadowMon.visible = not MonActivo.isEgg
	var TexFront: Texture2D = MonActivo.ObtenerTexturaFrontal()
	ShadowMon.texture = TexFront
	FrontMon.texture = TexFront

func _AnimarIconos(delta: float) -> void:
	_TimerIconos += delta
	if _TimerIconos < 0.1:
		return
	_TimerIconos = 0.0
	for i in range(_Party.size()):
		var Mon: Pokemon = _Party[i]
		if Mon == null or Mon.isEgg or Mon.currentHP <= 0:
			continue
		var MonIcon: Sprite2D = Slots[i].get_node_or_null("Box/MonIcon") as Sprite2D
		if MonIcon != null and MonIcon.vframes > 1:
			MonIcon.frame = 1 - MonIcon.frame

func _AbrirOpcionesPokemon(Indice: int) -> void:
	_EstadoActual = Estado.SUBMENU
	var Opciones: Array[String] = ["Datos", "Mover", "Objeto", "Cancelar"]
	var Eleccion: int = await Multichoice.MostrarOpcionesEn(Opciones, Vector2(345, 154))
	match Eleccion:
		0:
			_AbrirSummaryScreen(Indice)
			return
		1:
			if _Party.size() > 1:
				_IndiceOrigenMover = Indice
				_EstadoActual = Estado.INTERCAMBIANDO
				_ActualizarSeleccion()
				return
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_BUZZER)
		2:
			print("Gestionar objeto de: ", _Party[Indice].ObtenerNombreVisible())
	_EstadoActual = Estado.NAVEGANDO

func _AbrirSummaryScreen(Indice: int) -> void:
	_EstadoActual = Estado.SUBPANTALLA
	visible = false
	var Summary: SummaryScreen = ESCENA_SUMMARY.instantiate() as SummaryScreen
	get_parent().add_child(Summary)
	Summary.IniciarSummary(_Party, Indice, self)

func VolverDesdeSubpantalla(UltimoIndice: int = -1) -> void:
	if UltimoIndice >= 0 and UltimoIndice < _Party.size():
		_IndiceActual = UltimoIndice
	visible = true
	_RellenarSlots()
	_ActualizarSeleccion()
	_EstadoActual = Estado.INICIANDO

func _Cerrar() -> void:
	if _EstadoActual == Estado.CERRADO:
		return
	_EstadoActual = Estado.CERRADO
	if is_instance_valid(_MenuPadre) and _MenuPadre.has_method("VolverDesdeSubmenu"):
		_MenuPadre.VolverDesdeSubmenu()
		if get_parent() != get_tree().root:
			queue_free()
