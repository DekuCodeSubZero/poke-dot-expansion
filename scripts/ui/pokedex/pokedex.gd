class_name Pokedex
extends CanvasLayer

const TEX_DEX_BOX_M: Texture2D = preload("res://graphics/ui/pokedex/dex_box.png")
const TEX_DEX_BOX_F: Texture2D = preload("res://graphics/ui/pokedex/dex_box_f.png")
const TEX_SLOT_M: Texture2D = preload("res://graphics/ui/pokedex/slot_mon.png")
const TEX_SLOT_F: Texture2D = preload("res://graphics/ui/pokedex/slot_mon_f.png")

enum Estado { CERRADO, INICIANDO, NAVEGANDO }

@onready var BGanim: AnimationPlayer = $BGanim
@onready var DexBox: Sprite2D = $DexBox
@onready var MonSprite: Sprite2D = $DexBox/Mon
@onready var SeenLabel: Label = $DexBox/Seen
@onready var CaptureLabel: Label = $DexBox/Capture
@onready var Slots: Array[Node] = $Slots.get_children()

var _EstadoActual: Estado = Estado.CERRADO
var _MenuPadre: Node = null
var _ListaEspecies: Array[SpeciesID.ID] = []
var _FormasPorDex: Dictionary = {}
var _IndiceActual: int = 0
var _InicioVentana: int = 0
var _TimerIconos: float = 0.0
var _TimerMantener: float = 0.0
var _DirMantenida: int = 0

func _ready() -> void:
	layer = 95
	if BGanim != null:
		BGanim.play("MovimientoBG")
	if get_parent() == get_tree().root:
		IniciarPokedex(null)

func IniciarPokedex(MenuPadre: Node = null) -> void:
	_MenuPadre = MenuPadre
	_EstadoActual = Estado.INICIANDO
	_ConstruirListaEspecies()
	_AplicarTemaJugador()
	_ActualizarContadores()
	_IndiceActual = 0
	_InicioVentana = 0
	_RefrescarLista()

func _ConstruirListaEspecies() -> void:
	_ListaEspecies.clear()
	_FormasPorDex.clear()
	var PrincipalPorDex: Dictionary = {}
	var RevisadosID: Dictionary = {}
	for id_val: int in SpeciesID.ID.values():
		if id_val <= 0 or RevisadosID.has(id_val):
			continue
		RevisadosID[id_val] = true
		var Especie: SpeciesID.ID = id_val as SpeciesID.ID
		var Datos: SpeciesData = SpeciesDT.ObtenerDatos(Especie)
		if Datos == null or Datos.natDexNum <= 0:
			continue
		var Dex: int = Datos.natDexNum
		if not _FormasPorDex.has(Dex):
			_FormasPorDex[Dex] = []
		_FormasPorDex[Dex].append(Especie)
		if not PrincipalPorDex.has(Dex):
			PrincipalPorDex[Dex] = Especie
	var Numeros: Array = PrincipalPorDex.keys()
	Numeros.sort()
	for Num: int in Numeros:
		_ListaEspecies.append(PrincipalPorDex[Num])

func _process(delta: float) -> void:
	_AnimarIconos(delta)
	match _EstadoActual:
		Estado.INICIANDO:
			_EstadoActual = Estado.NAVEGANDO
		Estado.NAVEGANDO:
			_ProcesarNavegacion(delta)
		Estado.CERRADO:
			pass

func _ProcesarNavegacion(delta: float) -> void:
	if _ListaEspecies.is_empty():
		return
	var Salto: int = 0
	if Input.is_action_just_pressed("buttonUp"):
		Salto = -1
		_DirMantenida = -1
		_TimerMantener = 0.35
	elif Input.is_action_just_pressed("buttonDown"):
		Salto = 1
		_DirMantenida = 1
		_TimerMantener = 0.35
	elif Input.is_action_just_pressed("buttonLeft") or Input.is_action_just_pressed("buttonL"):
		Salto = -10
	elif Input.is_action_just_pressed("buttonRight") or Input.is_action_just_pressed("buttonR"):
		Salto = 10
	elif Input.is_action_pressed("buttonUp") and _DirMantenida == -1:
		_TimerMantener -= delta
		if _TimerMantener <= 0.0:
			Salto = -1
			_TimerMantener = 0.06
	elif Input.is_action_pressed("buttonDown") and _DirMantenida == 1:
		_TimerMantener -= delta
		if _TimerMantener <= 0.0:
			Salto = 1
			_TimerMantener = 0.06
	else:
		_DirMantenida = 0
	if Salto != 0:
		var Anterior: int = _IndiceActual
		_IndiceActual = wrapi(_IndiceActual + Salto, 0, _ListaEspecies.size())
		if _IndiceActual != Anterior:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CURSOR)
			_AjustarVentana()
			_RefrescarLista()
		return
	if Input.is_action_just_pressed("buttonA"):
		var EspecieActual: SpeciesID.ID = _ListaEspecies[_IndiceActual]
		var Datos: SpeciesData = SpeciesDT.ObtenerDatos(EspecieActual)
		var Dex: int = Datos.natDexNum if Datos != null else 0
		if _EstaVistoDex(Dex):
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_DECISION)
			print("Abrir ficha detallada de: ", Datos.speciesName)
		else:
			MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_BUZZER)
	elif Input.is_action_just_pressed("buttonB") or Input.is_action_just_pressed("buttonStart"):
		MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
		_Cerrar()

func _AjustarVentana() -> void:
	var TotalSlots: int = Slots.size()
	if _IndiceActual < _InicioVentana:
		_InicioVentana = _IndiceActual
	elif _IndiceActual >= _InicioVentana + TotalSlots:
		_InicioVentana = _IndiceActual - TotalSlots + 1
	_InicioVentana = clampi(_InicioVentana, 0, maxi(0, _ListaEspecies.size() - TotalSlots))

func _RefrescarLista() -> void:
	var EsChica: bool = GameData.EsJugadoraFemenina()
	var TexSlot: Texture2D = TEX_SLOT_F if (EsChica and ResourceLoader.exists("res://graphics/ui/pokedex/slot_mon_f.png")) else TEX_SLOT_M
	for i in range(Slots.size()):
		var Slot: Sprite2D = Slots[i] as Sprite2D
		var IdxLista: int = _InicioVentana + i
		if IdxLista >= _ListaEspecies.size():
			Slot.visible = false
			continue
		Slot.visible = true
		Slot.texture = TexSlot
		var Especie: SpeciesID.ID = _ListaEspecies[IdxLista]
		var Datos: SpeciesData = SpeciesDT.ObtenerDatos(Especie)
		var Dex: int = Datos.natDexNum if Datos != null else 0
		var Seleccionado: bool = (IdxLista == _IndiceActual)
		var Visto: bool = _EstaVistoDex(Dex)
		var Capturado: bool = _EstaCapturadoDex(Dex)
		Slot.modulate = Color.WHITE if Seleccionado else Color(0.72, 0.72, 0.72, 1.0)
		Slot.position.x = 327.0 if Seleccionado else 335.0
		var IconMon: Sprite2D = Slot.get_node("IconMon")
		var StatusIcon: Sprite2D = Slot.get_node("Status")
		var DexNumLbl: Label = Slot.get_node("DexNumber")
		var MonNameLbl: Label = Slot.get_node("MonName")
		DexNumLbl.text = "%04d" % Dex
		StatusIcon.visible = Capturado
		if Datos != null and Datos.icon != null:
			IconMon.visible = true
			IconMon.texture = Datos.icon
		else:
			IconMon.visible = false
		if Capturado:
			MonNameLbl.text = Datos.speciesName if Datos != null else "???"
			IconMon.modulate = Color.WHITE
		elif Visto:
			MonNameLbl.text = Datos.speciesName if Datos != null else "???"
			IconMon.modulate = Color(0.45, 0.45, 0.45, 1.0)
		else:
			MonNameLbl.text = "-----"
			IconMon.modulate = Color.BLACK
	_ActualizarVistaPreviaIzquierda()

func _ActualizarVistaPreviaIzquierda() -> void:
	if _ListaEspecies.is_empty():
		MonSprite.visible = false
		return
	var Especie: SpeciesID.ID = _ListaEspecies[_IndiceActual]
	var Datos: SpeciesData = SpeciesDT.ObtenerDatos(Especie)
	var Dex: int = Datos.natDexNum if Datos != null else 0
	var Visto: bool = _EstaVistoDex(Dex)
	var Capturado: bool = _EstaCapturadoDex(Dex)
	if Datos != null and Datos.frontNormal != null:
		MonSprite.visible = true
		MonSprite.texture = Datos.frontNormal
		if Capturado:
			MonSprite.modulate = Color.WHITE
		elif Visto:
			MonSprite.modulate = Color(0.45, 0.45, 0.45, 1.0)
		else:
			MonSprite.modulate = Color.BLACK
	else:
		MonSprite.visible = false

func _AnimarIconos(delta: float) -> void:
	_TimerIconos += delta
	if _TimerIconos < 0.12:
		return
	_TimerIconos = 0.0
	for i in range(Slots.size()):
		var IdxLista: int = _InicioVentana + i
		if IdxLista != _IndiceActual:
			var IconInactivo: Sprite2D = Slots[i].get_node_or_null("IconMon") as Sprite2D
			if IconInactivo != null:
				IconInactivo.frame = 0
			continue
		var IconActivo: Sprite2D = Slots[i].get_node_or_null("IconMon") as Sprite2D
		if IconActivo != null and IconActivo.visible and IconActivo.vframes > 1:
			IconActivo.frame = 1 - IconActivo.frame

func _ActualizarContadores() -> void:
	var Vistos: int = GameData.JugadorData.ObtenerTotalVistos() if (GameData != null and GameData.JugadorData != null) else 0
	var Capturados: int = GameData.JugadorData.ObtenerTotalCapturados() if (GameData != null and GameData.JugadorData != null) else 0
	SeenLabel.text = "Vistos: %d" % Vistos
	CaptureLabel.text = "Capturas: %d" % Capturados

func _EstaVistoDex(NatDexNum: int) -> bool:
	if GameData != null and GameData.JugadorData != null:
		return GameData.JugadorData.EstaVistoDex(NatDexNum)
	return false

func _EstaCapturadoDex(NatDexNum: int) -> bool:
	if GameData != null and GameData.JugadorData != null:
		return GameData.JugadorData.EstaCapturadoDex(NatDexNum)
	return false

func _AplicarTemaJugador() -> void:
	var EsChica: bool = GameData.EsJugadoraFemenina()
	if EsChica and ResourceLoader.exists("res://graphics/ui/pokedex/dex_box_f.png"):
		DexBox.texture = TEX_DEX_BOX_F
	else:
		DexBox.texture = TEX_DEX_BOX_M
	GameData.AplicarSombraTema([SeenLabel, CaptureLabel], false)
	for Slot in Slots:
		GameData.AplicarSombraTema([Slot.get_node("DexNumber"), Slot.get_node("MonName")], false)

func _Cerrar() -> void:
	if _EstadoActual == Estado.CERRADO:
		return
	_EstadoActual = Estado.CERRADO
	if is_instance_valid(_MenuPadre) and _MenuPadre.has_method("VolverDesdeSubmenu"):
		_MenuPadre.VolverDesdeSubmenu()
	if get_parent() != get_tree().root:
		queue_free()
