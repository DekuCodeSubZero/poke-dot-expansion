class_name MapBorderController
extends Node

const MARGEN_BORDE: int = 12

var Mapa: GameMap

func InicializarMapa(NuevoMapa: GameMap) -> void:
	Mapa = NuevoMapa
	if Mapa == null:
		return
	GenerarBordeInfinito()

func GenerarBordeInfinito() -> void:
	if Engine.is_editor_hint():
		return
	if Mapa == null or Mapa.mapAttributes == null:
		return
	if Mapa.mapAttributes.mapSize.x <= 0 or Mapa.mapAttributes.mapSize.y <= 0:
		return

	var CapaBorde: TileMapLayer = Mapa.get_node_or_null("Behaviour/Borde") as TileMapLayer
	if CapaBorde == null:
		return

	CapaBorde.visible = false
	var RectPatron: Rect2i = CapaBorde.get_used_rect()
	if not RectPatron.has_area():
		return

	var VisualBorde: TileMapLayer = TileMapLayer.new()
	VisualBorde.name = "BordeGenerado"
	VisualBorde.tile_set = CapaBorde.tile_set
	VisualBorde.z_index = CapaBorde.z_index
	Mapa.add_child(VisualBorde)

	var LimiteMapa: Rect2i = Rect2i(Vector2i.ZERO, Mapa.mapAttributes.mapSize)
	var MinX: int = -MARGEN_BORDE
	var MaxX: int = Mapa.mapAttributes.mapSize.x + MARGEN_BORDE
	var MinY: int = -MARGEN_BORDE
	var MaxY: int = Mapa.mapAttributes.mapSize.y + MARGEN_BORDE

	for x in range(MinX, MaxX):
		for y in range(MinY, MaxY):
			var CeldaDestino: Vector2i = Vector2i(x, y)
			if LimiteMapa.has_point(CeldaDestino):
				continue
			var PatronX: int = RectPatron.position.x + posmod(x, RectPatron.size.x)
			var PatronY: int = RectPatron.position.y + posmod(y, RectPatron.size.y)
			var CeldaOrigen: Vector2i = Vector2i(PatronX, PatronY)
			var SourceID: int = CapaBorde.get_cell_source_id(CeldaOrigen)
			if SourceID != -1:
				var AtlasCoords: Vector2i = CapaBorde.get_cell_atlas_coords(CeldaOrigen)
				var Alternative: int = CapaBorde.get_cell_alternative_tile(CeldaOrigen)
				VisualBorde.set_cell(CeldaDestino, SourceID, AtlasCoords, Alternative)
