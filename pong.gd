extends Control

#constant measure here are in percent
const paddleInputAreaWidth: float = 35
const paddleSizeY: float = 25
const paddleEdgeOffset: float = 1.5
const ballSize: float = 2
const textSize: float = 60

#rp = right paddle
var rpDragging: bool = false
var rpDragIndex: int = 0

#lp = left paddle
var lpDragging: bool = false
var lpDragIndex: int = 0

#ball properties
var ballDirection: Vector2 = Vector2(0, 0)
#percent of width per second
var ballSpeed: float = 20.0
var ballSpeedMultiplier: float = 1.05

#game properties
var playing: bool = false
var leftScore: int = 0
var rightScore: int = 0
var blinkTimer: float = 0
var blinkPeriod: float = 0.2

# window size
var height = 0
var width = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#set window size
	height = get_viewport().size.y
	width = get_viewport().size.x
	
	#set world borders
	$topBottomBorders/bottom.position.y = height
	$rightLeftBorders/right.position.x = width
	
	#set score font size
	var theSizeTheFontShouldBe: float = height * (textSize / 100)
	var textScale: float = theSizeTheFontShouldBe/$Score.size.y
	$Score.scale = Vector2(textScale, textScale)
	$ScoreShadow.scale = $Score.scale
	
	
	#trust me the math works lol
	var theSizeThePaddlesShouldBe: float = height * (paddleSizeY/100)
	var paddleScale: float = theSizeThePaddlesShouldBe/100
	var theSizeTheBallShouldBe: float = height * (ballSize/100)
	var ballScale: float = theSizeTheBallShouldBe/10
	$RightPaddle.scale = Vector2(paddleScale, paddleScale)
	$LeftPaddle.scale = Vector2(paddleScale, paddleScale)
	$Ball.scale = Vector2(ballScale, ballScale)
	
	
	
	#execute start sequence
	updateScore()
	$LeftPaddle.position.x = width * paddleEdgeOffset / 100
	$RightPaddle.position.x = width - (width * paddleEdgeOffset / 100)
	$LeftPaddle.position.y = height/2
	$RightPaddle.position.y = height/2
	resetPositions()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if playing:
		$Ball.position.x += ballDirection.x * ballSpeed * width / 100 * delta
		$Ball.position.y += ballDirection.y * ballSpeed * width / 100 * delta
		updateScoreShadom()
	else:
		#resetPositions()
		blinkTimer += delta
		if blinkTimer > blinkPeriod:
			if leftScore == 10:
				$RightPaddle.visible = not $RightPaddle.visible
			if rightScore == 10:
				$LeftPaddle.visible = not $LeftPaddle.visible
			blinkTimer = 0

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touchLimit = (paddleInputAreaWidth/100) * width
		if event.pressed:
			if event.position.x > width - touchLimit:
				if not rpDragging:
					rpDragging = true
					rpDragIndex = event.index
			elif event.position.x < touchLimit:
				if event.pressed and not lpDragging:
					lpDragging = true
					lpDragIndex = event.index
			elif not playing:
				playing = true
				rightScore = 0
				leftScore = 0
				updateScore()
				$RightPaddle.visible = true
				$LeftPaddle.visible = true
				startGame()
		else:
			if rpDragging and event.index == rpDragIndex:
				rpDragging = false
			elif lpDragging and event.index == lpDragIndex:
					lpDragging = false
	elif event is InputEventScreenDrag:
		if event.index == rpDragIndex and rpDragging:
			$RightPaddle.position.y += event.screen_relative.y
			var halfPaddle = height * paddleSizeY / 200
			if $RightPaddle.position.y < halfPaddle:
				$RightPaddle.position.y = halfPaddle
			elif $RightPaddle.position.y > (height - halfPaddle):
				$RightPaddle.position.y = height - halfPaddle
		elif event.index == lpDragIndex and lpDragging:
			$LeftPaddle.position.y += event.screen_relative.y
			var halfPaddle = height * paddleSizeY / 200
			if $LeftPaddle.position.y < halfPaddle:
				$LeftPaddle.position.y = halfPaddle
			elif $LeftPaddle.position.y > (height - halfPaddle):
				$LeftPaddle.position.y = height - halfPaddle
				
func resetPositions() -> void:
	$Ball.position.x = width/2
	$Ball.position.y = height/2
	
	#for score text
	$Score.position.x = (width - ($Score.size.x * $Score.scale.x)) / 2
	$Score.position.y = (height - ($Score.size.y * $Score.scale.y)) / 2
	updateScoreShadom()

func startGame() -> void:
	#first part generates random number, second part decides which direction it goes
	ballDirection.x = randf_range(0.8, 1.0) * (((randi()%2)*2)-1)
	ballDirection.y = sqrt(1 - (ballDirection.x * ballDirection.x)) * (((randi()%2)*2)-1)
	ballSpeed = 20

func _on_right_paddle_area_entered(_area: Area2D) -> void:
	ballDirection.y = ($Ball.position.y - $RightPaddle.position.y) / (height * paddleSizeY / 100) * 1.99
	ballDirection.x = sqrt(1 - (ballDirection.y * ballDirection.y)) * -1
	ballSpeed *= ballSpeedMultiplier

func _on_left_paddle_area_entered(_area: Area2D) -> void:
	ballDirection.y = ($Ball.position.y - $LeftPaddle.position.y) / (height * paddleSizeY / 100) * 1.99
	ballDirection.x = sqrt(1 - (ballDirection.y * ballDirection.y))
	ballSpeed *= ballSpeedMultiplier

func _on_top_bottom_border_area_entered(_area: Area2D) -> void:
	ballDirection.y *= -1
	ballSpeed *= ballSpeedMultiplier

func _on_right_left_borders_area_entered(_area: Area2D) -> void:
	if $Ball.position.x < width/2:
		rightScore += 1
		if rightScore == 10:
			playing = false
	else:
		leftScore += 1
		if leftScore == 10:
			playing = false
	resetPositions()
	if playing: startGame()
	updateScore()
	pass

func updateScore() -> void:
	$Score.text = str(leftScore) + ":" + str(rightScore)
	$ScoreShadow.text = $Score.text

func updateScoreShadom() -> void:
	$ScoreShadow.position.x = (signed_sqrt((width/2) - $Ball.position.x)) + $Score.position.x
	$ScoreShadow.position.y = (signed_sqrt((height/2) - $Ball.position.y)) + $Score.position.y
	print($ScoreShadow.position)

func signed_sqrt(x: float) -> float:
	if x >= 0:
		return sqrt(x)
	else:
		return -sqrt(-x)
