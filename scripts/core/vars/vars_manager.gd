extends Node

signal VarCambiada(ID: VarsID.ID, ViejoValor: int, NuevoValor: int)

var _Vars: Dictionary = {}

func SetVar(ID: VarsID.ID, Valor: int) -> void:
	if ID == VarsID.ID.VAR_NONE:
		return
	var Viejo: int = GetVar(ID)
	if Viejo == Valor:
		return
	if Valor == 0:
		_Vars.erase(ID)
	else:
		_Vars[ID] = Valor
	VarCambiada.emit(ID, Viejo, Valor)

func AddVar(ID: VarsID.ID, Cantidad: int) -> void:
	if ID == VarsID.ID.VAR_NONE:
		return
	SetVar(ID, GetVar(ID) + Cantidad)

func GetVar(ID: VarsID.ID) -> int:
	if ID == VarsID.ID.VAR_NONE:
		return 0
	return int(_Vars.get(ID, 0))

## Helpers para Guardar/Cargar Partida
func ObtenerTodas() -> Dictionary:
	return _Vars.duplicate()

func CargarTodas(Datos: Dictionary) -> void:
	_Vars = Datos.duplicate()
