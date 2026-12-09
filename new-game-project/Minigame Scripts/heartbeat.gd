extends Minigame

#Initialise global variables
const TAP_WINDOW_MS := 350
var beatSpeed: float
var playing: bool
var taps: int
var totalBeats: int
var tap_deadline_ms := 0
var racingHeart: bool

# Loads nodes from the scene
@onready var countDown = $CountDownLabel
@onready var title = $Title
@onready var heart = $Heart
@onready var subTitle = $SubTitle
@onready var resultLabel = $ResultLabel
@onready var heartBeatSound = $HeartBeatSound

# Picks the heart rate
func _start() -> void:
	subTitle.text = "Space or left click on each flash"
	if GameState.heartBeatRate == null:
		racingHeart = GameState.racingHeart
		
		heart.pivot_offset = heart.size / 2
		if racingHeart:
			beatSpeed = randf_range(0.3,0.5)
		else:
			beatSpeed = randf_range(0.5,1)
		GameState.heartBeatRate = beatSpeed
	else:
		beatSpeed = GameState.heartBeatRate
	startGame()

# Runs the game 
func startGame():
	playing = false
	taps = 0
	totalBeats = 0
	tap_deadline_ms = 0

	var message = ["3", "2", "1", "GO!"]
	
	if racingHeart:
		message = ["3", "3", "2", "2", "1", "1", "GO!", "GO!"]
	
	# Counts down to the player joining in
	for x in range(message.size()):
		await get_tree().create_timer(beatSpeed - 0.15).timeout
		countDown.text = message[x]
		await heartBeats()
		
	countDown.text = ""
	
	# Start taking in user input
	var gameTimer = get_tree().create_timer(10)
	playing = true
	playingGame()
	await gameTimer.timeout
	playing = false
	
	await get_tree().create_timer(1).timeout
	
	# Calculate accuracy
	var accuracy = round(calculateAccuracy())
	var passmark = 80
	
	# If heart is racing, be more lenient with the pass rate
	if racingHeart:
		passmark = 70
	
	# Checks if the player has passed
	if accuracy >= passmark:
		countDown.text = "Passed with an accuracy of " + str(accuracy) + "%!"
		if racingHeart:
			resultLabel.text = "Your heartbeat is elevated!"
		else:
			resultLabel.text = "Your heartrate is normal"
		win(2.5)
	else:
		countDown.text = "Failed! You were only " + str(accuracy) + "% accurate. Try again :("
		subTitle.text = "Watch Carefully"
		await get_tree().create_timer(3).timeout
		title.text = "TAP TO THE BEAT!"
		startGame()

# Changes the appearance of the heart and plays the beat sound
func heartBeats():
	heartBeatSound.play(0.15)
	heart.texture = preload("res://Minigame Assets/heartbeat/heart_beat.png")
	heart.scale = Vector2(1.1,1.1)
	
	await get_tree().create_timer(0.2).timeout
	heart.scale = Vector2(1,1)
	heart.texture = preload("res://Minigame Assets/heartbeat/heart_normal.png")

# Checks whether the player has tapped within the allowed time window
func _input(event: InputEvent):
	super._input(event)
	if _done or not playing or tap_deadline_ms == 0:
		return
	
	# Registers a tap if the correct input is pressed within the time window
	if event.is_action_pressed("heartBeatTap") and not event.is_echo() and Time.get_ticks_msec() <= tap_deadline_ms:
		taps += 1
		tap_deadline_ms = 0
		countDown.text = "Well timed!"
		await get_tree().create_timer(0.3).timeout
		countDown.text = ""
	else:
		countDown.text = "Nearly there!"
		await get_tree().create_timer(0.3).timeout
		countDown.text = ""

# Repeatedly plays the heartbeat and records the total number of beats
func playingGame():
	while playing:
		await get_tree().create_timer(beatSpeed - 0.15).timeout
		if not playing:
			break
		
		totalBeats += 1
		# Keep accepting a tap briefly after the heart returns to normal size.
		tap_deadline_ms = Time.get_ticks_msec() + TAP_WINDOW_MS
		await heartBeats()

# Calculates the percentage of beats the player tapped correctly
func calculateAccuracy():
	if totalBeats == 0:
		return 0.0

	return (float(taps) / totalBeats) * 100
