extends Node

signal held_changed(ingredient_id: String)

const MAX_SLOTS := 3
const INTERACT_DISTANCE := 36.0
const THORN_MINIGAME := "res://Minigame Scenes/bush.tscn"

#shuffled in inside locations
const INSIDE_INGREDIENTS := [
	"bat_wings", "beeswax", "eye_of_newt", "widows_tears",
	"shattered_mirror", "crushed_beetles"
]

#shuffled in outside locations
const OUTSIDE_INGREDIENTS := [
	"frog_legs", "raven_feather", "belladonna_berries",
	"mushrooms", "glow_worms", "ghost_orchid"
]

var contents := {}
var held_item := ""

#for start screen
var play_wake_intro := false

#tracking whether player has temperature symptoms
var lowtemp: bool = false
var hightemp: bool = false
#tracking whether player has racing heart symptom
var racingHeart: bool = false



# minigame answers
var morsecode := {}
var mazeInfo := {}
var heartBeatRate = null
var anagrams_by_ingredient := {}
var current_ingredient_id = null


#assigning a minigame to each ingredient at the start of a playthrough
var ingredient_minigames: Dictionary[String, String] = {}


func new_run(locations: Array, minigame_paths: Array[String], recipe_ingredients: Array) -> void:
	lowtemp = false
	hightemp = false
	racingHeart = false
	anagrams_by_ingredient.clear()
	morsecode.clear()
	mazeInfo.clear()
	current_ingredient_id = ""
	
	#reset ingredients, assingments and held item from previous runs
	contents.clear()
	ingredient_minigames.clear()
	held_item = ""
	held_changed.emit("")
	
	var inside_locations := []
	var outside_locations := []
	for location in locations:
		var cupboard_id: String = location.cupboard_id
		contents[cupboard_id] = []
			
		# the thermometer and stethoscope tables have their own tests, leave ingredients lists empty
		if location.minigame_scene != null:
			continue 

		# the well, web, flame stand and grave have fixed ingredients
		if location.fixed_ingredient != "":
			contents[cupboard_id].append(location.fixed_ingredient)
		elif location.ingredient_area == "outside":
			outside_locations.append(location)
		else:
			inside_locations.append(location)

	# Shuffle each ingredient pool into the locations set to that area in the Inspector.
	fill_locations(INSIDE_INGREDIENTS, inside_locations)
	fill_locations(OUTSIDE_INGREDIENTS, outside_locations)
	assign_minigames(minigame_paths, recipe_ingredients)

#assigning an individual minigame to an individual ingredient at start of a playthrough
func assign_minigames(minigame_paths: Array[String], recipe_ingredients: Array) -> void:
	var ingredient_ids: Array[String] = []
	for items in contents.values():
		for ingredient_id: String in items:
			ingredient_ids.append(ingredient_id)

	var games := minigame_paths.duplicate()
	if games.is_empty() or games.size() > ingredient_ids.size():
		push_error("can't assign every minigame to an ingredient")
		#this won't happen with current hardcoded stuff but in case for future edits !!
		return

	# Give the thorn game to one ingredient from either bush.
	var bush_ingredients: Array = contents.get("bush", []) + contents.get("berry_bush", [])
	if THORN_MINIGAME in games and not bush_ingredients.is_empty():
		var thorn_ingredient: String = bush_ingredients.pick_random()
		ingredient_minigames[thorn_ingredient] = THORN_MINIGAME
		ingredient_ids.erase(thorn_ingredient)
		games.erase(THORN_MINIGAME)

	# Leftover ingredients need at least one game from the random pool.
	if games.is_empty() and not ingredient_ids.is_empty():
		push_error("No minigames left for the other ingredients")
		return

	games.shuffle()
	var unused_games := games.duplicate()

	# Give each recipe ingredient a different minigame.
	for ingredient_id: String in recipe_ingredients:
		# A bush ingredient may already have the thorn minigame.
		if ingredient_minigames.has(ingredient_id):
			continue

		if unused_games.is_empty():
			push_error("Not enough different minigames for this recipe.")
			return

		ingredient_minigames[ingredient_id] = unused_games.pop_back()
		ingredient_ids.erase(ingredient_id)

	# Shuffle the other ingredients and use every remaining game once before repeating.
	ingredient_ids.shuffle()
	for ingredient_id in ingredient_ids:
		if unused_games.is_empty():
			ingredient_minigames[ingredient_id] = games.pick_random()
		else:
			ingredient_minigames[ingredient_id] = unused_games.pop_back()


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


#slots for items to go in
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


func take_item(cupboard_id: String, ingredient_id: String) -> bool:
	# the player can hold one item and it must still be here
	if held_item != "" or not contents.get(cupboard_id, []).has(ingredient_id):
		return false

	#move the ingredient from the cupboard to players hand
	contents[cupboard_id].erase(ingredient_id)
	held_item = ingredient_id
	held_changed.emit(ingredient_id)
	return true

#when the player add an item to the cauldron
func use_held_item() -> String:
	var item := held_item
	held_item = ""
	held_changed.emit("")
	return item
