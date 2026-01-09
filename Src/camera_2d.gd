extends Camera2D

# Настройки скорости в пикселях в секунду
@export var speed: float = 500.0

func _process(delta: float) -> void:
	var direction = Vector2.ZERO

	# Получаем ввод от стрелочек (и клавиш WASD по умолчанию в Godot)
	# Если вы не настраивали Input Map, эти константы работают из коробки
	direction.x = Input.get_axis("ui_left", "ui_right")
	direction.y = Input.get_axis("ui_up", "ui_down")
	
	# Нормализуем вектор, чтобы движение по диагонали не было быстрее
	if direction.length() > 0:
		direction = direction.normalized()

	# Изменяем позицию камеры
	#position += direction * speed * delta

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom += Vector2(0.05, .05)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom -= Vector2(0.05, 0.05)
	
	# Ограничиваем зум, чтобы не уйти в отрицательные значения
	zoom = zoom.clamp(Vector2(0.1, 0.1), Vector2(1.5, 1.5))
