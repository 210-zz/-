extends Area2D
## Boss 敌人 — 巢穴守卫，3阶段状态机，召唤/冲击波/扇形射击

# --- Boss 属性 ---
@export var boss_name: String = "巢穴守卫"
@export var max_health: int = 2000
@export var contact_damage: int = 40
@export var speed: float = 40.0
@export var wave_num: int = 10  # 用于血量缩放

var health: int = 0
var _is_dead: bool = false

# --- 阶段系统 ---
enum Phase { ONE, TWO, THREE }
var current_phase: Phase = Phase.ONE

# --- 场景预加载 ---
var enemy_scene: PackedScene = preload("res://scenes/Enemy.tscn")
var projectile_scene: PackedScene = preload("res://scenes/EnemyProjectile.tscn")
var experience_orb_scene: PackedScene = preload("res://scenes/ExperienceOrb.tscn")
var ground_slam_scene: PackedScene = preload("res://scenes/GroundSlam.tscn")

# --- 攻击计时器 ---
var summon_cooldown: float = 8.0
var summon_timer: float = 5.0  # 首次召唤较早
var slam_cooldown: float = 6.0
var slam_timer: float = 0.0
var shoot_cooldown: float = 3.0
var shoot_timer: float = 0.0

# --- 视觉 ---
var player_node: Node2D = null
var _original_scale: Vector2

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("boss")
	body_entered.connect(_on_body_entered)
	player_node = get_tree().get_first_node_in_group("player")
	if player_node == null:
		call_deferred("_find_player")

	# 缩放血量：基础 2000 + 每波 200
	max_health = 2000 + (wave_num - 10) * 200
	health = max_health
	_original_scale = scale

	# 视觉：大体型 + 深紫色
	scale = Vector2(3, 3)
	modulate = Color(0.6, 0.2, 0.8)  # 深紫色

	# 通知 Game
	Game.on_boss_spawned(boss_name, max_health)

	print("[Boss] ", boss_name, " 生成！血量:", health, " 波次:", wave_num)

func _find_player() -> void:
	player_node = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if _is_dead or player_node == null:
		return

	# 追击玩家
	var dir := global_position.direction_to(player_node.global_position)
	var actual_speed = speed
	if current_phase == Phase.THREE:
		actual_speed *= 2.0  # Phase 3 速度翻倍
	global_position += dir * actual_speed * delta

	# 更新攻击计时器
	summon_timer -= delta
	slam_timer -= delta
	shoot_timer -= delta

	# 根据阶段执行攻击
	_process_attacks(delta)

	# 检查阶段转换
	_check_phase_transition()

## 处理攻击逻辑
func _process_attacks(_delta: float) -> void:
	# 召唤小怪（所有阶段）
	if summon_timer <= 0:
		var count := 2
		match current_phase:
			Phase.TWO:
				count = 4
			Phase.THREE:
				count = 6
		_summon_minions(count)
		summon_timer = summon_cooldown

	# 地面冲击波（Phase 2+）
	if current_phase >= Phase.TWO and slam_timer <= 0:
		var dist_to_player = global_position.distance_to(player_node.global_position)
		if dist_to_player < 250:
			_ground_slam()
			slam_timer = slam_cooldown

	# 扇形射击（Phase 3）
	if current_phase == Phase.THREE and shoot_timer <= 0:
		var dist_to_player = global_position.distance_to(player_node.global_position)
		if dist_to_player < 400:
			_fan_shot()
			shoot_timer = shoot_cooldown

## 检查阶段转换
func _check_phase_transition() -> void:
	var hp_ratio := float(health) / float(max_health)
	var new_phase := current_phase

	if hp_ratio <= 0.3:
		new_phase = Phase.THREE
	elif hp_ratio <= 0.7:
		new_phase = Phase.TWO

	if new_phase != current_phase:
		_transition_to_phase(new_phase)

## 阶段转换
func _transition_to_phase(new_phase: Phase) -> void:
	current_phase = new_phase
	print("[Boss] 阶段转换 → Phase ", new_phase + 1)

	# 视觉反馈：颜色变化 + 缩放脉冲
	match current_phase:
		Phase.TWO:
			modulate = Color(1.0, 0.4, 0.1)  # 橙红色
		Phase.THREE:
			modulate = Color(1.0, 0.1, 0.1)  # 鲜红色

	# 缩放脉冲动画
	var tween := create_tween()
	tween.tween_property(self, "scale", _original_scale * 3.5, 0.15)
	tween.tween_property(self, "scale", _original_scale * 3.0, 0.15)

	# 阶段转换时立即召唤一波小怪
	var count := 4 if current_phase == Phase.TWO else 6
	_summon_minions(count)

	# 音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("wave_start", global_position, 3.0, 0.5)

## 召唤小怪
func _summon_minions(count: int) -> void:
	if _is_dead:
		return
	print("[Boss] 召唤 ", count, " 只小怪")
	for i in range(count):
		var angle := randf() * TAU
		var offset := Vector2(cos(angle), sin(angle)) * randf_range(80, 150)
		var spawn_pos := global_position + offset

		var minion = enemy_scene.instantiate()
		minion.global_position = spawn_pos
		minion.enemy_type = 0  # NORMAL
		minion.speed = 80  # 稍快的小怪
		minion.health = 10  # 脆皮小怪
		get_tree().current_scene.add_child(minion)

	# 小怪生成音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("wave_start", global_position, -3.0, 1.5)

## 地面冲击波
func _ground_slam() -> void:
	if _is_dead:
		return
	print("[Boss] 地面冲击波！")
	var slam = ground_slam_scene.instantiate()
	slam.global_position = global_position
	slam.damage_to_player = 20
	slam.damage_to_bug = 15
	slam.slam_radius = 150.0
	get_tree().current_scene.add_child(slam)

	# 冲击波音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("ram_hit", global_position, 5.0, 0.5)

## 扇形射击（5发投射物）
func _fan_shot() -> void:
	if _is_dead or player_node == null:
		return
	print("[Boss] 扇形射击！")

	var base_dir := global_position.direction_to(player_node.global_position)
	var spread_angle := deg_to_rad(30)  # 扇形角度

	for i in range(5):
		var angle_offset := -spread_angle + (spread_angle * 2) * (float(i) / 4.0)
		var dir := base_dir.rotated(angle_offset)

		var proj = projectile_scene.instantiate()
		proj.global_position = global_position
		proj.direction = dir
		proj.speed = 180
		proj.damage = 12
		get_tree().current_scene.add_child(proj)

	# 射击音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("skill_ice", global_position, 0.0, 0.8)

## 受伤
func take_damage(amount: int) -> void:
	if _is_dead:
		return
	health -= amount
	Game.set_boss_health(health, max_health)

	# 受击闪红
	if not _is_dead:
		modulate = Color.WHITE
		await get_tree().create_timer(0.1).timeout
		if is_instance_valid(self) and not _is_dead:
			# 恢复阶段颜色
			match current_phase:
				Phase.ONE:
					modulate = Color(0.6, 0.2, 0.8)
				Phase.TWO:
					modulate = Color(1.0, 0.4, 0.1)
				Phase.THREE:
					modulate = Color(1.0, 0.1, 0.1)

	# 受击音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("enemy_hit", global_position, 2.0, randf_range(0.8, 1.0))

	if health <= 0:
		_die()

## 死亡
func _die() -> void:
	if _is_dead:
		return
	_is_dead = true

	print("[Boss] ", boss_name, " 被击败！")

	# 通知 Game
	Game.on_boss_defeated(boss_name)
	Game.add_score(100)
	Game.set_kill_count(Game.kill_count + 1)

	# 解锁守卫虫
	var swarm = get_node_or_null("/root/SwarmManager")
	if swarm and swarm.has_method("unlock_guard_bug"):
		swarm.unlock_guard_bug()

	# 掉落大量经验球（20个，每个25经验 = 500总经验）
	for i in range(20):
		var angle := randf() * TAU
		var offset := Vector2(cos(angle), sin(angle)) * randf_range(30, 100)
		var orb = experience_orb_scene.instantiate()
		orb.global_position = global_position + offset
		orb.set_experience(25)
		call_deferred("_add_orb_to_scene", orb)

	# Boss 死亡音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("enemy_die", global_position, 5.0, 0.4)

	# 死亡动画：缩放到0
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.5)
	tween.tween_callback(queue_free)

func _add_orb_to_scene(orb: Node) -> void:
	if is_instance_valid(get_tree().current_scene):
		get_tree().current_scene.add_child(orb)

## 玩家接触伤害
func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		Game.take_damage(contact_damage)
		var audio = get_node_or_null("/root/AudioManager")
		if audio:
			audio.play_sfx("player_hit", 0.0, randf_range(0.9, 1.1))
