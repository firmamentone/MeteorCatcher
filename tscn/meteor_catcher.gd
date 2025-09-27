extends Node2D

var catcher: Node2D
var spawn_timer: Timer
var game_started: bool = false
var meteor_scene: PackedScene

# Score related variables
var score: int = 0
@onready var score_label: Label = $scoreLabel
@onready var gameover_label: Label = $gameoverLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Add self to main_game group for easy access by other nodes
	add_to_group("main_game")
	add_to_group("meteor_catcher")
	
	print("[MeteorCatcher] Scene initialization started")
	
	# Load the catcher scene
	var catcher_scene = preload("res://tscn/catcher.tscn")
	print("[MeteorCatcher] Catcher scene loaded successfully")
	
	# Instantiate the catcher
	catcher = catcher_scene.instantiate()
	
	# Position the catcher at the bottom center of the screen
	var viewport_size = get_viewport().get_visible_rect().size
	catcher.position = Vector2(viewport_size.x / 2, viewport_size.y - 50)
	print("[MeteorCatcher] Catcher position set to: ", catcher.position)
	
	# Add it to the scene
	add_child(catcher)
	print("[MeteorCatcher] Catcher added to scene")
	
	# Get the spawn timer reference
	spawn_timer = get_node("SpawTimer")
	if spawn_timer:
		print("[MeteorCatcher] SpawnTimer reference acquired successfully")
		# Configure spawn timer
		spawn_timer.wait_time = 2.0  # Spawn a meteor every 2 seconds
		spawn_timer.timeout.connect(_on_spawn_timer_timeout)
		print("[MeteorCatcher] SpawnTimer configured with 2 second interval")
	else:
		print("[MeteorCatcher] WARNING: Could not acquire SpawnTimer reference")
	
	# Load the meteor scene
	meteor_scene = preload("res://tscn/meteor.tscn")
	if meteor_scene:
		print("[MeteorCatcher] Meteor scene loaded successfully")
	else:
		print("[MeteorCatcher] WARNING: Could not load meteor scene")
	
	# Initially disable catcher movement
	if catcher.has_method("set_movement_enabled"):
		catcher.set_movement_enabled(false)
		print("[MeteorCatcher] Catcher movement disabled, waiting for game to start")
	else:
		print("[MeteorCatcher] WARNING: Catcher does not have set_movement_enabled method")
	
	# Initialize score display
	update_score_display()
	
	# Initialize game over label
	if gameover_label:
		gameover_label.visible = false
		# Setup label style
		setup_gameover_label()
		print("[MeteorCatcher] Gameover label initialized and hidden")
	
	print("[MeteorCatcher] Scene initialization complete, waiting for space key to start game")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Check for space key press to start the game or restart
	if not game_started and Input.is_action_just_pressed("Play"):
		print("[MeteorCatcher] Space key detected, starting game!")
		# Hide game over label
		if gameover_label:
			gameover_label.visible = false
		# Reset score
		score = 0
		update_score_display()
		start_game()


func start_game() -> void:
	print("[MeteorCatcher] start_game() function called")
	game_started = true
	print("[MeteorCatcher] Game state set to: started")
	
	# Enable catcher movement
	if catcher.has_method("set_movement_enabled"):
		catcher.set_movement_enabled(true)
		print("[MeteorCatcher] Catcher movement enabled")
	else:
		print("[MeteorCatcher] WARNING: Could not enable Catcher movement")
	
	# Start the spawn timer
	if spawn_timer:
		spawn_timer.start()
		print("[MeteorCatcher] SpawnTimer started")
	else:
		print("[MeteorCatcher] WARNING: Could not start SpawnTimer")
	
	print("[MeteorCatcher] Game start complete, player can now control Catcher")


func _on_spawn_timer_timeout() -> void:
	if meteor_scene and game_started:
		# Create a new meteor instance
		var meteor = meteor_scene.instantiate()
		
		# Get viewport size for positioning
		var viewport_size = get_viewport().get_visible_rect().size
		
		# Random X position at the top of the screen
		var random_x = randf_range(50, viewport_size.x - 50)  # Leave some margin from edges
		meteor.position = Vector2(random_x, 50)  # Start at the top of the visible screen
		
		# Add meteor to the scene
		add_child(meteor)
		print("[MeteorCatcher] Meteor spawned at position: ", meteor.position)


# Update score display
func update_score_display() -> void:
	if score_label:
		score_label.text = "Score: " + str(score)

# Add score
func add_score(points: int) -> void:
	score += points
	update_score_display()
	print("[MeteorCatcher] Score increased by ", points, ". Total: ", score)

# Game over
func game_over() -> void:
	game_started = false
	print("[MeteorCatcher] Game Over!")
	
	# Stop spawning meteors
	if spawn_timer:
		spawn_timer.stop()
	
	# Disable catcher movement
	if catcher.has_method("set_movement_enabled"):
		catcher.set_movement_enabled(false)
	
	# Clean up all existing meteors
	cleanup_meteors()
	
	# Show game over label
	if gameover_label:
		gameover_label.visible = true
		gameover_label.text = "Game Over!\nFinal Score: " + str(score) + "\nPress Space to Restart"
		print("[MeteorCatcher] Gameover label displayed")

# Clean up all meteors
func cleanup_meteors() -> void:
	# Find all meteor nodes and remove them
	var meteors = get_tree().get_nodes_in_group("meteor")
	for meteor in meteors:
		if is_instance_valid(meteor):
			meteor.queue_free()
	print("[MeteorCatcher] All meteors cleaned up")

# Setup game over label style
func setup_gameover_label() -> void:
	if gameover_label:
		# Set font size
		var font = gameover_label.get_theme_font("font")
		if font:
			gameover_label.add_theme_font_size_override("font_size", 48)
		
		# Set color - use bright red
		gameover_label.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2, 1.0))  # Bright red
		
		# Set alignment
		gameover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gameover_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		
		print("[MeteorCatcher] Gameover label style configured")
