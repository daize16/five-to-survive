extends CanvasLayer

const AILMENTS := [
	{
		"name": "Aloria",
		"symptoms": ["Shakiness", "Dizziness", "Twitching"],
		"cure": ["spider_silk", "bat_wings", "well_water", "shattered_mirror"]
	},
	{
		"name": "Crimson Pox",
		"symptoms": ["Elevated Heartbeat", "Nausea", "Shakiness", "Dizziness"],
		"cure": ["shattered_mirror", "ghost_orchid", "eye_of_newt", "mushrooms"]
	},
	{
		"name": "Arsenic Poisoning",
		"symptoms": ["Nausea", "Elevated Heartbeat", "Hearing Voices", "Twitching"],
		"cure": ["eye_of_newt", "bat_wings", "beeswax", "glow_worms"]
	},
	{
		"name": "Shiverrot",
		"symptoms": ["Freezing", "Twitching", "Fainting"],
		"cure": ["glow_worms", "beeswax", "crushed_beetles", "eye_of_newt"]
	},
	{
		"name": "Shadowlung",
		"symptoms": ["Elevated Heartbeat", "Twitching", "Dizziness"],
		"cure": ["mushrooms", "bat_wings", "frozen_flame", "raven_feather"]
	},
	{
		"name": "Nightshade's Kiss",
		"symptoms": ["Hallucinations", "Fainting", "Shakiness"],
		"cure": ["ghost_orchid", "widows_tears", "belladonna_berries", "frog_legs"]
	},
	{
		"name": "Withering Wart",
		"symptoms": ["Shakiness", "Overheating", "Fainting"],
		"cure": ["spider_silk", "mushrooms", "frog_legs", "raven_feather"]
	},
	{
		"name": "Wolfsbane's Bite",
		"symptoms": ["Nausea", "Hallucinations", "Hearing Voices"],
		"cure": ["bat_wings", "well_water", "widows_tears", "frozen_flame"]
	},
	{
		"name": "Banshee's Breath",
		"symptoms": ["Hearing Voices", "Hallucinations", "Fainting", "Dizziness"],
		"cure": ["frozen_flame", "gravemoss", "mushrooms", "well_water"]
	},
	{
		"name": "Foxglove Fever",
		"symptoms": ["Overheating", "Nausea", "Twitching", "Hallucinations"],
		"cure": ["frozen_flame", "well_water", "spider_silk", "eye_of_newt"]
	},
	{
		"name": "Hollow Heart",
		"symptoms": ["Freezing", "Fainting", "Shakiness"],
		"cure": ["widows_tears", "spider_silk", "crushed_beetles", "gravemoss"]
	},
	{
		"name": "Necrosis of the Night",
		"symptoms": ["Elevated Heartbeat", "Freezing", "Hallucinations", "Dizziness"],
		"cure": ["gravemoss", "bat_wings", "belladonna_berries", "crushed_beetles"]
	}
]

const FIRST_AILMENT_PAGE = 3

var sorted_ailments = []
var current_ailment_index = -1

@onready var overlay = $Overlay
@onready var left_page = $Overlay/BookSpread/LeftPage
@onready var right_page = $Overlay/BookSpread/RightPage
@onready var left_header = $Overlay/BookSpread/LeftPage/LeftMargin/LeftLayout/LeftHeader
@onready var index_left = $Overlay/BookSpread/LeftPage/LeftMargin/LeftLayout/IndexColumnLeft
@onready var left_entry = $Overlay/BookSpread/LeftPage/LeftMargin/LeftLayout/AilmentText
@onready var right_title = $Overlay/BookSpread/RightPage/RightMargin/RightLayout/AilmentTitle
@onready var index_right = $Overlay/BookSpread/RightPage/RightMargin/RightLayout/IndexColumnRight
@onready var right_entry = $Overlay/BookSpread/RightPage/RightMargin/RightLayout/AilmentText
@onready var left_page_number = $Overlay/BookSpread/LeftPage/LeftMargin/LeftLayout/LeftPageNumber
@onready var right_page_number = $Overlay/BookSpread/RightPage/RightMargin/RightLayout/RightPageNumber
@onready var contents_button: Button = $Overlay/BookSpread/LeftPage/LeftMargin/LeftLayout/ContentsButton
@onready var close_button = $Overlay/BookSpread/RightPage/RightMargin/RightLayout/CloseButton
@onready var previous_button = $Overlay/BookSpread/PreviousButton
@onready var next_button = $Overlay/BookSpread/NextButton
@onready var spider = $Spider


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("book_ui")

	sorted_ailments = AILMENTS.duplicate()
	sorted_ailments.sort_custom(func(a, b): return a["name"] < b["name"])

	fill_index(index_left, 0)
	fill_index(index_right, 6)

	previous_button.pressed.connect(previous_page)
	next_button.pressed.connect(next_page)
	contents_button.pressed.connect(show_index)
	close_button.pressed.connect(close_book)

	show_index()
	overlay.hide()


func _input(event):
	if not overlay.visible:
		return

	if event.is_action_pressed("ui_left"):
		previous_page()
	elif event.is_action_pressed("ui_right"):
		next_page()
	elif event.is_action_pressed("ui_cancel"):
		close_book()
	else:
		return

	get_viewport().set_input_as_handled()


func fill_index(column, start):
	for i in range(start, min(start + 6, sorted_ailments.size())):
		var row = HBoxContainer.new()

		var name_label = Label.new()
		name_label.text = sorted_ailments[i]["name"]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var page_label = Label.new()
		page_label.text = "p. %02d" % (FIRST_AILMENT_PAGE + i)

		row.add_child(name_label)
		row.add_child(page_label)
		column.add_child(row)


func show_index():
	current_ailment_index = -1

	left_header.text = "Book of Common Ailments"
	right_title.text = "Index"

	index_left.show()
	index_right.show()
	left_entry.hide()
	right_entry.hide()
	show_page_numbers(1)

	previous_button.disabled = true
	next_button.disabled = false
	contents_button.disabled = true


func show_ailment(index):
	current_ailment_index = index
	index_left.hide()
	index_right.hide()

	fill_ailment_page(index, left_header, left_entry)
	fill_ailment_page(index + 1, right_title, right_entry)
	show_page_numbers(FIRST_AILMENT_PAGE + index)

	previous_button.disabled = false
	next_button.disabled = index + 2 >= sorted_ailments.size()
	contents_button.disabled = false


func fill_ailment_page(index: int, title: Label, entry: RichTextLabel) -> void:
	if index >= sorted_ailments.size():
		title.text = ""
		entry.hide()
		return

	var ailment = sorted_ailments[index]
	var cure_names: Array[String] = []
	for ingredient_id in ailment["cure"]:
		cure_names.append(IngredientDB.display_name(ingredient_id))

	title.text = ailment["name"]
	entry.text = "\n[font_size=%d][b]Symptoms[/b][/font_size]\n" + ", ".join(ailment["symptoms"])
	var heading_size := title.get_theme_font_size("font_size")
	entry.text += "\n\n[font_size=%d][b]Antidote[/b][/font_size]\n" % heading_size
	entry.text += ", ".join(cure_names)
	entry.show()


func show_page_numbers(left_number: int) -> void:
	left_page.show_page(left_number)
	right_page.show_page(left_number + 1)
	left_page_number.text = "— %02d —" % left_number
	right_page_number.text = "— %02d —" % (left_number + 1)


func previous_page():
	if current_ailment_index == 0:
		show_index()
	elif current_ailment_index > 0:
		show_ailment(current_ailment_index - 2)


func next_page():
	if current_ailment_index == -1:
		show_ailment(0)
	elif current_ailment_index + 2 < sorted_ailments.size():
		show_ailment(current_ailment_index + 2)


func open_book():
	if overlay.visible:
		return
		
	try_spider()
	
	var cupboard = get_parent().get_node_or_null("CupboardPopup")
	if cupboard and cupboard.visible:
		cupboard.close()
	
	overlay.show()
	get_tree().paused = true


func close_book():
	overlay.hide()
	spider.hide()
	get_tree().paused = false


func try_spider():
	if randi_range(1,2) == 1:
		spider.visible = true
		spider.play("scurry")

		# Random starting position on the screen
		spider.position = Vector2(
			randf_range(20, 460),
			randf_range(20, 250)
		)

		# Pick a random edge to crawl towards
		var end_position: Vector2

		match randi_range(0, 3):
			0: # Left
				end_position = Vector2(-40, randf_range(0, 270))
			1: # Right
				end_position = Vector2(520, randf_range(0, 270))
			2: # Top
				end_position = Vector2(randf_range(0, 480), -40)
			3: # Bottom
				end_position = Vector2(randf_range(0, 480), 310)
				
		var direction = (end_position - spider.position).normalized()
		spider.rotation = direction.angle() - PI / 2
		
		# Crawl off screen
		var tween = create_tween()
		tween.tween_property(spider, "position", end_position, 2.0)

		await tween.finished

		spider.visible = false
		spider.stop()
