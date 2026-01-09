extends CharacterBody2D

@export_group("Movement")
@export var max_speed: float = 10000.0      # Максимальная скорость
@export var acceleration: float = 30.0    # Мощность двигателя (Shift)
@export var braking: float = 50.0         # Мощность торможения (Ctrl)
@export var rotation_speed: float = 1   # Скорость поворота (рад/с)
@export var friction: float = 0.5         # Естественное замедление в космосе

@export_group("Gravity")
@export var rocket_mass: float = 1.0       # Масса ракеты
@export var gravitational_constant: float = 50000.0  # Гравитационная постоянная (увеличено для более заметного эффекта)
@export var min_gravity_distance: float = 1  # Минимальное расстояние для расчета гравитации (избегает деления на ноль)
@export var gravity_enabled: bool = true  # Включить/выключить гравитацию

var _space_bodies: Array[SpaceBody] = []
var _current_gravity_force: Vector2 = Vector2.ZERO  # Текущая суммарная гравитационная сила

var _alive = true
var emmiting = false
var boost = false
var _emitters: Array[GPUParticles2D] = []

var _start_position: Vector2 = Vector2.ZERO

func _set_emitters(value: bool):
	_emitters.any(func(e: GPUParticles2D): e.emitting = value)
	

func _ready() -> void:
	_start_position = position
	# Находим все SpaceBody в сцене при инициализации
	_collect_space_bodies()
	_emitters.assign(find_children("*", "GPUParticles2D", false))

func _collect_space_bodies() -> void:
	_space_bodies.clear()
	_collect_space_bodies_recursive(get_tree().root)

func _collect_space_bodies_recursive(node: Node) -> void:
	if node is SpaceBody:
		_space_bodies.append(node)
	
	for child in node.get_children():
		_collect_space_bodies_recursive(child)
		
func explode():
	_alive = false
	_set_emitters(false)
	$Explosion.emitting = true
	$Sprite2D.visible = false
	
func respawn():	
	$Explosion.emitting = false
	$Sprite2D.visible = true
	
	emmiting = false
	boost = false
	position = _start_position
	velocity = Vector2.ZERO
	rotation = 0
	_alive = true
	
func _unhandled_key_input(event):
	if event.is_action("ui_accept"):
		respawn()
		
func _process(delta):
	if !_alive:
		return
	
	$GPUParticles2D.emitting = emmiting
	$GPUParticles2D2.emitting = boost
	$GPUParticles2D3.emitting = boost
		

func _physics_process(delta: float) -> void:
	if !_alive:
		return
		
	# 0. Применяем гравитацию от всех космических тел
	if gravity_enabled:
		_apply_gravity(delta)
	else:
		_current_gravity_force = Vector2.ZERO

	# Обновляем визуализацию гравитации
	queue_redraw()

	# 1. Обработка поворотов (Стрелочки)
	var rotation_direction := Input.get_axis("ui_left", "ui_right")
	rotation += rotation_direction * rotation_speed * delta

	# 2. Определяем направление "носа" ракеты
	var direction := Vector2.UP.rotated(rotation)

	emmiting = false
	# 3. Ускорение (Shift) и Торможение (Ctrl)
	var throttle = Input.get_axis("ui_down", "ui_up")
	if (throttle > 0):
		emmiting = true
		
	
	velocity += direction * throttle * acceleration * delta
	
	if Input.is_key_pressed(KEY_SHIFT):
		boost = true
		velocity += direction * acceleration * 2 * delta
	elif Input.is_key_pressed(KEY_CTRL):
		boost = false
		# Плавное торможение до полной остановки
		velocity = velocity.move_toward(Vector2.ZERO, braking * delta)
	else:
		boost = false
		# Легкое трение (отключено в космосе, гравитация будет управлять движением)
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		pass

	# 4. Ограничение максимальной скорости
	velocity = velocity.limit_length(max_speed)

	# 5. Применение движения
	move_and_slide()
	var collision = get_last_slide_collision()
	if collision and velocity.length() > 0:
		explode()
		

func _apply_gravity(delta: float) -> void:
	# Обновляем список космических тел (на случай динамического создания)
	if _space_bodies.is_empty():
		_collect_space_bodies()
	
	var rocket_position = global_position
	var total_gravity_force = Vector2.ZERO
	var min_distance_squared = min_gravity_distance * min_gravity_distance
	
	for body in _space_bodies:
		if not is_instance_valid(body):
			continue
		
		# Получаем глобальную позицию тела
		var body_position = body.global_position
		
		# Вычисляем вектор от ракеты к телу
		var direction_vector = body_position - rocket_position
		var distance_squared = direction_vector.length_squared()
		
		# Избегаем деления на ноль и слишком близких расстояний
		if distance_squared < min_distance_squared:
			distance_squared = min_distance_squared
		
		# Вычисляем гравитационную силу по формуле F = G * (m1 * m2) / r²
		# F = ma, поэтому a = F/m1 = G * m2 / r² (масса ракеты не нужна, т.к. сокращается)
		var gravitational_acceleration = (gravitational_constant * body.mass * body.MASS_K) / distance_squared
		
		# Нормализуем направление и применяем ускорение в направлении к телу
		var distance = sqrt(distance_squared)
		if distance > 0:
			var direction = direction_vector / distance
			var gravity_force = direction * gravitational_acceleration
			total_gravity_force += gravity_force
	
	# Сохраняем текущую силу для визуализации
	_current_gravity_force = total_gravity_force
	
	# Применяем суммарную гравитационную силу к скорости (frame-rate independent)
	velocity += total_gravity_force * delta

func _draw() -> void:
	if !_alive:
		return
		
	# Рисуем линию только если есть заметная гравитационная сила
	var force_magnitude = _current_gravity_force.length()
	
	# Начало линии - центр ракеты (локальные координаты)
	var start_point = Vector2.ZERO
	
	# Вычисляем направление и длину линии
	var line_direction = _current_gravity_force.normalized()
	var line_length = force_magnitude  # Масштаб для видимости
	
	var end_point = start_point + line_direction * line_length
	
	# Рисуем линию гравитационной силы (желтая с черной обводкой для видимости)
	draw_line(start_point, end_point, Color.BLACK, 6.0)  # Обводка
	draw_line(start_point, end_point, Color.YELLOW, 4.0)  # Основная линия
	
	# Рисуем стрелку на конце линии
	if line_length > 20.0:
		var arrow_size = 15.0
		var arrow_angle = PI / 6.0  # 30 градусов
		var perp = Vector2(-line_direction.y, line_direction.x)
		
		var arrow_base = end_point - line_direction * arrow_size
		var arrow_point1 = arrow_base + perp * arrow_size * tan(arrow_angle)
		var arrow_point2 = arrow_base - perp * arrow_size * tan(arrow_angle)
		
		# Рисуем стрелку
		var arrow_points = PackedVector2Array([end_point, arrow_point1, arrow_point2])
		draw_colored_polygon(arrow_points, Color.YELLOW)


func _on_area_2d_body_exited(body):
	if not body.is_in_group("player"): 
		return
	explode()
