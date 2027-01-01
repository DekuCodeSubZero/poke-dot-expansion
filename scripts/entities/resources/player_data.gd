@tool
class_name PlayerData
extends CharacterGame

enum PlayerGenderID{MALE = 0, FEMALE = 1}

@export var PlayerID: int = 0
@export var bag: Dictionary
@export var PlayerGender: PlayerGenderID = PlayerGenderID.MALE
@export var PokedexVistos: Dictionary = {}
@export var PokedexCapturados: Dictionary = {}
@export var FormasVistas: Dictionary = {}

func _ObtenerNatDex(Especie: SpeciesID.ID) -> int:
	if Especie == SpeciesID.ID.SPECIES_NONE:
		return 0
	var Datos: SpeciesData = SpeciesDT.ObtenerDatos(Especie)
	return Datos.natDexNum if Datos != null else 0

func RegistrarVisto(Especie: SpeciesID.ID) -> void:
	var Dex: int = _ObtenerNatDex(Especie)
	if Dex <= 0:
		return
	PokedexVistos[Dex] = true
	FormasVistas[Especie] = true

func RegistrarCapturado(Especie: SpeciesID.ID) -> void:
	var Dex: int = _ObtenerNatDex(Especie)
	if Dex <= 0:
		return
	PokedexVistos[Dex] = true
	PokedexCapturados[Dex] = true
	FormasVistas[Especie] = true

func EstaVisto(Especie: SpeciesID.ID) -> bool:
	return EstaVistoDex(_ObtenerNatDex(Especie))

func EstaCapturado(Especie: SpeciesID.ID) -> bool:
	return EstaCapturadoDex(_ObtenerNatDex(Especie))

func EstaVistoDex(NatDexNum: int) -> bool:
	return NatDexNum > 0 and bool(PokedexVistos.get(NatDexNum, false))

func EstaCapturadoDex(NatDexNum: int) -> bool:
	return NatDexNum > 0 and bool(PokedexCapturados.get(NatDexNum, false))

func ObtenerTotalVistos() -> int:
	return PokedexVistos.size()

func ObtenerTotalCapturados() -> int:
	return PokedexCapturados.size()

## --- Helpers de prueba para la Pokédex ---
func LimpiarPokedex() -> void:
	PokedexVistos.clear()
	PokedexCapturados.clear()
	FormasVistas.clear()

func RellenarPokedexVistos(LimiteCantidad: int = -1) -> void:
	var Contador: int = 0
	var Revisados: Dictionary = {}
	for id_val: int in SpeciesID.ID.values():
		if id_val <= 0 or Revisados.has(id_val):
			continue
		Revisados[id_val] = true
		var Datos: SpeciesData = SpeciesDT.ObtenerDatos(id_val as SpeciesID.ID)
		if Datos == null or Datos.natDexNum <= 0:
			continue
		if not EstaVistoDex(Datos.natDexNum):
			RegistrarVisto(id_val as SpeciesID.ID)
			Contador += 1
			if LimiteCantidad > 0 and Contador >= LimiteCantidad:
				break

func RellenarPokedexCompleta(LimiteCantidad: int = -1) -> void:
	var Contador: int = 0
	var Revisados: Dictionary = {}
	for id_val: int in SpeciesID.ID.values():
		if id_val <= 0 or Revisados.has(id_val):
			continue
		Revisados[id_val] = true
		var Datos: SpeciesData = SpeciesDT.ObtenerDatos(id_val as SpeciesID.ID)
		if Datos == null or Datos.natDexNum <= 0:
			continue
		if not EstaCapturadoDex(Datos.natDexNum):
			RegistrarCapturado(id_val as SpeciesID.ID)
			Contador += 1
			if LimiteCantidad > 0 and Contador >= LimiteCantidad:
				break
