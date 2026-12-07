extends PanelContainer

@export var page_textures: Array[Texture2D]

var page_variant := 0

func show_page(page_number: int) -> void:
	page_variant = (page_number - 1) % page_textures.size()
	queue_redraw()

func _draw() -> void:
	if not page_textures.is_empty():
		# the 100 × 111 texture draws at exactly twice its pixel size
		draw_texture_rect(page_textures[page_variant], Rect2(0, 0, 200, 222), false)
