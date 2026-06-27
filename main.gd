extends Node2D

enum Direction {
	None,
	Up,
	Down,
	Left,
	Right
}

@onready var block: Sprite2D = $Block

@export var block_offset = 35
@export var size_x = 32
@export var size_y = 18
@export var snake_position_x = 10
@export var snake_position_y = 10
@export var start_apple_position_x = 16
@export var start_apple_position_y = 10
@export var tail_length = 2
@export var game_speed = 2.0
var map = []
var snake_direction = Direction.Right
var new_snake_position_x = snake_position_x 
var new_snake_position_y = snake_position_y
var new_apple_position_x = start_apple_position_x
var new_apple_position_y = start_apple_position_y

func _ready() -> void:
	for current_x in range(size_x):
		map.append([])
		for current_y in range(size_y):
			var new_block = block.duplicate()
			add_child(new_block)
			new_block.position = Vector2(
				block.position.x + block_offset * current_x,
				block.position.y + block_offset * current_y,
			)
			new_block.name = str("Block", current_x, "x", current_y)
			map[current_x].append(0)
	
	block = get_node(str("Block", snake_position_x, "x", snake_position_y))
	map[snake_position_x][snake_position_y] = 2
	block.visible = true
	
	map[start_apple_position_x][start_apple_position_y] = 1
	block = get_node(str("Block", start_apple_position_x, "x", start_apple_position_y))
	block.visible = true
	block.modulate = Color(1, 0, 0)
	
	while true:
		if snake_direction == Direction.Up:
			new_snake_position_y = snake_position_y - 1
		elif snake_direction == Direction.Down:
			new_snake_position_y = snake_position_y + 1
		elif snake_direction == Direction.Right:
			new_snake_position_x = snake_position_x + 1
		elif snake_direction == Direction.Left:
			new_snake_position_x = snake_position_x - 1
		
		for current_x in range(size_x):
			for current_y in range(size_y):
				if map[current_x][current_y] != 0 and map[current_x][current_y] != 1:
					map[current_x][current_y] = map[current_x][current_y] + 1
		
		if(
			new_snake_position_x >= size_x or
			new_snake_position_y >= size_y or
			new_snake_position_x < 0 or
			new_snake_position_y < 0 or
			map[new_snake_position_x][new_snake_position_y] >= 2
		):
			while true:
				print("GAME OVER!")
				await get_tree().create_timer(0.5).timeout
		
		if(map[new_snake_position_x][new_snake_position_y] == 1):
			tail_length = tail_length + 1
			block = get_node(str("Block", new_snake_position_x, "x", new_snake_position_y))
			block.modulate = Color(0, 1, 0)
			
			new_apple_position_x = randi_range(0, size_x - 1)
			new_apple_position_y = randi_range(0, size_y - 1)
			
			while map[new_apple_position_x][new_apple_position_y] > 1:
				new_apple_position_x = randi_range(0, size_x - 1)
				new_apple_position_y = randi_range(0, size_y - 1)
			
			map[new_apple_position_x][new_apple_position_y] = 1
			block = get_node(str("Block", new_apple_position_x, "x", new_apple_position_y))
			block.visible = true
			block.modulate = Color(1, 0, 0)
		
		map[new_snake_position_x][new_snake_position_y] = 2
		map[snake_position_x][snake_position_y] = 3
		block = get_node(str("Block", new_snake_position_x, "x", new_snake_position_y))
		block.visible = true
		
		snake_position_x = new_snake_position_x
		snake_position_y = new_snake_position_y
		
		for current_x in range(size_x):
			for current_y in range(size_y):
				if map[current_x][current_y] != 0 and map[current_x][current_y] != 1:
					if tail_length + 2 < map[current_x][current_y]:
						tail_length = map[current_x][current_y] - 2
		
		for current_x in range(size_x):
			for current_y in range(size_y):
				if map[current_x][current_y] != 0 and map[current_x][current_y] != 1:
					if map[current_x][current_y] == tail_length + 2:
						block = get_node(str("Block", current_x, "x", current_y))
						block.visible = false
						map[current_x][current_y] = 0
		
		await get_tree().create_timer(1.0 / game_speed).timeout

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_W and snake_direction != Direction.Down:
				snake_direction = Direction.Up
			elif event.keycode == KEY_A and snake_direction != Direction.Right:
				snake_direction = Direction.Left
			elif event.keycode == KEY_S and snake_direction != Direction.Up:
				snake_direction = Direction.Down
			elif event.keycode == KEY_D and snake_direction != Direction.Left:
				snake_direction = Direction.Right
