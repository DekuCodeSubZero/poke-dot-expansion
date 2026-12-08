@tool
class_name Npc
extends Entity

@export var npcController: NpcController
@export var eventScript: GDScript

var _EnEvento: bool = false

func Interactuar(jugador: Player) -> void:
	if eventScript == null or _EnEvento:
		return
	_EnEvento = true
	var NodoScript: Node = Node.new()
	NodoScript.set_script(eventScript)
	if not NodoScript is EventScript:
		push_error("NPC: el script asignado en 'eventScript' no hereda de EventScript.")
		NodoScript.free()
		_EnEvento = false
		return
	add_child(NodoScript)
	await (NodoScript as EventScript).IniciarEvento(jugador, self)
	NodoScript.queue_free()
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

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var Datos:NpcData = character as NpcData
	if Datos == null or npcController == null:
		return
	npcController.AplicarComportamiento(self, Datos.npcBehaviour, delta)
