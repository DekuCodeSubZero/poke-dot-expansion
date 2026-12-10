@tool
class_name Npc
extends Entity

@export var eventScript: GDScript
@export var LocalID: StringName = &""

var _EnEvento: bool = false

func Interactuar(jugador: Player) -> void:
	if not visible or eventScript == null or _EnEvento:
		return
	var GameStartNodo: GameStart = get_tree().get_first_node_in_group("game_start") as GameStart
	if GameStartNodo == null:
		return
	_EnEvento = true
	await GameStartNodo.EjecutarEvento(eventScript, self)
	if is_instance_valid(self):
		_EnEvento = false

func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():
		return
	if character == null:
		push_error("Npc: 'character' está vacío; asígnale un NpcData desde el Inspector.")
		return
	if not character is NpcData:
		push_error("Npc: 'character' no es un NpcData.")
		return
	if not FlagsManager.FlagCambiada.is_connected(_AlCambiarFlag):
		FlagsManager.FlagCambiada.connect(_AlCambiarFlag)
	ActualizarVisibilidadPorFlag()


func _AlCambiarFlag(ID: FlagsID.ID, _Valor: bool) -> void:
	var Datos: NpcData = character as NpcData
	if Datos == null:
		return
	if ID == Datos.flagOcultar or ID == Datos.flagMostrar:
		ActualizarVisibilidadPorFlag()

func ActualizarVisibilidadPorFlag() -> void:
	var Datos: NpcData = character as NpcData
	if Datos == null:
		return
	var DebeVerse: bool = true
	if Datos.flagMostrar != FlagsID.ID.FLAG_NONE and not FlagsManager.CheckFlag(Datos.flagMostrar):
		DebeVerse = false
	if Datos.flagOcultar != FlagsID.ID.FLAG_NONE and FlagsManager.CheckFlag(Datos.flagOcultar):
		DebeVerse = false
	visible = DebeVerse
	set_physics_process(DebeVerse)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var Datos:NpcData = character as NpcData
	if Datos == null or movementBehaviour == null:
		return
	movementBehaviour.AplicarComportamiento(self, Datos.npcBehaviour, delta)
