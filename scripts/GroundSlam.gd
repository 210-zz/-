extends Area2D
## Boss 地面冲击波 — 圆形 AOE，扩散后消失

@export var damage_to_player: int = 20
@export var damage_to_bug: int = 15
@export var slam_radius: float = 150.0
@export var duration: float = 0.5

var _hit_entities: Array = []  # 防止重复命中

func _ready() -> void:
	# 设置碰撞范围
	var shape := CircleShape2D.new()
	shape.radius = slam_radius
	$CollisionShape2D.shape = shape

	# 初始缩放为0，扩散到1
	scale = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, duration * 0.4)
	tween.tween_property(self, "modulate:a", 0.0, duration * 0.6)
	tween.tween_callback(queue_free)

	# 视觉：橙红色圆形
	modulate = Color(1.0, 0.5, 0.1, 0.6)

	# 延迟一帧检测碰撞（等物理更新）
	await get_tree().physics_frame
	_apply_damage()

func _apply_damage() -> void:
	# 检测范围内的所有 body
	var bodies = get_overlapping_bodies()
	for body in bodies:
		if body in _hit_entities:
			continue

		if body.is_in_group("player"):
			Game.take_damage(damage_to_player)
			_hit_entities.append(body)
		elif body.is_in_group("bug"):
			if body.has_method("take_damage"):
				body.take_damage(damage_to_bug)
				_hit_entities.append(body)

	# 也检查 Area2D（虫子是 Area2D）
	var areas = get_overlapping_areas()
	for area in areas:
		if area in _hit_entities:
			continue
		if area.is_in_group("bug"):
			if area.has_method("take_damage"):
				area.take_damage(damage_to_bug)
				_hit_entities.append(area)
