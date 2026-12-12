@tool
class_name MapSection
extends RefCounted

enum mapID {
	MAPSEC_NONE = 0,
	MAPSEC_PRADO_NATAL = 1,
	MAPSEC_PUEBLO_ALBA = 2,
}

enum mapRegionID {
	REGION_NONE = 0,
	REGION_VALTHERION = 1
}

const mapScene: Dictionary = {
	mapID.MAPSEC_NONE: "",
	mapID.MAPSEC_PRADO_NATAL: "res://scenes/map/prado_natal/prado_natal.tscn",
	mapID.MAPSEC_PUEBLO_ALBA: "res://scenes/map/pueblo_alba/pueblo_alba.tscn"
}



