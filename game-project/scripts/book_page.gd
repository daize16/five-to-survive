extends PanelContainer

# the page backgrounds are added in the inspector
@export var page_textures: Array[Texture2D]

# which background this page is using
var page_variant := 0

func show_page(page_number: int) -> void:
	# loop back to the first background after the last one
	page_variant = (page_number - 1) % page_textures.size()
	# draw the page again with the new background
	queue_redraw()

func _draw() -> void:
	if not page_textures.is_empty():
		# the texture is 100 by 111 so this draws it at double size
		draw_texture_rect(page_textures[page_variant], Rect2(0, 0, 200, 222), false)
