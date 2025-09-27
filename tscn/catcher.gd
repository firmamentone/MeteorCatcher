extends Node2D

@export var move_speed: float = 200.0
var movement_enabled: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("[Catcher] Catcher initialization complete")
	print("[Catcher] Move speed set to: ", move_speed)
	print("[Catcher] Initial movement state: disabled")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if movement_enabled:
		handle_movement(delta)


func handle_movement(delta: float) -> void:
	var movement = Vector2.ZERO
	
	# Check for left movement input
	if Input.is_action_pressed("LeftMove"):
		movement.x -= 1
		print("[Catcher] Left movement input detected")
	
	# Check for right movement input
	if Input.is_action_pressed("RightMove"):
		movement.x += 1
		print("[Catcher] Right movement input detected")
	
	# Apply movement
	if movement != Vector2.ZERO:
		var old_position = position
		position += movement.normalized() * move_speed * delta
		print("[Catcher] Moved from ", old_position, " to ", position)


func set_movement_enabled(enabled: bool) -> void:
	var old_state = movement_enabled
	movement_enabled = enabled
	print("[Catcher] Movement state changed from ", old_state, " to ", enabled)
