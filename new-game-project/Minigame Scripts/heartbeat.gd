extends Control

var racingHeart: bool

@onready var countDown = $CountDownLabel
@onready var title = $Title
@onready var heart = $Heart
@onready var subTitle = $SubTitle
@onready var heartBeatSound = $HeartBeatSound

var beatSpeed: float
var playing: bool
var taps: int
var totalBeats: int
var canTap: bool


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(2).timeout
	racingHeart = GameState.racingHeart
	
	heart.pivot_offset = heart.size / 2
	if racingHeart:
		beatSpeed = randf_range(0.3,0.5)
	else:
		beatSpeed = randf_range(0.5,1)

	
	for x in range(3):
		await get_tree().create_timer(beatSpeed - 0.15).timeout
		await heartBeats()
		
	startGame()
	

func startGame():
	playing = false
	taps = 0
	totalBeats = 0
	canTap = false

	var message = ["3", "2", "1", "GO!"]
	
	if racingHeart:
		message = ["3", "3", "2", "2", "1", "1", "GO!", "GO!"]
	
	for x in range(message.size()):
		await get_tree().create_timer(beatSpeed - 0.15).timeout
		countDown.text = message[x]
		await heartBeats()
		
	countDown.text = ""
	
	var gameTimer = get_tree().create_timer(10)
	playing = true
	playingGame()
	await gameTimer.timeout
	playing = false
	
	await get_tree().create_timer(1).timeout
	
	var accuracy = round(calculateAccuracy())
	var passmark = 80
	if racingHeart:
		passmark = 70
	if accuracy >= passmark:
		countDown.text = "Passed with an accuracy of " + str(accuracy) + "%!"
		if racingHeart:
			subTitle.text = "Your heart is racing!"
		else:
			subTitle.text = "Your heartrate is normal"
	else:
		countDown.text = "Failed! You were only " + str(accuracy) + "% accurate. Try again :("
		subTitle.text = "Watch Carefully"
		await get_tree().create_timer(3).timeout
		title.text = "TAP TO THE BEAT!"
		startGame()


func heartBeats():
	heartBeatSound.play(0.15)
	heart.texture = preload("res://Minigame Assets/heartbeat/heart_beat.png")
	heart.scale = Vector2(1.1,1.1)
	
	await get_tree().create_timer(0.2).timeout
	#heartBeatSound.stop()
	heart.scale = Vector2(1,1)
	heart.texture = preload("res://Minigame Assets/heartbeat/heart_normal.png")

func _input(event: InputEvent):
	if event.is_action_pressed("heartBeatTap") and not event.is_echo() and canTap and playing:
		taps += 1
		canTap = false
	
func playingGame():
	while playing:
		await get_tree().create_timer(beatSpeed - 0.15).timeout
		if not playing:
			break
		
		totalBeats += 1
		canTap = true
		await heartBeats()
		canTap = false
	
func calculateAccuracy():
	if totalBeats == 0:
		return 0.0

	return (float(taps) / totalBeats) * 100
