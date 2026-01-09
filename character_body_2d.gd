extends CharacterBody2D

@export var acceleration = 5;
@export var rotationSpeed = 0.05;
@export var trottle = 0;
@export var rotationVelocity = 0;

var oriantation = Vector2.ZERO;
var particleSystem = null;

func _ready():
	particleSystem = get_node("GPUParticles2D");
	#if (particleSystem):
	#	particleSystem.Emitting = false;
	
#func _process(delta):
	#particleSystem.Emitting = false;

func _physics_process(delta):
	if (abs(rotationVelocity) > 0):
		rotate(rotationVelocity);
	if (trottle > 0):
		var rot = get_rotation();
		print_debug(trottle);
		velocity += Vector2(sin(rot), -cos(rot)) * trottle * acceleration;
		print_debug(velocity);
	move_and_slide();

func _input(event):
	if (event is InputEventKey):
		match (event.keycode):
			KEY_SPACE:
				var rot = get_rotation();
				oriantation = Vector2(sin(rot), -cos(rot));
				velocity += oriantation * acceleration;
				
				if (particleSystem):
					particleSystem.Emitting = false;
			KEY_ENTER:
				velocity = Vector2.ZERO;
			KEY_LEFT:
				rotate(-rotationSpeed);
			KEY_RIGHT:
				rotate(rotationSpeed);
			KEY_SHIFT:
				trottle += 0.1;
			KEY_CTRL:
				trottle -= 0.1;
			KEY_ESCAPE:
				get_tree().quit();
	
	
	#velocity = transform.x * Input.get_axis("down", "up")
	#print_debug(velocity);
		
