extends Node

# Ingredient details. Set "icon" when the PNG filename differs from the ID.
const DATA := {
	"frog_legs":        {"name": "Frog's legs",   "color": Color("7d8a4e")},
	"spider_silk":      {"name": "Spider silk", "color": Color("d8d2c4")},
	"bat_wings":        {"name": "Bat wings",   "color": Color("4a3b52")},
	"beeswax":  {"name": "Beeswax",  "color": Color("d9a42b")},
	"eye_of_newt":      {"name": "Eye of newt",       "color": Color("c4b45a")},
	"widows_tears":     {"name": "Tears of a Widow",  "color": Color("5a8fb0")},
	"shattered_mirror": {"name": "Shattered Mirror",  "color": Color("a9b4bc")},
	"crushed_beetles":  {"name": "Crushed Beetles",   "color": Color("3a2a22")},
	"raven_feather":    {"name": "Raven Feather", "color": Color("1b1714")},
	"frozen_flame":     {"name": "Frozen Flame", "color": Color("8fd0e8")},
	"belladonna_berries": {"name": "Belladonna Berries", "color": Color("8fd0e8")},
	"mushrooms": {"name": "Mushrooms",      "color": Color("8fd0e8")},
	"gravemoss": {"name": "Grave moss",      "color": Color("8fd0e8")},
	"glow_worms": {"name": "Glow worms",      "color": Color("8fd0e8"), "icon": "glow_worm"},
	"ghost_orchid": {"name": "Ghost Orchid",      "color": Color("8fd0e8")},
	"well_water": {"name": "Well water",      "color": Color("8fd0e8")}
}

var _cache := {}

func all_ids() -> Array:
	return DATA.keys()

func display_name(id: String) -> String:
	return DATA[id]["name"]

func get_texture(id: String) -> Texture2D:
	if _cache.has(id):
		return _cache[id]
	var tex: Texture2D
	var icon_filename: String = DATA[id].get("icon", id)
	var path := "res://assets/ingredients/%s.png" % icon_filename
	if ResourceLoader.exists(path):
		tex = load(path)
	else:
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		img.fill(DATA[id]["color"])
		tex = ImageTexture.create_from_image(img)
	_cache[id] = tex
	return tex
