extends CharacterBody2D

@export var speed: float = 400.0
var target: SpaceBody = null
var is_moving: bool = false


func _physics_process(delta):
	var target_position = global_position
	if (target):
		target_position = target.global_position
	
	if (global_position.distance_to(target_position) > 0):
		var direction = global_position.direction_to(target_position)
		velocity = direction * speed
		look_at(target_position)
		move_and_slide()
		
		var collision = get_last_slide_collision()
		if (collision):
			
			velocity = Vector2.ZERO
			is_moving = false
			
	else:
		velocity = Vector2.ZERO
		is_moving = false

# This function is called by the planetary bodies when clicked
func set_new_target(space_body: SpaceBody):
	target = space_body
	is_moving = true

func _unhandled_input(event):
	if event.is_action_pressed("ui_click"):
		var space_state = get_world_2d().direct_space_state
		var params = PhysicsPointQueryParameters2D.new()
		params.position = get_global_mouse_position()
		
		var results = space_state.intersect_point(params)
		if results:
			var clicked_node = results[0].collider
			
			if clicked_node is SpaceBody:
				print_debug(clicked_node)
				set_new_target(clicked_node)
