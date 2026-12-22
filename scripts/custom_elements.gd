@tool
extends MetroidvaniaSystem.CustomElementManager
## MetSys custom map elements for Knightmare. Required so MapView has an
## element manager; also gives us area labels on the map.


func _init() -> void:
	register_element("label", draw_label)


func draw_label(canvas_item: RID, coords: Vector3i, pos: Vector2, size: Vector2, data: String) -> void:
	if not MetSys.is_cell_discovered(coords):
		return
	var font := ThemeDB.get_default_theme().default_font
	font.draw_string(canvas_item,
		pos + Vector2(-1, -0.5) * MetSys.CELL_SIZE, data,
		HORIZONTAL_ALIGNMENT_CENTER, MetSys.CELL_SIZE.x * 3,
		14, Color(0.92, 0.88, 0.82))
