extends Area2D
## 跟随虫后的小虫 — 支持特殊能力，分散跟随，撞击攻击

@export var data: BugData

var player_node: Node2D = null
var initialized: bool = false
var current_health: int = 0
var ram_cooldown_timer: float = 0.0  # 撞击冷却计时器
var _original_modulate: Color = Color.WHITE  # 用于白色闪烁恢复

# 分散跟随参数
var follow_angle: float = 0.0
var follow_radius: float = 50.0
var _current_follow_speed: float = 200.0  # 实例级速度，避免修改共享资源

# 临时效果计时器（避免 await/lambda 导致 freed instance 错误）
var _speed_boost_timer: float = 0.0
var _speed_boost_original: float = 0.0
var _regen_timer: float = 0.0
var _regen_amount: float = 0.0
var _regen_tick: float = 0.0

# 撞击状态机
enum State { FOLLOW, CHARGING, RETURNING }
var current_state: State = State.FOLLOW
var charge_target: Node2D = null  # 撞击目标
var charge_speed: float = 600.0   # 冲刺速度
var return_speed: float = 400.0   # 返回速度

func _ready() -> void:
	if data == null:
		data = BugData.new()
		print("[虫子] 警告：未配置 BugData，使用默认值")

	current_health = data.max_health
	_current_follow_speed = data.follow_speed  # 初始化实例速度

	# 随机分散角度
	follow_angle = randf() * TAU
	follow_radius = randf_range(40.0, 70.0)

	print("[虫子] 生成: ", data.bug_name, " 血量:", current_health, " 能力:", data.ability_type)

	# 查找虫后
	player_node = get_tree().get_first_node_in_group("player")
	if player_node:
		initialized = true
	else:
		await get_tree().process_frame
		player_node = get_tree().get_first_node_in_group("player")
		if player_node:
			initialized = true

func _physics_process(delta: float) -> void:
	if not initialized or player_node == null:
		return

	# 更新撞击冷却
	if ram_cooldown_timer > 0:
		ram_cooldown_timer -= delta

	# 更新速度加成计时器
	if _speed_boost_timer > 0:
		_speed_boost_timer -= delta
		if _speed_boost_timer <= 0:
			_current_follow_speed = _speed_boost_original
			print("[虫子] ", data.bug_name, " 速度加成结束")

	# 更新再生计时器
	if _regen_timer > 0:
		_regen_timer -= delta
		_regen_tick -= delta
		if _regen_tick <= 0:
			heal(int(_regen_amount))
			_regen_tick += 1.0
		if _regen_timer <= 0:
			_regen_amount = 0.0
			print("[虫子] ", data.bug_name, " 再生结束")

	# 状态机处理
	match current_state:
		State.FOLLOW:
			_process_follow(delta)
		State.CHARGING:
			_process_charging(delta)
		State.RETURNING:
			_process_returning(delta)

## 跟随状态 — 环绕虫后
func _process_follow(delta: float) -> void:
	# 计算目标位置（虫后周围分散）
	var target_pos = player_node.global_position + Vector2.from_angle(follow_angle) * follow_radius

	# 动态调整角度（让虫子环绕虫后）
	follow_angle += delta * 0.3

	var dist := global_position.distance_to(target_pos)

	# 只在距离大于跟随距离时移动
	if dist > 10.0:
		var dir := global_position.direction_to(target_pos)
		global_position += dir * _current_follow_speed * delta
		rotation = dir.angle()

	# 检测附近敌人，准备撞击
	if ram_cooldown_timer <= 0:
		_detect_enemy_for_charge()

## 撞击状态 — 冲向敌人
func _process_charging(delta: float) -> void:
	if not is_instance_valid(charge_target):
		# 目标消失，返回虫后
		current_state = State.RETURNING
		return

	var dir := global_position.direction_to(charge_target.global_position)
	global_position += dir * charge_speed * delta
	rotation = dir.angle()

	# 到达敌人位置，造成伤害
	var dist := global_position.distance_to(charge_target.global_position)
	if dist < 20.0:
		_execute_ram_attack(charge_target)
		current_state = State.RETURNING

## 返回状态 — 回到虫后身边
func _process_returning(delta: float) -> void:
	var target_pos = player_node.global_position + Vector2.from_angle(follow_angle) * follow_radius
	var dist := global_position.distance_to(target_pos)

	if dist > 15.0:
		var dir := global_position.direction_to(target_pos)
		global_position += dir * return_speed * delta
		rotation = dir.angle()
	else:
		# 到达虫后身边，切换回跟随状态
		current_state = State.FOLLOW

## 检测附近敌人并发起撞击
func _detect_enemy_for_charge() -> void:
	var enemies = get_tree().get_nodes_in_group("enemy")
	var nearest_enemy: Node2D = null
	var nearest_dist: float = 200.0  # 检测范围

	for enemy in enemies:
		var dist = global_position.distance_to(enemy.global_position)
		if dist < nearest_dist:
			nearest_dist = dist
			nearest_enemy = enemy

	if nearest_enemy != null:
		charge_target = nearest_enemy
		current_state = State.CHARGING
		# 撞击冲锋音效
		var audio = get_node_or_null("/root/AudioManager")
		if audio:
			audio.play_sfx_at("ram_charge", global_position, 0.0, randf_range(0.9, 1.1))
		print("[虫子] 发现敌人，发起撞击！")

## 执行撞击攻击
func _execute_ram_attack(target: Node) -> void:
	if not is_instance_valid(target):
		return

	print("[虫子] 撞击命中: ", target.name, " 伤害: ", data.ram_damage)

	# 造成撞击伤害
	if target.has_method("take_damage"):
		target.take_damage(data.ram_damage)

	# 撞击击退效果
	if target is CharacterBody2D or target is Area2D:
		var knockback_dir = global_position.direction_to(target.global_position)
		target.global_position += knockback_dir * data.ram_knockback

	# 应用特殊能力
	_apply_ability(target)

	# 撞击视觉反馈（延迟调用，避免物理回调中直接操作场景树）
	var hit_pos: Vector2 = target.global_position if target is Node2D else global_position
	call_deferred("_spawn_ram_vfx", hit_pos, data.ram_damage)

	# 撞击命中音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("ram_hit", hit_pos, 0.0, randf_range(0.8, 1.2))

	# 重置撞击冷却
	ram_cooldown_timer = data.ram_cooldown

## 撞击视觉反馈（延迟调用，安全操作场景树）
func _spawn_ram_vfx(hit_pos: Vector2, damage: int) -> void:
	var vfx = get_node_or_null("/root/VFXManager")
	if vfx == null:
		return

	# 1. 伤害数字
	vfx.spawn_damage_number(get_parent(), hit_pos, damage, Color(1, 0.9, 0.3))

	# 2. 撞击粒子爆发
	vfx.spawn_ram_impact(get_parent(), hit_pos, Color(1, 0.8, 0.3, 1))

	# 3. 虫子本身白色闪烁
	_flash_white()

## 虫子白色闪烁效果
func _flash_white() -> void:
	if not is_instance_valid(self):
		return
	_original_modulate = modulate
	modulate = Color.WHITE
	var tween = create_tween()
	tween.tween_property(self, "modulate", _original_modulate, 0.15)

## 应用特殊能力
func _apply_ability(target: Node) -> void:
	match data.ability_type:
		BugData.AbilityType.POISON:
			if target.has_method("apply_poison"):
				target.apply_poison(data.ability_value, data.ability_duration)
				print("[虫子] ", data.bug_name, " 对敌人施加毒")

		BugData.AbilityType.STUN:
			if target.has_method("apply_stun"):
				target.apply_stun(data.ability_duration)
				print("[虫子] ", data.bug_name, " 眩晕敌人")

		BugData.AbilityType.SLOW:
			if target.has_method("apply_slow"):
				target.apply_slow(data.ability_value, data.ability_duration)
				print("[虫子] ", data.bug_name, " 减速敌人")

## 受伤
func take_damage(amount: int) -> void:
	current_health -= amount
	print("[虫子] ", data.bug_name, " 受伤:", amount, " 剩余血量:", current_health)
	if current_health <= 0:
		die()

## 治疗
func heal(amount: int) -> void:
	current_health = mini(current_health + amount, data.max_health)
	print("[虫子] ", data.bug_name, " 治疗:", amount, " 当前血量:", current_health)

## 速度加成（通过 _physics_process 计时，避免 lambda capture 错误）
func add_speed_boost(multiplier: float, duration: float) -> void:
	# 如果已有速度加成，先恢复再叠加
	if _speed_boost_timer > 0:
		_current_follow_speed = _speed_boost_original
	_speed_boost_original = _current_follow_speed
	_current_follow_speed *= multiplier
	_speed_boost_timer = duration
	print("[虫子] ", data.bug_name, " 速度加成: ", multiplier, "x 持续: ", duration)

## 再生（通过 _physics_process 计时，避免 lambda capture 错误）
func activate_regeneration(amount: float, duration: float) -> void:
	_regen_amount = amount
	_regen_timer = duration
	_regen_tick = 1.0  # 第一秒后开始治疗
	print("[虫子] ", data.bug_name, " 再生激活！每秒恢复: ", amount)

## 死亡（触发爆炸能力）
func die() -> void:
	print("[虫子] ", data.bug_name, " 死亡")

	# 死亡音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("enemy_die", global_position, -3.0)

	# 死亡爆炸
	if data.ability_type == BugData.AbilityType.EXPLODE:
		_explode()

	SwarmManager.remove_bug(self)

## 爆炸（爆破者专用）
func _explode() -> void:
	print("[虫子] ", data.bug_name, " 爆炸！范围:", data.ability_value)
	# 爆炸音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx_at("ram_hit", global_position, 3.0, 0.6)
	# 获取范围内的敌人
	var enemies = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		if global_position.distance_to(enemy.global_position) <= data.ability_value:
			if enemy.has_method("take_damage"):
				enemy.take_damage(data.attack_damage)
