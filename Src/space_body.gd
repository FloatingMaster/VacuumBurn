#@tool
extends StaticBody2D
class_name SpaceBody

const orbit_scale = 3
const MASS_K = 100

@export_group("Orbital Parameters")
@export var a: float = 300.0
@export var e: float = 0.0
@export var period: float = 10.0
@export var mass: float = 10.0

@export_group("Visuals")
@export var body_sprite_path: NodePath # Путь к спрайту самой планеты

var _time: float = 0.0

func _ready():
	if ($AnimatedSprite2D):
		$AnimatedSprite2D.play()

func _process(delta: float) -> void:
	if period <= 0: return
	_time += delta
	
	# 1. Рассчитываем идеальную позицию центра этой системы относительно родителя
	var orbital_pos = get_orbital_position(_time)
	
	# 2. Считаем внутренний барицентр (насколько спутники смещают планету)
	var weighted_pos_sum = Vector2.ZERO
	var children_mass_sum = 0.0
	
	for child in get_children():
		if child is SpaceBody:
			# Берем позицию спутника (уже обновленную в его _process)
			weighted_pos_sum += child.position * child.mass * MASS_K
			children_mass_sum += child.mass * MASS_K
	
	# 3. Смещение самой планеты относительно её "точки на орбите"
	# Если есть спутники, планета должна отклониться в противоположную сторону
	var internal_offset = Vector2.ZERO
	if mass > 0:
		internal_offset = -weighted_pos_sum / mass
	
	# Устанавливаем итоговую позицию узла на орбите
	position = orbital_pos
	
	# Смещаем визуальную часть (спрайт), чтобы узел (0,0) оставался барицентром
	var sprite = get_node_or_null(body_sprite_path)
	if sprite:
		sprite.position = internal_offset

func get_orbital_position(t: float) -> Vector2:
	var angle = (2.0 * PI * t) / (period * 2)
	var b = a * sqrt(1.0 - pow(e, 2))
	var focus_shift = a * e
	return Vector2(a * cos(angle) - focus_shift, b * sin(angle)) * orbit_scale
