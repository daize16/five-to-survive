extends Node

signal held_changed(id: String)

const MAX_SLOTS := 3
const INTERACT_DISTANCE := 36.0


const INSIDE_INGREDIENTS := [
	"bat_wings", "beeswax", "eye_of_newt", "widows_tears",
	"shattered_mirror", "crushed_beetles"
]

const OUTSIDE_INGREDIENTS := [
	"frog_legs", "raven_feather", "belladonna_berries",
	"mushrooms", "glow_worms", "ghost_orchid"
]

var contents := {}
var held_item := ""
var lowtemp: bool = false
var hightemp: bool = false
var racingHeart: bool = false


func new_run(locations: Array) -> void:
	#minigame test kit data. Don't change their names unless u go follow through the name changes in heartbeat.gd and temperature.gd
	lowtemp = false
	hightemp = false
	racingHeart = false

	contents.clear()
	held_item = ""
	held_changed.emit("")

	var inside := []
	var outside := []

	for location in locations:
		var id: String = location.cupboard_id

		if location.fixed_ingredient != "":
			contents[id] = [location.fixed_ingredient]
		else:
			contents[id] = []
			if location.ingredient_area == "outside":
				outside.append(location)
			else:
				inside.append(location)

	fill_locations(INSIDE_INGREDIENTS, inside)
	fill_locations(OUTSIDE_INGREDIENTS, outside)


func fill_locations(ingredient_ids: Array, locations: Array) -> void:
	var ingredients := ingredient_ids.duplicate()
	ingredients.shuffle()
	locations.shuffle()

	var slots := make_slot_list(locations)
	if ingredients.size() > slots.size():
		push_error("Too many ingredients for the available slots.")
		return

	for i in range(ingredients.size()):
		contents[slots[i]].append(ingredients[i])


func make_slot_list(locations: Array) -> Array:
	var slots := []

	for slot_number in range(MAX_SLOTS):
		for location in locations:
			if slot_number < location.ingredient_slots().size():
				slots.append(location.cupboard_id)

	return slots


func player_is_near(location: Vector2) -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	return player != null and player.global_position.distance_to(location) <= INTERACT_DISTANCE


func take_item(container_id: String, item_id: String) -> bool:
	if held_item != "":
		return false

	contents[container_id].erase(item_id)
	held_item = item_id
	held_changed.emit(item_id)
	return true


func use_held_item() -> String:
	var item := held_item
	held_item = ""
	held_changed.emit("")
	return item
