class_name SkillExecutor
extends Node
## 技能执行器 — 执行技能的实际效果（参考咒语旅团）

# 技能数据
var skill_data: Dictionary = {}

# VFX 管理器引用（自动获取）
var vfx: VFXManager

func _ready() -> void:
	_load_skill_data()
	# 延迟获取 VFXManager（确保 Autoload 已初始化）
	call_deferred("_init_vfx")

func _init_vfx() -> void:
	# VFXManager 是 Autoload，直接通过名字获取
	if has_node("/root/VFXManager"):
		vfx = get_node("/root/VFXManager")
		print("[技能执行器] VFXManager 已连接")
	else:
		push_warning("[技能执行器] VFXManager 未找到！粒子特效将不可用")

func _load_skill_data() -> void:
	# 加载所有技能数据
	var skill_files = [
		"res://data/skills/fire_bolt.tres",
		"res://data/skills/ice_shard.tres",
		"res://data/skills/lightning.tres",
		"res://data/skills/poison_cloud.tres",
		"res://data/skills/heal_pulse.tres",
		"res://data/skills/shield.tres",
		"res://data/skills/speed_boost.tres",
		"res://data/skills/thorns.tres",
	]

	for file_path in skill_files:
		if ResourceLoader.exists(file_path):
			var skill = load(file_path)
			if skill:
				skill_data[skill.skill_name] = skill

	print("[技能执行器] 加载了 ", skill_data.size(), " 个技能数据")

## 执行技能效果
func execute_skill(skill: SkillOrb, caster: Node2D) -> void:
	var level_mult = skill.get_level_multiplier()
	print("[技能执行器] 执行技能: ", skill.skill_name, " Lv.", skill.current_level, " 倍率: ", level_mult)

	match skill.skill_name:
		"火球":
			_execute_fire_bolt(caster, level_mult)
		"冰锥":
			_execute_ice_shard(caster, level_mult)
		"闪电":
			_execute_lightning(caster, level_mult)
		"毒雾":
			_execute_poison_cloud(caster, level_mult)
		"治疗脉冲":
			_execute_heal_pulse(caster, level_mult)
		"护盾":
			_execute_shield(caster, level_mult)
		"加速":
			_execute_speed_boost(caster, level_mult)
		"荆棘":
			_execute_thorns(caster, level_mult)
		# 合成技能
		"毒焰":
			_execute_toxic_inferno(caster, level_mult)
		"冰风暴":
			_execute_frozen_storm(caster, level_mult)
		"狂暴":
			_execute_berserker(caster, level_mult)
		"复仇":
			_execute_retribution(caster, level_mult)
		"蒸汽爆炸":
			_execute_steam_blast(caster, level_mult)
		"再生":
			_execute_regeneration(caster, level_mult)
		"超载":
			_execute_overcharge(caster, level_mult)
		"神圣保护":
			_execute_divine_protection(caster, level_mult)
		"地狱冲刺":
			_execute_inferno_dash(caster, level_mult)
		"冰霜护甲":
			_execute_frost_armor(caster, level_mult)
		"瘟疫":
			_execute_plague(caster, level_mult)
		"刀舞":
			_execute_blade_dance(caster, level_mult)

# ========== 基础技能效果 ==========

## 火球 — 从虫子位置发射火球造成伤害（带火焰拖尾粒子）
func _execute_fire_bolt(caster: Node2D, level_mult: float = 1.0) -> void:
	var nearest_enemy = _find_nearest_enemy(caster)
	if nearest_enemy == null:
		return

	# 根据等级确定投射物数量和伤害
	var projectile_count = 1
	var damage_per_hit = int(30 * level_mult)

	if level_mult >= 2.0:  # Lv3
		projectile_count = 3
		damage_per_hit = 25  # 单发降低，总伤害75
	elif level_mult >= 1.3:  # Lv2
		projectile_count = 2
		damage_per_hit = 22  # 单发降低，总伤害44

	# 从随机虫子位置发射
	var spawn_pos = _get_random_bug_position(caster.global_position)

	for i in range(projectile_count):
		var angle_off = 0.0
		if projectile_count > 1:
			angle_off = (i - (projectile_count - 1) / 2.0) * 0.3
		var fireball = _create_projectile(spawn_pos, Color.ORANGE, angle_off)
		fireball.set("damage", damage_per_hit)
		fireball.set("speed", 400.0)
		fireball.set("target", nearest_enemy)
		fireball.set("trail_type", "fire")

	print("[技能] 火球发射！数量: ", projectile_count, " 单发伤害: ", damage_per_hit)

## 冰锥 — 从虫子位置发射冰锥减速敌人（带冰晶拖尾粒子）
func _execute_ice_shard(caster: Node2D, level_mult: float = 1.0) -> void:
	var nearest_enemy = _find_nearest_enemy(caster)
	if nearest_enemy == null:
		return

	# 根据等级确定投射物数量和伤害
	var projectile_count = 1
	var damage_per_hit = int(20 * level_mult)
	var slow_factor = 0.3 + (level_mult - 1.0) * 0.1
	var slow_duration = 2.0 + (level_mult - 1.0) * 0.5

	if level_mult >= 2.0:  # Lv3
		projectile_count = 3
		damage_per_hit = 18
	elif level_mult >= 1.3:  # Lv2
		projectile_count = 2
		damage_per_hit = 16

	# 从随机虫子位置发射
	var spawn_pos = _get_random_bug_position(caster.global_position)

	for i in range(projectile_count):
		var angle_off = 0.0
		if projectile_count > 1:
			angle_off = (i - (projectile_count - 1) / 2.0) * 0.3
		var ice_shard = _create_projectile(spawn_pos, Color.CYAN, angle_off)
		ice_shard.set("damage", damage_per_hit)
		ice_shard.set("speed", 350.0)
		ice_shard.set("target", nearest_enemy)
		ice_shard.set("slow_factor", slow_factor)
		ice_shard.set("slow_duration", slow_duration)
		ice_shard.set("trail_type", "ice")

	print("[技能] 冰锥发射！数量: ", projectile_count, " 单发伤害: ", damage_per_hit)

## 闪电 — 从虫子位置释放连锁闪电（锯齿电弧 + 震屏 + 伤害数字）
func _execute_lightning(caster: Node2D, level_mult: float = 1.0) -> void:
	var base_range = 200.0 + (level_mult - 1.0) * 50.0
	var enemies = _find_enemies_in_range(caster, base_range)
	if enemies.size() == 0:
		return

	# 根据等级确定连锁数量和伤害
	var chain_count = 3
	var damage_per_hit = int(35 * level_mult)

	if level_mult >= 2.0:  # Lv3
		chain_count = 5
		damage_per_hit = 30  # 单跳降低
	elif level_mult >= 1.3:  # Lv2
		chain_count = 4
		damage_per_hit = 32  # 单跳略降

	chain_count = min(chain_count, enemies.size())

	# 从随机虫子位置释放
	var origin_pos = _get_random_bug_position(caster.global_position)
	var scene = get_tree().current_scene
	for i in range(chain_count):
		var enemy = enemies[i]
		if enemy.has_method("take_damage"):
			enemy.take_damage(damage_per_hit)
			if vfx:
				# 锯齿闪电
				vfx.spawn_lightning_zigzag(scene, origin_pos, enemy.global_position)
				# 击中粒子
				vfx.spawn_lightning_impact(scene, enemy.global_position)
				# 命中闪光
				vfx.spawn_hit_flash(scene, enemy.global_position, Color(1, 1, 0.5), 25.0)
				# 伤害数字
				vfx.spawn_damage_number(scene, enemy.global_position, damage_per_hit, Color(1, 1, 0.5))
			else:
				_create_lightning_effect(origin_pos, enemy.global_position)

	# 屏幕震动
	if vfx:
		vfx.shake_screen(4.0, 0.12)

	print("[技能] 闪电连锁！伤害: ", damage_per_hit, " 连锁: ", chain_count)

## 毒雾 — 从虫子位置释放区域毒伤（毒气粒子云）
func _execute_poison_cloud(caster: Node2D, level_mult: float = 1.0) -> void:
	var base_radius = 150.0
	var poison_damage = 8.0
	var poison_duration = 4.0

	# 根据等级调整
	if level_mult >= 2.0:  # Lv3
		base_radius = 220.0
		poison_damage = 10.0
		poison_duration = 5.0
	elif level_mult >= 1.3:  # Lv2
		base_radius = 180.0
		poison_damage = 9.0
		poison_duration = 4.5

	var enemies = _find_enemies_in_range(caster, base_radius)
	if enemies.size() == 0:
		return

	# 从随机虫子位置释放
	var origin_pos = _get_random_bug_position(caster.global_position)
	var scene = get_tree().current_scene
	for enemy in enemies:
		if enemy.has_method("apply_poison"):
			enemy.apply_poison(poison_damage, poison_duration)
			if vfx:
				vfx.spawn_damage_number(scene, enemy.global_position, int(poison_damage), Color(0.5, 1, 0.3))

	# 毒雾粒子特效
	if vfx:
		vfx.spawn_poison_cloud(scene, origin_pos, base_radius)
		vfx.shake_screen(2.0, 0.1)
	else:
		_create_aoe_effect(origin_pos, Color.GREEN, base_radius)

	print("[技能] 毒雾释放！范围: ", base_radius, " 毒伤: ", poison_damage)

## 治疗脉冲 — 治疗友军（绿色上升光点）
func _execute_heal_pulse(caster: Node2D, level_mult: float = 1.0) -> void:
	var heal_amount = 20
	var bug_heal_amount = 15

	# 根据等级调整
	if level_mult >= 2.0:  # Lv3
		heal_amount = 35
		bug_heal_amount = 25
	elif level_mult >= 1.3:  # Lv2
		heal_amount = 28
		bug_heal_amount = 20

	# 治疗虫后
	if caster.has_method("heal"):
		caster.heal(heal_amount)

	# 治疗所有虫子
	var bugs = SwarmManager.get_all_bugs()
	for bug in bugs:
		if not is_instance_valid(bug):
			continue
		if bug.has_method("heal"):
			bug.heal(bug_heal_amount)

	# 治疗粒子特效
	if vfx:
		vfx.spawn_heal_aura(get_tree().current_scene, caster.global_position, 200.0)
	else:
		_create_aoe_effect(caster.global_position, Color.PINK, 200.0)

	print("[技能] 治疗脉冲！虫后: +", heal_amount, " 虫子: +", bug_heal_amount)

## 护盾 — 增加护甲（蓝色旋转光环）
func _execute_shield(caster: Node2D, level_mult: float = 1.0) -> void:
	var shield_amount = 30
	var shield_duration = 5.0

	# 根据等级调整
	if level_mult >= 2.0:  # Lv3
		shield_amount = 50
		shield_duration = 7.0
	elif level_mult >= 1.3:  # Lv2
		shield_amount = 40
		shield_duration = 6.0

	if caster.has_method("add_shield"):
		caster.add_shield(shield_amount, shield_duration)

	# 护盾光环粒子
	if vfx:
		vfx.spawn_shield_aura(get_tree().current_scene, caster.global_position, shield_duration)
	else:
		_create_shield_effect(caster)

	print("[技能] 护盾激活！护甲: ", shield_amount, " 持续: ", shield_duration)

## 加速 — 增加移速/攻速（白色速度线残影）
func _execute_speed_boost(caster: Node2D, level_mult: float = 1.0) -> void:
	var speed_mult = 1.4
	var duration = 4.0

	# 根据等级调整
	if level_mult >= 2.0:  # Lv3
		speed_mult = 1.7
		duration = 5.5
	elif level_mult >= 1.3:  # Lv2
		speed_mult = 1.55
		duration = 4.5

	if caster.has_method("add_speed_boost"):
		caster.add_speed_boost(speed_mult, duration)

	# 增加所有虫子速度
	var bugs = SwarmManager.get_all_bugs()
	for bug in bugs:
		if not is_instance_valid(bug):
			continue
		if bug.has_method("add_speed_boost"):
			bug.add_speed_boost(speed_mult, duration)

	# 加速残影粒子
	if vfx:
		vfx.spawn_speed_aura(get_tree().current_scene, caster.global_position, duration)
	else:
		_create_speed_effect(caster)

	print("[技能] 加速激活！速度: ", speed_mult, "x 持续: ", duration)

## 荆棘 — 反射伤害（棕色刺状环绕）
func _execute_thorns(caster: Node2D, level_mult: float = 1.0) -> void:
	var reflect_percent = 0.25
	var duration = 10.0

	# 根据等级调整
	if level_mult >= 2.0:  # Lv3
		reflect_percent = 0.45
		duration = 13.0
	elif level_mult >= 1.3:  # Lv2
		reflect_percent = 0.35
		duration = 11.0

	if caster.has_method("activate_thorns"):
		caster.activate_thorns(reflect_percent, duration)

	# 荆棘环绕粒子
	if vfx:
		vfx.spawn_thorns_aura(get_tree().current_scene, caster.global_position, duration)
	else:
		_create_thorns_effect(caster)

	print("[技能] 荆棘激活！反射: ", reflect_percent * 100, "% 持续: ", duration)

# ========== 合成技能效果 ==========

## 毒焰 — 从虫子位置释放燃烧毒区域（紫绿毒火双层粒子 + 伤害数字）
func _execute_toxic_inferno(caster: Node2D, level_mult: float = 1.0) -> void:
	var base_radius = 180.0
	var damage = 50
	var poison_damage = 12.0
	var poison_duration = 4.0

	# 根据等级调整
	if level_mult >= 2.0:  # Lv3
		base_radius = 240.0
		damage = 45
		poison_damage = 14.0
		poison_duration = 5.0
	elif level_mult >= 1.3:  # Lv2
		base_radius = 210.0
		damage = 48
		poison_damage = 13.0
		poison_duration = 4.5

	var enemies = _find_enemies_in_range(caster, base_radius)
	var origin_pos = _get_random_bug_position(caster.global_position)
	var scene = get_tree().current_scene
	for enemy in enemies:
		if enemy.has_method("take_damage"):
			enemy.take_damage(damage)
			if vfx:
				vfx.spawn_damage_number(scene, enemy.global_position, damage, Color(0.8, 0.4, 0.1))
		if enemy.has_method("apply_poison"):
			enemy.apply_poison(poison_damage, poison_duration)

	if vfx:
		vfx.spawn_toxic_inferno(scene, origin_pos, base_radius)
		vfx.shake_screen(5.0, 0.15)
	else:
		_create_aoe_effect(origin_pos, Color.DARK_GREEN, base_radius)
	print("[技能] 毒焰爆发！范围: ", base_radius, " 伤害: ", damage)

## 冰风暴 — 从虫子位置释放连锁冰冻（冰晶+电弧双层粒子 + 伤害数字）
func _execute_frozen_storm(caster: Node2D, level_mult: float = 1.0) -> void:
	var base_radius = 250.0
	var damage_per_hit = 40
	var chain_count = 5
	var stun_duration = 2.0

	# 根据等级调整
	if level_mult >= 2.0:  # Lv3
		base_radius = 320.0
		damage_per_hit = 35
		chain_count = 7
		stun_duration = 2.5
	elif level_mult >= 1.3:  # Lv2
		base_radius = 280.0
		damage_per_hit = 38
		chain_count = 6
		stun_duration = 2.2

	var enemies = _find_enemies_in_range(caster, base_radius)
	var origin_pos = _get_random_bug_position(caster.global_position)
	var actual_count = min(chain_count, enemies.size())
	var scene = get_tree().current_scene
	for i in range(actual_count):
		var enemy = enemies[i]
		if enemy.has_method("take_damage"):
			enemy.take_damage(damage_per_hit)
			if vfx:
				vfx.spawn_damage_number(scene, enemy.global_position, damage_per_hit, Color(0.5, 0.8, 1))
		if enemy.has_method("apply_stun"):
			enemy.apply_stun(stun_duration)

	if vfx:
		vfx.spawn_frozen_storm(scene, origin_pos, base_radius)
		vfx.shake_screen(5.0, 0.15)
	else:
		_create_aoe_effect(origin_pos, Color.CYAN, base_radius)
	print("[技能] 冰风暴！范围: ", base_radius, " 连锁: ", actual_count)

## 狂暴 — +50%伤害，+30%攻速，10%吸血（红色怒气爆发）
func _execute_berserker(caster: Node2D, level_mult: float = 1.0) -> void:
	var damage_mult = 1.5 + (level_mult - 1.0) * 0.2
	var speed_mult = 1.3 + (level_mult - 1.0) * 0.1
	var lifesteal = 0.1 + (level_mult - 1.0) * 0.05
	var duration = 8.0 + (level_mult - 1.0) * 2.0
	if caster.has_method("activate_berserker"):
		caster.activate_berserker(damage_mult, speed_mult, lifesteal, duration)

	if vfx:
		vfx.spawn_berserker(get_tree().current_scene, caster.global_position)
		vfx.shake_screen(6.0, 0.2)
	else:
		_create_aoe_effect(caster.global_position, Color.DARK_RED, 100.0)
	print("[技能] 狂暴激活！伤害: ", damage_mult, "x 速度: ", speed_mult, "x 吸血: ", lifesteal * 100, "%")

## 复仇 — 反射80%伤害，+20护甲（暗红护盾）
func _execute_retribution(caster: Node2D, level_mult: float = 1.0) -> void:
	var reflect_percent = 0.8 + (level_mult - 1.0) * 0.1
	var armor = int(20 * level_mult)
	var duration = 10.0 + (level_mult - 1.0) * 2.0
	if caster.has_method("activate_retribution"):
		caster.activate_retribution(reflect_percent, armor, duration)

	if vfx:
		vfx.spawn_retribution(get_tree().current_scene, caster.global_position, duration)
	else:
		_create_shield_effect(caster)
	print("[技能] 复仇激活！反射: ", reflect_percent * 100, "% 护甲: ", armor)

## 蒸汽爆炸 — 从虫子位置释放击退+致盲（灰白蒸汽云 + 伤害数字）
func _execute_steam_blast(caster: Node2D, level_mult: float = 1.0) -> void:
	var base_radius = 150.0
	var damage = 25
	var slow_factor = 0.5
	var slow_duration = 3.0

	# 根据等级调整
	if level_mult >= 2.0:  # Lv3
		base_radius = 200.0
		damage = 22
		slow_factor = 0.6
		slow_duration = 3.5
	elif level_mult >= 1.3:  # Lv2
		base_radius = 175.0
		damage = 24
		slow_factor = 0.55
		slow_duration = 3.2

	var enemies = _find_enemies_in_range(caster, base_radius)
	var origin_pos = _get_random_bug_position(caster.global_position)
	var scene = get_tree().current_scene
	for enemy in enemies:
		if enemy.has_method("take_damage"):
			enemy.take_damage(damage)
			if vfx:
				vfx.spawn_damage_number(scene, enemy.global_position, damage, Color(0.7, 0.7, 0.7))
		if enemy.has_method("apply_slow"):
			enemy.apply_slow(slow_factor, slow_duration)

	if vfx:
		vfx.spawn_steam_blast(scene, origin_pos, base_radius)
		vfx.shake_screen(3.0, 0.12)
	else:
		_create_aoe_effect(origin_pos, Color.GRAY, base_radius)
	print("[技能] 蒸汽爆炸！范围: ", base_radius, " 伤害: ", damage)

## 再生 — 所有单位+3 HP/s（持续绿色光点）
func _execute_regeneration(caster: Node2D, level_mult: float = 1.0) -> void:
	var regen_amount = 3.0 * level_mult
	var duration = 10.0 + (level_mult - 1.0) * 2.0
	if caster.has_method("activate_regeneration"):
		caster.activate_regeneration(regen_amount, duration)

	var bugs = SwarmManager.get_all_bugs()
	for bug in bugs:
		if not is_instance_valid(bug):
			continue
		if bug.has_method("activate_regeneration"):
			bug.activate_regeneration(regen_amount, duration)

	if vfx:
		vfx.spawn_regeneration(get_tree().current_scene, caster.global_position, duration)
	else:
		_create_aoe_effect(caster.global_position, Color.LIGHT_GREEN, 200.0)
	print("[技能] 再生激活！每秒: +", regen_amount, " 持续: ", duration)

## 超载 — 攻击连锁到2个敌人（电弧环绕）
func _execute_overcharge(caster: Node2D, level_mult: float = 1.0) -> void:
	var chain_count = int(2 + (level_mult - 1.0))
	var duration = 8.0 + (level_mult - 1.0) * 2.0
	if caster.has_method("activate_chain_attack"):
		caster.activate_chain_attack(chain_count, duration)

	if vfx:
		vfx.spawn_overcharge(get_tree().current_scene, caster.global_position, duration)
	else:
		_create_lightning_effect(caster.global_position, caster.global_position + Vector2(50, 0))
	print("[技能] 超载激活！连锁: ", chain_count, " 持续: ", duration)

## 神圣保护 — HP<20%时免疫3秒（金色光盾）
func _execute_divine_protection(caster: Node2D, level_mult: float = 1.0) -> void:
	var threshold = 0.2 + (level_mult - 1.0) * 0.05
	var immunity_duration = 3.0 + (level_mult - 1.0) * 0.5
	if caster.has_method("activate_divine_protection"):
		caster.activate_divine_protection(threshold, immunity_duration)

	if vfx:
		vfx.spawn_divine_protection(get_tree().current_scene, caster.global_position, 3.0)
	else:
		_create_shield_effect(caster)
	print("[技能] 神圣保护激活！")

## 地狱冲刺 — 冲刺留下火焰轨迹
func _execute_inferno_dash(caster: Node2D, level_mult: float = 1.0) -> void:
	var damage = 30.0 * level_mult
	var duration = 8.0 + (level_mult - 1.0) * 2.0
	if caster.has_method("activate_fire_trail"):
		caster.activate_fire_trail(damage, duration)

	if vfx:
		vfx.spawn_inferno_dash(get_tree().current_scene, caster.global_position, duration)
	else:
		_create_aoe_effect(caster.global_position, Color.ORANGE_RED, 100.0)
	print("[技能] 地狱冲刺激活！伤害: ", damage, " 持续: ", duration)

## 冰霜护甲 — +40护甲，攻击者减速（冰蓝护甲光环）
func _execute_frost_armor(caster: Node2D, level_mult: float = 1.0) -> void:
	var armor = int(40 * level_mult)
	var slow_percent = 0.3 + (level_mult - 1.0) * 0.1
	var duration = 10.0 + (level_mult - 1.0) * 2.0
	if caster.has_method("activate_frost_armor"):
		caster.activate_frost_armor(armor, slow_percent, duration)

	if vfx:
		vfx.spawn_frost_armor(get_tree().current_scene, caster.global_position, duration)
	else:
		_create_shield_effect(caster)
	print("[技能] 冰霜护甲激活！护甲: ", armor, " 减速: ", slow_percent * 100, "%")

## 瘟疫 — 敌人死亡时爆炸（暗绿毒爆）
func _execute_plague(caster: Node2D, level_mult: float = 1.0) -> void:
	var explosion_damage = int(40 * level_mult)
	var explosion_range = 100.0 + (level_mult - 1.0) * 20.0
	var duration = 10.0 + (level_mult - 1.0) * 2.0
	if caster.has_method("activate_plague"):
		caster.activate_plague(explosion_damage, explosion_range, duration)

	if vfx:
		vfx.spawn_plague(get_tree().current_scene, caster.global_position)
		vfx.shake_screen(4.0, 0.15)
	else:
		_create_aoe_effect(caster.global_position, Color.DARK_GREEN, explosion_range)
	print("[技能] 瘟疫激活！爆炸伤害: ", explosion_damage, " 范围: ", explosion_range)

## 刀舞 — 近战攻击者受伤害（银色刀光环绕）
func _execute_blade_dance(caster: Node2D, level_mult: float = 1.0) -> void:
	var damage = int(15 * level_mult)
	var speed_mult = 1.2 + (level_mult - 1.0) * 0.1
	var duration = 10.0 + (level_mult - 1.0) * 2.0
	if caster.has_method("activate_blade_dance"):
		caster.activate_blade_dance(damage, speed_mult, duration)

	if vfx:
		vfx.spawn_blade_dance(get_tree().current_scene, caster.global_position, duration)
	else:
		_create_aoe_effect(caster.global_position, Color.SILVER, 100.0)
	print("[技能] 刀舞激活！伤害: ", damage, " 速度: ", speed_mult, "x")

# ========== 辅助函数 ==========

## 获取随机虫子位置（用于攻击技能发射点）
func _get_random_bug_position(fallback: Vector2) -> Vector2:
	var bugs = SwarmManager.get_all_bugs()
	# 过滤掉已释放的虫子
	var valid_bugs: Array = []
	for bug in bugs:
		if is_instance_valid(bug):
			valid_bugs.append(bug)
	if valid_bugs.size() > 0:
		var bug = valid_bugs[randi() % valid_bugs.size()]
		return bug.global_position
	return fallback

## 获取最近虫子位置（用于需要精确瞄准的技能）
func _get_nearest_bug_position(target_pos: Vector2, fallback: Vector2) -> Vector2:
	var bugs = SwarmManager.get_all_bugs()
	var nearest: Node2D = null
	var min_dist: float = INF
	for bug in bugs:
		if not is_instance_valid(bug):
			continue
		var dist = target_pos.distance_to(bug.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = bug
	if nearest != null:
		return nearest.global_position
	return fallback

## 查找最近的敌人
func _find_nearest_enemy(caster: Node2D) -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemy")
	if enemies.size() == 0:
		return null

	var nearest = enemies[0]
	var min_dist = caster.global_position.distance_to(nearest.global_position)

	for enemy in enemies:
		var dist = caster.global_position.distance_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = enemy

	return nearest

## 查找范围内的敌人
func _find_enemies_in_range(caster: Node2D, range: float) -> Array[Node2D]:
	var enemies = get_tree().get_nodes_in_group("enemy")
	var result: Array[Node2D] = []

	for enemy in enemies:
		if caster.global_position.distance_to(enemy.global_position) <= range:
			result.append(enemy)

	return result

## 创建投射物（使用 SkillProjectile 场景）
var _projectile_scene: PackedScene = preload("res://scenes/SkillProjectile.tscn")

func _create_projectile(pos: Vector2, color: Color, angle_offset: float = 0.0) -> Node2D:
	var projectile = _projectile_scene.instantiate()
	projectile.global_position = pos

	# 设置投射物颜色
	var body = projectile.get_node_or_null("Body")
	if body and body is ColorRect:
		body.color = color

	# 设置角度偏移
	if angle_offset != 0.0:
		projectile.set("angle_offset", angle_offset)

	get_tree().current_scene.add_child(projectile)
	return projectile

## 创建 AOE 特效（后备方案）
func _create_aoe_effect(pos: Vector2, color: Color, radius: float) -> void:
	var effect = ColorRect.new()
	effect.color = Color(color.r, color.g, color.b, 0.3)
	effect.size = Vector2(radius * 2, radius * 2)
	effect.position = pos - Vector2(radius, radius)
	get_tree().current_scene.add_child(effect)

	var tween = effect.create_tween()
	tween.tween_property(effect, "modulate:a", 0.0, 0.5)
	tween.tween_callback(effect.queue_free)

## 创建闪电特效（保留线段，增强视觉）
func _create_lightning_effect(from: Vector2, to: Vector2) -> void:
	var line = Line2D.new()
	line.add_point(from)
	line.add_point(to)
	line.default_color = Color.YELLOW
	line.width = 3.0
	get_tree().current_scene.add_child(line)

	var tween = line.create_tween()
	tween.tween_property(line, "modulate:a", 0.0, 0.2)
	tween.tween_callback(line.queue_free)

## 创建护盾特效（后备方案）
func _create_shield_effect(caster: Node2D) -> void:
	var shield = ColorRect.new()
	shield.color = Color(0, 0.5, 1, 0.3)
	shield.size = Vector2(60, 60)
	shield.position = caster.global_position - Vector2(30, 30)
	get_tree().current_scene.add_child(shield)

	var tween = shield.create_tween()
	tween.tween_property(shield, "modulate:a", 0.0, 3.0)
	tween.tween_callback(shield.queue_free)

## 创建加速特效（后备方案）
func _create_speed_effect(caster: Node2D) -> void:
	var effect = ColorRect.new()
	effect.color = Color(1, 1, 1, 0.3)
	effect.size = Vector2(40, 40)
	effect.position = caster.global_position - Vector2(20, 20)
	get_tree().current_scene.add_child(effect)

	var tween = effect.create_tween()
	tween.tween_property(effect, "modulate:a", 0.0, 1.0)
	tween.tween_callback(effect.queue_free)

## 创建荆棘特效（后备方案）
func _create_thorns_effect(caster: Node2D) -> void:
	var effect = ColorRect.new()
	effect.color = Color(0.6, 0.3, 0, 0.3)
	effect.size = Vector2(50, 50)
	effect.position = caster.global_position - Vector2(25, 25)
	get_tree().current_scene.add_child(effect)

	var tween = effect.create_tween()
	tween.tween_property(effect, "modulate:a", 0.0, 2.0)
	tween.tween_callback(effect.queue_free)
