class_name TrainerCard
extends CanvasLayer

const TEXT_BG_M: Texture2D = preload("res://graphics/ui/trainer_card/bg.png")
const TEXT_BG_F: Texture2D = preload("res://graphics/ui/trainer_card/bg_f.png")
const TEXT_CARD_M: Texture2D = preload("res://graphics/ui/trainer_card/card.png")
const TEXT_CARD_F: Texture2D = preload("res://graphics/ui/trainer_card/card_f.png")

enum Estado { CERRADO, INICIANDO, NAVEGANDO }

@onready var BG: Sprite2D = $BG
@onready var Card: Sprite2D = $Card
@onready var Pnombre: Label = $Card/Nombre
@onready var Pdinero: Label = $Card/Dinero
@onready var Pdex: Label = $Card/Dex ## --para más adelante--
@onready var Ptiempo: Label = $Card/Tiempo
@onready var Pfecha: Label = $Card/Fecha
@onready var Pid: Label = $Card/ID
@onready var Ptrainer: Sprite2D = $Card/Trainer
@onready var Pmedallas: Array[Sprite2D] = [] ## --para más adelante--

var _EstadoActual: Estado = Estado.CERRADO
var _MenuPadre: Node = null

func _ready() -> void:
	layer = 95
	if get_parent() == get_tree().root:
		IniciarCard(null)

func IniciarCard(MenuPadre: Node = null) -> void:
	_MenuPadre = MenuPadre
	_EstadoActual = Estado.INICIANDO
	BG.texture = GameData.TexturaPorGenero(TEXT_BG_M, TEXT_BG_F)
	Card.texture = GameData.TexturaPorGenero(TEXT_CARD_M, TEXT_CARD_F)
	GameData.AplicarSombraTema([Pnombre, Pdinero, Pdex, Ptiempo, Pfecha, Pid], false)
	AplicarDatos()

func _process(_delta: float) -> void:
	match _EstadoActual:
		Estado.INICIANDO:
			_EstadoActual = Estado.NAVEGANDO
		Estado.NAVEGANDO:
			if Input.is_action_just_pressed("buttonB") or Input.is_action_just_pressed("buttonStart"):
				MusicManager.ReproducirSe(MusicID.SoundEffectID.SE_GUI_SEL_CANCEL)
				_Cerrar()
		Estado.CERRADO:
			pass

func AplicarDatos() -> void:
	if GameData == null or GameData.JugadorData == null:
		return
	var Datos: PlayerData = GameData.JugadorData
	Pnombre.text = "Nombre: %s" % Datos.charName
	Pid.text = "ID: %06d" % (Datos.PlayerID % 1000000)
	Pdinero.text = "Dinero: $%s" % _FormatearMiles(Datos.charMoney)
	Ptiempo.text = "Tiempo: %s" % SaveManager.FormatearTiempo(SaveManager.TiempoJugado)
	Pfecha.text = "Comienzo: %s" % SaveManager.FechaInicio
	Ptrainer.texture = ConseguirGrafico()

func ConseguirGrafico() -> Texture2D:
	var ID: ObjEvents.trainerID = GameData.JugadorData.charTrainerSprite
	if not ObjEvents.TieneTrainerSprite(ID):
		return null
	var Ruta: String = ObjEvents.trainerGraphics[ID]
	if Ruta.is_empty() or not ResourceLoader.exists(Ruta):
		return null
	return load(Ruta) as Texture2D

func _FormatearMiles(Valor: int) -> String:
	var Txt: String = str(Valor)
	var Resultado: String = ""
	var Contador: int = 0
	for i in range(Txt.length() - 1, -1, -1):
		if Contador > 0 and Contador % 3 == 0:
			Resultado = "," + Resultado
		Resultado = Txt[i] + Resultado
		Contador += 1
	return Resultado

func _Cerrar() -> void:
	if _EstadoActual == Estado.CERRADO:
		return
	_EstadoActual = Estado.CERRADO
	if is_instance_valid(_MenuPadre) and _MenuPadre.has_method("VolverDesdeSubmenu"):
		_MenuPadre.VolverDesdeSubmenu()
	if get_parent() != get_tree().root:
		queue_free()
