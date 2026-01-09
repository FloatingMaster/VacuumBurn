extends Camera2D

var speed = 200

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _input(event):
	if (event is InputEventMouseMotion):
		var input_vector = event.position;
		
		print_debug(input_vector);
		look_at(input_vector.normalized());
		print_debug(transform);



var velocity = Vector2()
