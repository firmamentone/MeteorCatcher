extends Node2D

# 掉落速度 (像素/秒)
var fall_speed: float = 200.0
# 獲取 AnimatedSprite2D 節點
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# 加入隕石群組，方便清理
	add_to_group("meteor")
	
	# 確保動畫開始播放
	if animated_sprite:
		animated_sprite.play("falls")
		print("[Meteor] Animation started: ", animated_sprite.animation)
	
	# 設置碰撞檢測
	setup_collision()

# 設置碰撞檢測
func setup_collision() -> void:
	# 獲取Area2D節點並連接信號
	var area = get_node_or_null("Area2D")
	if area:
		# 連接area_entered信號
		area.area_entered.connect(_on_area_entered)
		print("[Meteor] Collision detection setup complete")
	else:
		print("[Meteor] WARNING: Area2D node not found")

# 當有區域進入時觸發
func _on_area_entered(area: Area2D) -> void:
	# 檢查是否碰到catcher
	var parent = area.get_parent()
	if parent and parent.name == "catcher":
		print("[Meteor] Hit catcher! Removing meteor")
		
		# 通知主遊戲增加分數
		var main_game = get_tree().get_first_node_in_group("main_game")
		if main_game and main_game.has_method("add_score"):
			main_game.add_score(10)  # 接住一個隕石得10分
		else:
			# 備用方案：直接找到 MeteorCatcher 節點
			var meteor_catcher = get_tree().get_first_node_in_group("meteor_catcher")
			if meteor_catcher and meteor_catcher.has_method("add_score"):
				meteor_catcher.add_score(10)
		
		queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# 向下移動
	position.y += fall_speed * delta
	
	# 檢查是否超出螢幕底部，如果是則遊戲結束
	var viewport_size = get_viewport().get_visible_rect().size
	if position.y > viewport_size.y + 50:  # 給一些緩衝空間
		print("[Meteor] Meteor fell off screen, game over at y: ", position.y)
		
		# 通知主遊戲結束
		var main_game = get_tree().get_first_node_in_group("main_game")
		if main_game and main_game.has_method("game_over"):
			main_game.game_over()
		else:
			# 備用方案：直接找到 MeteorCatcher 節點
			var meteor_catcher = get_tree().get_first_node_in_group("meteor_catcher")
			if meteor_catcher and meteor_catcher.has_method("game_over"):
				meteor_catcher.game_over()
		
		queue_free()
