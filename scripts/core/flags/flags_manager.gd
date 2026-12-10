extends Node

signal FlagCambiada(ID: FlagsID.ID, Valor: bool)
var _Flags: Dictionary = {}

func SetFlag(ID: FlagsID.ID) -> void:
	if ID == FlagsID.ID.FLAG_NONE:
		return
	if _Flags.get(ID, false) == true:
		return
	_Flags[ID] = true
	FlagCambiada.emit(ID, true)

func ClearFlag(ID: FlagsID.ID) -> void:
	if ID == FlagsID.ID.FLAG_NONE:
		return
	if not _Flags.has(ID):
		return
	_Flags.erase(ID)
	FlagCambiada.emit(ID, false)

func CheckFlag(ID: FlagsID.ID) -> bool:
	if ID == FlagsID.ID.FLAG_NONE:
		return false
	return bool(_Flags.get(ID, false))

## Helpers para obtener todas las flags
func ObtenerTodas() -> Dictionary:
	return _Flags.duplicate()

func CargarTodas(Datos: Dictionary) -> void:
	_Flags = Datos.duplicate()
