extends CharacterBody2D
## 虫后 — WASD移动，经验升级系统，技能选择，技能执行（参考咒语旅团）

@export var speed: float = 250.0

# --- 经验系统 ---
var experience: int = 0
var level: int = 1
var experience_to_next_level: int = 50

# --- 技能系统 ---
var skill_selection_ui: SkillSelectionUI = null
var skill_executor: SkillExecutor = null
var active_skills: Array[SkillOrb] = []
var skill_cooldowns: Dictionary = {}

# --- 技能效果状态 ---
var shield_amount: int = 0
var speed_multiplier: float = 1.0
var damage_multiplier: float = 1.0
var thorns_damage: int = 0
var regeneration_amount: float = 0.0
var chain_attack_count: int = 0

signal experience_changed(current: int, required: int)
signal level_up(new_level: int)
signal skill_cooldown_changed(skill_name: String, current: float, max_cooldown: float)
signal skill_activated(skill_name: String, skill_color: Color, skill_level: int)

func _ready() -> void:
	add_to_group("player")
	print("[虫后] 初始化完成，位置: ", global_position)
	call_deferred("_init_swarm")
	call_deferred("_init_skill_ui")
	call_deferred("_init_skill_executor")
	Game.game_over.connect(_on_game_over)
	# 连接合成完成信号
	SkillSlotManager.synthesis_completed.connect(_on_synthesis_completed)

func _init_swarm() -> void:
	SwarmManager.spawn_initial_bugs(global_position, 5)

func _init_skill_ui() -> void:
	skill_selection_ui = preload("res://scenes/SkillSelectionUI.tscn").instantiate()
	skill_selection_ui.skill_selected.connect(_on_skill_selected)
	get_tree().current_scene.add_child(skill_selection_ui)
	print("[虫后] 技能选择 UI 已初始化")

func _init_skill_executor() -> void:
	skill_executor = SkillExecutor.new()
	add_child(skill_executor)
	print("[虫后] 技能执行器已初始化")

func _physics_process(delta: float) -> void:
	# 处理移动
	var input := Vector2.ZERO
	input.x = Input.get_axis("move_left", "move_right")
	input.y = Input.get_axis("move_up", "move_down")

	if input != Vector2.ZERO:
		velocity = input.normalized() * speed * speed_multiplier
	else:
		velocity = Vector2.ZERO

	move_and_slide()

	# 更新技能冷却
	_update_skill_cooldowns(delta)

	# 执行自动技能
	_execute_auto_skills()

## 添加经验值
func add_experience(amount: int) -> void:
	experience += amount
	print("[虫后] 获得经验: ", amount, " 总经验: ", experience, "/", experience_to_next_level)
	experience_changed.emit(experience, experience_to_next_level)
	# 经验拾取音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx("experience_pickup", -3.0, randf_range(0.95, 1.05))
	while experience >= experience_to_next_level:
		_level_up()

## 升级
func _level_up() -> void:
	experience -= experience_to_next_level
	level += 1
	experience_to_next_level = int(50 * pow(1.2, level - 1))

	print("[虫后] 升级！等级: ", level)
	level_up.emit(level)
	# 升级音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx("level_up", 3.0)

	if skill_selection_ui:
		skill_selection_ui.open(level)

## 技能被选择
func _on_skill_selected(skill: SkillOrb) -> void:
	print("[虫后] 选择技能: ", skill.skill_name)
	# 技能选择音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx("skill_select")

	# 检查是否已有该技能（升级逻辑）
	var existing_skill = _find_active_skill(skill.skill_name)
	if existing_skill != null:
		# 已有该技能，尝试升级
		if existing_skill.level_up():
			print("[虫后] 技能升级: ", skill.skill_name, " -> Lv.", existing_skill.current_level)
			# 升级后立即执行一次强化效果
			_execute_skill(existing_skill)
		else:
			print("[虫后] 技能已满级: ", skill.skill_name)
		return

	# 新技能，添加到技能槽
	var added = SkillSlotManager.add_skill(skill)
	if added:
		print("[虫后] 新技能已添加到技能槽: ", skill.skill_name)
		# 立即执行技能效果
		_execute_skill(skill)
		# 添加到活跃技能列表
		active_skills.append(skill)
		# 设置冷却
		skill_cooldowns[skill.skill_name] = SKILL_COOLDOWN_MAX
		# 通知HUD
		skill_activated.emit(skill.skill_name, skill.color, skill.current_level)

## 查找已有的活跃技能
func _find_active_skill(skill_name: String) -> SkillOrb:
	for skill in active_skills:
		if skill.skill_name == skill_name:
			return skill
	return null

## 合成完成回调 — 将合成技能加入活跃列表并立即执行
func _on_synthesis_completed(slot_a: int, slot_b: int, result: SkillOrb) -> void:
	print("[虫后] 合成技能完成: ", result.skill_name)
	# 添加到活跃技能列表
	active_skills.append(result)
	skill_cooldowns[result.skill_name] = SKILL_COOLDOWN_MAX
	# 立即执行合成技能效果
	_execute_skill(result)
	# 通知HUD
	skill_activated.emit(result.skill_name, result.color, result.current_level)

## 执行技能
func _execute_skill(skill: SkillOrb) -> void:
	if skill_executor:
		skill_executor.execute_skill(skill, self)
		# 技能执行音效
		var audio = get_node_or_null("/root/AudioManager")
		if audio:
			audio.play_sfx(_get_skill_sound_id(skill.skill_name), 0.0, randf_range(0.95, 1.05))

## 执行自动技能（定期执行）
func _execute_auto_skills() -> void:
	for skill in active_skills:
		var cooldown = skill_cooldowns.get(skill.skill_name, 0.0)
		if cooldown <= 0.0:
			_execute_skill(skill)
			skill_cooldowns[skill.skill_name] = SKILL_COOLDOWN_MAX

## 技能冷却常量
const SKILL_COOLDOWN_MAX: float = 5.0

## 更新技能冷却
func _update_skill_cooldowns(delta: float) -> void:
	for skill_name in skill_cooldowns:
		if skill_cooldowns[skill_name] > 0:
			skill_cooldowns[skill_name] -= delta
			if skill_cooldowns[skill_name] < 0:
				skill_cooldowns[skill_name] = 0.0
		skill_cooldown_changed.emit(skill_name, skill_cooldowns[skill_name], SKILL_COOLDOWN_MAX)

# ========== 技能效果应用 ==========

## 治疗
func heal(amount: int) -> void:
	Game.health = mini(Game.health + amount, Game.max_health)
	Game.health_changed.emit(Game.health)
	print("[虫后] 治疗: ", amount, " 当前血量: ", Game.health)

## 添加护盾
func add_shield(amount: int, duration: float) -> void:
	shield_amount += amount
	print("[虫后] 获得护盾: ", amount, " 总护盾: ", shield_amount)
	# duration 秒后移除
	await get_tree().create_timer(duration).timeout
	shield_amount -= amount
	print("[虫后] 护盾消失，剩余: ", shield_amount)

## 受伤（考虑护盾）
func take_damage(amount: int) -> void:
	# 受伤音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx("player_hit", -2.0, randf_range(0.8, 1.0))
	if shield_amount > 0:
		var absorbed = mini(shield_amount, amount)
		shield_amount -= absorbed
		amount -= absorbed
		print("[虫后] 护盾吸收: ", absorbed, " 剩余护盾: ", shield_amount)

	if amount > 0:
		Game.take_damage(amount)

## 添加速度加成
func add_speed_boost(multiplier: float, duration: float) -> void:
	speed_multiplier *= multiplier
	print("[虫后] 速度加成: ", multiplier, "x")
	await get_tree().create_timer(duration).timeout
	speed_multiplier /= multiplier
	print("[虫后] 速度加成结束")

## 激活荆棘
func activate_thorns(damage_percent: float, duration: float) -> void:
	thorns_damage = int(Game.max_health * damage_percent)
	print("[虫后] 荆棘激活: 反射 ", thorns_damage, " 伤害")
	await get_tree().create_timer(duration).timeout
	thorns_damage = 0
	print("[虫后] 荆棘结束")

## 激活狂暴
func activate_berserker(damage_mult: float, speed_mult: float, lifesteal: float, duration: float) -> void:
	damage_multiplier *= damage_mult
	speed_multiplier *= speed_mult
	print("[虫后] 狂暴激活！伤害: ", damage_multiplier, "x 速度: ", speed_multiplier, "x")
	await get_tree().create_timer(duration).timeout
	damage_multiplier /= damage_mult
	speed_multiplier /= speed_mult
	print("[虫后] 狂暴结束")

## 激活复仇
func activate_retribution(reflect_percent: float, armor: int, duration: float) -> void:
	thorns_damage = int(Game.max_health * reflect_percent)
	print("[虫后] 复仇激活！反射: ", reflect_percent * 100, "% 护甲: ", armor)
	await get_tree().create_timer(duration).timeout
	thorns_damage = 0
	print("[虫后] 复仇结束")

## 激活再生
func activate_regeneration(amount: float, duration: float) -> void:
	regeneration_amount += amount
	print("[虫后] 再生激活！每秒恢复: ", regeneration_amount)
	# 定期治疗
	var timer = get_tree().create_timer(duration)
	while timer.time_left > 0:
		await get_tree().create_timer(1.0).timeout
		heal(int(regeneration_amount))
	regeneration_amount -= amount
	print("[虫后] 再生结束")

## 激活连锁攻击
func activate_chain_attack(count: int, duration: float) -> void:
	chain_attack_count += count
	print("[虫后] 连锁攻击激活！连锁次数: ", chain_attack_count)
	await get_tree().create_timer(duration).timeout
	chain_attack_count -= count
	print("[虫后] 连锁攻击结束")

## 激活神圣保护
func activate_divine_protection(health_threshold: float, immunity_duration: float) -> void:
	print("[虫后] 神圣保护激活！HP<", health_threshold * 100, "% 时免疫")
	# 这个效果需要在 take_damage 中检查
	# 暂时简化处理

## 激活火焰轨迹
func activate_fire_trail(damage: float, duration: float) -> void:
	print("[虫后] 火焰轨迹激活！伤害: ", damage)
	# 简化：直接对周围敌人造成伤害
	var enemies = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		if global_position.distance_to(enemy.global_position) < 100:
			if enemy.has_method("take_damage"):
				enemy.take_damage(int(damage))

## 激活冰霜护甲
func activate_frost_armor(armor: int, slow_percent: float, duration: float) -> void:
	print("[虫后] 冰霜护甲激活！护甲: ", armor, " 减速: ", slow_percent * 100, "%")
	# 简化：临时增加血量
	Game.max_health += armor
	Game.health += armor
	await get_tree().create_timer(duration).timeout
	Game.max_health -= armor
	Game.health = mini(Game.health, Game.max_health)
	print("[虫后] 冰霜护甲结束")

## 激活瘟疫
func activate_plague(explosion_damage: int, explosion_range: float, duration: float) -> void:
	print("[虫后] 瘟疫激活！敌人死亡时爆炸: ", explosion_damage, " 伤害")
	# 这个效果需要在敌人死亡时触发
	# 暂时简化处理

## 激活刀舞
func activate_blade_dance(damage: int, speed_mult: float, duration: float) -> void:
	thorns_damage = damage
	speed_multiplier *= speed_mult
	print("[虫后] 刀舞激活！反射: ", damage, " 速度: ", speed_mult, "x")
	await get_tree().create_timer(duration).timeout
	thorns_damage = 0
	speed_multiplier /= speed_mult
	print("[虫后] 刀舞结束")

## 根据技能名获取对应音效 ID
func _get_skill_sound_id(skill_name: String) -> String:
	match skill_name:
		"火球": return "skill_fire"
		"冰锥": return "skill_ice"
		"闪电": return "skill_lightning"
		"毒雾": return "skill_poison"
		"治疗脉冲": return "skill_heal"
		"护盾": return "skill_shield"
		"加速": return "skill_speed"
		"荆棘": return "skill_thorns"
		_: return "skill_combo"  # 合成技能统一用 combo 音效

func _on_game_over() -> void:
	set_physics_process(false)
	# 游戏结束音效
	var audio = get_node_or_null("/root/AudioManager")
	if audio:
		audio.play_sfx("game_over")
		audio.stop_bgm()
	print("虫后阵亡！最终分数: ", Game.score, " 最终等级: ", level)
	# 延迟重置，避免场景树状态冲突
	await get_tree().create_timer(2.0).timeout
	Game.reset()
	# 安全检查场景树
	if get_tree() != null and get_tree().current_scene != null:
		get_tree().reload_current_scene()
	else:
		print("[虫后] 场景树为空，无法重载")
