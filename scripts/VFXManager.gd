extends Node
## 粒子特效管理器 — 为所有技能提供粒子视觉效果
## 使用 CPUParticles2D 确保兼容性，程序化生成纹理（无需外部资源）

# 缓存的纹理
var _circle_texture: Texture2D

func _ready() -> void:
	_circle_texture = _create_circle_texture(16)

# ========== 投射物特效 ==========

## 火球拖尾粒子
func spawn_fire_trail(parent: Node2D, pos: Vector2) -> CPUParticles2D:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 12
	p.lifetime = 0.4
	p.one_shot = false
	p.explosiveness = 0.0
	p.texture = _circle_texture
	p.direction = Vector2(0, -1)
	p.spread = 30.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 50.0
	p.gravity = Vector2(0, -40)
	p.damping_min = 3.0
	p.damping_max = 3.0
	p.color = Color(1, 0.4, 0.1, 1)
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.7
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 0.6, 0.1, 1), Color(1, 0.2, 0, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	return p

## 火球命中爆炸
func spawn_fire_explosion(parent: Node2D, pos: Vector2) -> void:
	var p = _create_burst(pos, 25, 0.6)
	p.texture = _circle_texture
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 80.0
	p.initial_velocity_max = 200.0
	p.gravity = Vector2(0, 100)
	p.damping_min = 2.0
	p.damping_max = 2.0
	p.color = Color(1, 0.5, 0, 1)
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.0
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 0.8, 0.3, 1), Color(1, 0.1, 0, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 1.0)

## 冰锥拖尾粒子
func spawn_ice_trail(parent: Node2D, pos: Vector2) -> CPUParticles2D:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 10
	p.lifetime = 0.5
	p.one_shot = false
	p.explosiveness = 0.0
	p.texture = _circle_texture
	p.direction = Vector2(0, -1)
	p.spread = 40.0
	p.initial_velocity_min = 15.0
	p.initial_velocity_max = 40.0
	p.gravity = Vector2(0, -20)
	p.damping_min = 4.0
	p.damping_max = 4.0
	p.color = Color(0.5, 0.8, 1, 1)
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.5
	p.scale_amount_curve = _create_fade_curve(0.8, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.7, 0.9, 1, 1), Color(0.3, 0.6, 1, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	return p

## 冰锥命中碎冰
func spawn_ice_explosion(parent: Node2D, pos: Vector2) -> void:
	var p = _create_burst(pos, 20, 0.5)
	p.texture = _circle_texture
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 150.0
	p.gravity = Vector2(0, 120)
	p.damping_min = 3.0
	p.damping_max = 3.0
	p.color = Color(0.6, 0.9, 1, 1)
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.8
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.8, 1, 1, 1), Color(0.2, 0.5, 1, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 1.0)

# ========== AOE 范围特效 ==========

## 毒雾扩散粒子
func spawn_poison_cloud(parent: Node2D, pos: Vector2, radius: float) -> void:
	var p = _create_burst(pos, 40, 2.0)
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius * 0.5
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 40.0
	p.gravity = Vector2(0, -15)
	p.damping_min = 1.0
	p.damping_max = 1.0
	p.color = Color(0.3, 0.8, 0.2, 1)
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.5
	p.scale_amount_curve = _create_fade_curve(0.3, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.4, 0.9, 0.3, 0.6), Color(0.2, 0.5, 0.1, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 3.0)

## 治疗光点粒子
func spawn_heal_aura(parent: Node2D, pos: Vector2, radius: float) -> void:
	var p = _create_burst(pos, 30, 1.5)
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius * 0.4
	p.direction = Vector2(0, -1)
	p.spread = 30.0
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 80.0
	p.gravity = Vector2(0, -60)
	p.damping_min = 2.0
	p.damping_max = 2.0
	p.color = Color(0.3, 1, 0.4, 1)
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.7
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.5, 1, 0.5, 0.8), Color(0.2, 0.8, 0.3, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 2.0)

## 撞击冲击波 — 小型圆形粒子爆发
func spawn_ram_impact(parent: Node2D, pos: Vector2, color: Color = Color(1, 0.8, 0.3, 1)) -> void:
	var p = _create_burst(pos, 12, 0.3)
	p.texture = _circle_texture
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 150.0
	p.gravity = Vector2(0, 0)
	p.damping_min = 4.0
	p.damping_max = 4.0
	p.color = color
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.5
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(color, Color(color.r, color.g, color.b, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 0.5)

## 护盾光环粒子
func spawn_shield_aura(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 20
	p.lifetime = 1.0
	p.one_shot = false
	p.explosiveness = 0.3
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	p.emission_ring_radius = 35.0
	p.emission_ring_inner_radius = 30.0
	p.direction = Vector2(0, -1)
	p.spread = 30.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 15.0
	p.gravity = Vector2(0, -20)
	p.damping_min = 3.0
	p.damping_max = 3.0
	p.color = Color(0.3, 0.6, 1, 1)
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.4
	p.scale_amount_curve = _create_oscillate_curve()
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.5, 0.8, 1, 0.6), Color(0.2, 0.4, 1, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

# ========== 连锁/持续特效 ==========

## 闪电击中粒子
func spawn_lightning_impact(parent: Node2D, pos: Vector2) -> void:
	var p = _create_burst(pos, 15, 0.3)
	p.texture = _circle_texture
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 100.0
	p.initial_velocity_max = 250.0
	p.gravity = Vector2(0, 0)
	p.damping_min = 5.0
	p.damping_max = 5.0
	p.color = Color(1, 1, 0.5, 1)
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.5
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 1, 0.8, 1), Color(1, 0.8, 0.2, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 0.5)

## 荆棘环绕粒子
func spawn_thorns_aura(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 15
	p.lifetime = 1.2
	p.one_shot = false
	p.explosiveness = 0.2
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	p.emission_ring_radius = 30.0
	p.emission_ring_inner_radius = 25.0
	p.direction = Vector2(0, -1)
	p.spread = 60.0
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 25.0
	p.gravity = Vector2(0, -10)
	p.damping_min = 2.0
	p.damping_max = 2.0
	p.color = Color(0.6, 0.4, 0.1, 1)
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.6
	p.scale_amount_curve = _create_fade_curve(1.0, 0.2)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.7, 0.5, 0.2, 0.7), Color(0.4, 0.2, 0.05, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

## 加速残影粒子
func spawn_speed_aura(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 12
	p.lifetime = 0.6
	p.one_shot = false
	p.explosiveness = 0.1
	p.texture = _circle_texture
	p.direction = Vector2(0, 1)
	p.spread = 40.0
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 80.0
	p.gravity = Vector2(0, 0)
	p.damping_min = 4.0
	p.damping_max = 4.0
	p.color = Color(1, 1, 1, 1)
	p.scale_amount_min = 0.15
	p.scale_amount_max = 0.35
	p.scale_amount_curve = _create_fade_curve(0.8, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 1, 1, 0.5), Color(0.8, 0.8, 1, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

# ========== 合成技能特效 ==========

## 毒焰 = 毒雾 + 火球（紫绿色毒火）
func spawn_toxic_inferno(parent: Node2D, pos: Vector2, radius: float) -> void:
	# 毒气底色
	var p1 = _create_burst(pos, 30, 2.5)
	p1.texture = _circle_texture
	p1.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p1.emission_sphere_radius = radius * 0.5
	p1.direction = Vector2(0, -1)
	p1.spread = 180.0
	p1.initial_velocity_min = 15.0
	p1.initial_velocity_max = 50.0
	p1.gravity = Vector2(0, -20)
	p1.color = Color(0.5, 0.8, 0.2, 1)
	p1.scale_amount_min = 0.8
	p1.scale_amount_max = 1.5
	p1.scale_amount_curve = _create_fade_curve(0.5, 0.0)
	var grad1 = GradientTexture1D.new()
	grad1.gradient = _create_gradient(Color(0.6, 0.9, 0.3, 0.7), Color(0.3, 0.4, 0.1, 0))
	p1.color_ramp = grad1
	parent.add_child(p1)
	_auto_free(p1, 3.5)

	# 火花叠加
	var p2 = _create_burst(pos, 20, 1.0)
	p2.texture = _circle_texture
	p2.direction = Vector2(0, -1)
	p2.spread = 160.0
	p2.initial_velocity_min = 40.0
	p2.initial_velocity_max = 120.0
	p2.gravity = Vector2(0, 60)
	p2.color = Color(1, 0.5, 0, 1)
	p2.scale_amount_min = 0.3
	p2.scale_amount_max = 0.7
	p2.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var grad2 = GradientTexture1D.new()
	grad2.gradient = _create_gradient(Color(1, 0.7, 0.2, 1), Color(0.8, 0.2, 0, 0))
	p2.color_ramp = grad2
	parent.add_child(p2)
	_auto_free(p2, 1.5)

## 冰风暴 = 闪电 + 冰锥（冰蓝电弧）
func spawn_frozen_storm(parent: Node2D, pos: Vector2, radius: float) -> void:
	# 冰晶
	var p1 = _create_burst(pos, 35, 1.5)
	p1.texture = _circle_texture
	p1.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p1.emission_sphere_radius = radius * 0.4
	p1.direction = Vector2(0, -1)
	p1.spread = 180.0
	p1.initial_velocity_min = 30.0
	p1.initial_velocity_max = 100.0
	p1.gravity = Vector2(0, 80)
	p1.color = Color(0.5, 0.8, 1, 1)
	p1.scale_amount_min = 0.3
	p1.scale_amount_max = 0.8
	p1.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var grad1 = GradientTexture1D.new()
	grad1.gradient = _create_gradient(Color(0.7, 0.9, 1, 0.9), Color(0.2, 0.4, 0.8, 0))
	p1.color_ramp = grad1
	parent.add_child(p1)
	_auto_free(p1, 2.0)

	# 电火花
	var p2 = _create_burst(pos, 20, 0.4)
	p2.texture = _circle_texture
	p2.direction = Vector2(0, -1)
	p2.spread = 180.0
	p2.initial_velocity_min = 100.0
	p2.initial_velocity_max = 300.0
	p2.gravity = Vector2(0, 0)
	p2.damping_min = 6.0
	p2.damping_max = 6.0
	p2.color = Color(1, 1, 0.6, 1)
	p2.scale_amount_min = 0.15
	p2.scale_amount_max = 0.4
	p2.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var grad2 = GradientTexture1D.new()
	grad2.gradient = _create_gradient(Color(1, 1, 0.8, 1), Color(0.5, 0.5, 1, 0))
	p2.color_ramp = grad2
	parent.add_child(p2)
	_auto_free(p2, 0.6)

## 狂暴 = 红色怒气爆发
func spawn_berserker(parent: Node2D, pos: Vector2) -> void:
	var p = _create_burst(pos, 30, 1.5)
	p.texture = _circle_texture
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 150.0
	p.gravity = Vector2(0, -30)
	p.color = Color(0.9, 0.1, 0.1, 1)
	p.scale_amount_min = 0.4
	p.scale_amount_max = 0.9
	p.scale_amount_curve = _create_fade_curve(1.0, 0.2)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 0.3, 0.1, 0.8), Color(0.5, 0, 0, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 2.0)

## 复仇 = 暗红护盾
func spawn_retribution(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 20
	p.lifetime = 1.0
	p.one_shot = false
	p.explosiveness = 0.3
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	p.emission_ring_radius = 35.0
	p.emission_ring_inner_radius = 30.0
	p.direction = Vector2(0, -1)
	p.spread = 30.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 15.0
	p.gravity = Vector2(0, -20)
	p.color = Color(0.8, 0.1, 0.1, 1)
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.4
	p.scale_amount_curve = _create_oscillate_curve()
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 0.2, 0.1, 0.6), Color(0.4, 0, 0, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

## 蒸汽爆炸 = 灰白蒸汽云
func spawn_steam_blast(parent: Node2D, pos: Vector2, radius: float) -> void:
	var p = _create_burst(pos, 35, 1.2)
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius * 0.4
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 120.0
	p.gravity = Vector2(0, -50)
	p.color = Color(0.8, 0.8, 0.8, 1)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	p.scale_amount_curve = _create_fade_curve(0.5, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.9, 0.9, 0.9, 0.7), Color(0.5, 0.5, 0.5, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 2.0)

## 再生 = 持续绿色光点
func spawn_regeneration(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 8
	p.lifetime = 1.5
	p.one_shot = false
	p.explosiveness = 0.1
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 25.0
	p.direction = Vector2(0, -1)
	p.spread = 20.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 50.0
	p.gravity = Vector2(0, -40)
	p.color = Color(0.2, 1, 0.3, 1)
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.5
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.4, 1, 0.5, 0.6), Color(0.1, 0.6, 0.2, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

## 超载 = 电弧环绕
func spawn_overcharge(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 15
	p.lifetime = 0.5
	p.one_shot = false
	p.explosiveness = 0.4
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	p.emission_ring_radius = 30.0
	p.emission_ring_inner_radius = 20.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 150.0
	p.gravity = Vector2(0, 0)
	p.damping_min = 5.0
	p.damping_max = 5.0
	p.color = Color(1, 1, 0.4, 1)
	p.scale_amount_min = 0.15
	p.scale_amount_max = 0.35
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 1, 0.6, 0.8), Color(0.5, 0.5, 1, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

## 神圣保护 = 金色光盾
func spawn_divine_protection(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 25
	p.lifetime = 0.8
	p.one_shot = false
	p.explosiveness = 0.3
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	p.emission_ring_radius = 40.0
	p.emission_ring_inner_radius = 35.0
	p.direction = Vector2(0, -1)
	p.spread = 30.0
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 30.0
	p.gravity = Vector2(0, -30)
	p.color = Color(1, 0.9, 0.3, 1)
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.5
	p.scale_amount_curve = _create_oscillate_curve()
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 1, 0.5, 0.7), Color(1, 0.7, 0.1, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

## 地狱冲刺 = 火焰轨迹
func spawn_inferno_dash(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 20
	p.lifetime = 0.8
	p.one_shot = false
	p.explosiveness = 0.2
	p.texture = _circle_texture
	p.direction = Vector2(0, 1)
	p.spread = 50.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 100.0
	p.gravity = Vector2(0, -30)
	p.color = Color(1, 0.4, 0, 1)
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.7
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(1, 0.6, 0.1, 0.8), Color(0.8, 0.1, 0, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

## 冰霜护甲 = 冰蓝护甲光环
func spawn_frost_armor(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 18
	p.lifetime = 1.0
	p.one_shot = false
	p.explosiveness = 0.3
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	p.emission_ring_radius = 38.0
	p.emission_ring_inner_radius = 33.0
	p.direction = Vector2(0, -1)
	p.spread = 40.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 20.0
	p.gravity = Vector2(0, -15)
	p.color = Color(0.4, 0.7, 1, 1)
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.4
	p.scale_amount_curve = _create_oscillate_curve()
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.6, 0.8, 1, 0.5), Color(0.2, 0.4, 0.8, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

## 瘟疫 = 暗绿毒爆
func spawn_plague(parent: Node2D, pos: Vector2) -> void:
	var p = _create_burst(pos, 25, 1.5)
	p.texture = _circle_texture
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 180.0
	p.gravity = Vector2(0, 40)
	p.damping_min = 2.0
	p.damping_max = 2.0
	p.color = Color(0.2, 0.7, 0.1, 1)
	p.scale_amount_min = 0.4
	p.scale_amount_max = 0.9
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.3, 0.9, 0.2, 0.8), Color(0.1, 0.3, 0.05, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, 2.0)

## 刀舞 = 银色刀光
func spawn_blade_dance(parent: Node2D, pos: Vector2, duration: float) -> void:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = 15
	p.lifetime = 0.6
	p.one_shot = false
	p.explosiveness = 0.3
	p.texture = _circle_texture
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	p.emission_ring_radius = 30.0
	p.emission_ring_inner_radius = 20.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 100.0
	p.gravity = Vector2(0, 0)
	p.damping_min = 3.0
	p.damping_max = 3.0
	p.color = Color(0.8, 0.8, 0.9, 1)
	p.scale_amount_min = 0.15
	p.scale_amount_max = 0.35
	p.scale_amount_curve = _create_fade_curve(1.0, 0.0)
	var gradient = GradientTexture1D.new()
	gradient.gradient = _create_gradient(Color(0.9, 0.9, 1, 0.7), Color(0.5, 0.5, 0.6, 0))
	p.color_ramp = gradient
	parent.add_child(p)
	_auto_free(p, duration)

# ========== 视觉增强功能 ==========

## 闪电锯齿效果 — 多段折线模拟真实电弧
func spawn_lightning_zigzag(parent: Node2D, from: Vector2, to: Vector2) -> void:
	var line = Line2D.new()
	line.width = 3.0
	line.default_color = Color(1, 1, 0.6, 1)

	# 生成锯齿形路径
	var segments = 8
	var offset_strength = 20.0
	var direction = to - from

	for i in range(segments + 1):
		var t = float(i) / float(segments)
		var point = from + direction * t
		# 除了起点和终点，都加随机偏移
		if i > 0 and i < segments:
			var perp = direction.normalized().orthogonal()
			var offset = perp * randf_range(-offset_strength, offset_strength)
			point += offset
		line.add_point(point)

	# 外发光层（更宽、更透明）
	var glow = Line2D.new()
	glow.width = 8.0
	glow.default_color = Color(0.8, 0.8, 1, 0.3)
	for i in range(line.get_point_count()):
		glow.add_point(line.get_point_position(i))

	parent.add_child(glow)
	parent.add_child(line)

	# 快速闪烁消失
	var tween = parent.create_tween().set_parallel(true)
	tween.tween_property(line, "modulate:a", 0.0, 0.25)
	tween.tween_property(glow, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(func():
		if is_instance_valid(line): line.queue_free()
		if is_instance_valid(glow): glow.queue_free()
	)

## 屏幕震动 — 增加打击感（使用 offset 避免与玩家移动冲突）
func shake_screen(intensity: float = 5.0, duration: float = 0.15) -> void:
	var camera = get_viewport().get_camera_2d()
	if camera == null:
		return

	# 使用 offset 而不是 global_position，不影响摄像机跟随
	var tween = camera.create_tween()
	var shakes = 4
	var interval = duration / shakes

	for i in range(shakes):
		var shake_offset = Vector2(
			randf_range(-intensity, intensity),
			randf_range(-intensity, intensity)
		)
		tween.tween_property(camera, "offset", shake_offset, interval)

	# 最终恢复 offset 为零
	tween.tween_property(camera, "offset", Vector2.ZERO, interval)

## 伤害数字飘字 — 从目标位置向上飘散消失
func spawn_damage_number(parent: Node2D, pos: Vector2, damage: int, color: Color = Color.WHITE) -> void:
	var label = Label.new()
	label.text = str(damage)
	label.position = pos + Vector2(randf_range(-15, 15), -20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.z_index = 100

	# 设置字体样式
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)

	parent.add_child(label)

	# 向上飘散 + 渐隐动画
	var start_pos = label.position
	var tween = label.create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", start_pos.y - 40, 0.8).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tween.chain().tween_callback(label.queue_free)

## 治疗数字（绿色+号）
func spawn_heal_number(parent: Node2D, pos: Vector2, amount: int) -> void:
	spawn_damage_number(parent, pos, amount, Color(0.3, 1, 0.4))

## 命中闪光效果 — 短暂白屏闪光
func spawn_hit_flash(parent: Node2D, pos: Vector2, color: Color = Color.WHITE, radius: float = 30.0) -> void:
	# 创建一个快速闪烁的圆形
	var flash = ColorRect.new()
	flash.color = Color(color.r, color.g, color.b, 0.6)
	flash.size = Vector2(radius * 2, radius * 2)
	flash.position = pos - Vector2(radius, radius)
	flash.z_index = 50
	parent.add_child(flash)

	# 极快闪烁消失
	var tween = flash.create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 0.15)
	tween.tween_callback(flash.queue_free)

	# 同时产生向外扩散的圆环
	var ring = Line2D.new()
	ring.width = 3.0
	ring.default_color = Color(color.r, color.g, color.b, 0.8)
	ring.z_index = 49
	# 画一个圆环
	var points = 16
	for i in range(points + 1):
		var angle = float(i) / float(points) * TAU
		ring.add_point(pos + Vector2(cos(angle), sin(angle)) * radius * 0.5)
	parent.add_child(ring)

	# 圆环扩散 + 淡出
	var tween2 = ring.create_tween().set_parallel(true)
	tween2.tween_property(ring, "width", 0.5, 0.2)
	tween2.tween_property(ring, "modulate:a", 0.0, 0.2)
	tween2.chain().tween_callback(ring.queue_free)

# ========== 内部工具函数 ==========

## 创建单次爆发粒子
func _create_burst(pos: Vector2, count: int, life: float) -> CPUParticles2D:
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.amount = count
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 0.9
	return p

## 自动释放粒子节点
func _auto_free(particle: CPUParticles2D, delay: float) -> void:
	var timer = get_tree().create_timer(delay + 0.5)
	timer.timeout.connect(func():
		if is_instance_valid(particle):
			particle.queue_free()
	)

## 创建圆形纹理（程序化生成，无需外部资源）
func _create_circle_texture(size: int) -> ImageTexture:
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center = Vector2(size / 2.0, size / 2.0)
	var radius = size / 2.0

	for x in range(size):
		for y in range(size):
			var dist = Vector2(x, y).distance_to(center)
			if dist <= radius:
				# 平滑渐变：中心不透明，边缘透明
				var alpha = 1.0 - (dist / radius)
				alpha = alpha * alpha  # 二次方让中心更亮
				image.set_pixel(x, y, Color(1, 1, 1, alpha))
			else:
				image.set_pixel(x, y, Color(1, 1, 1, 0))

	var texture = ImageTexture.create_from_image(image)
	return texture

## 创建渐变（从起始色到结束色）
func _create_gradient(start_color: Color, end_color: Color) -> Gradient:
	var gradient = Gradient.new()
	gradient.colors = [start_color, end_color]
	gradient.offsets = [0.0, 1.0]
	return gradient

## 创建衰减曲线（从 start_scale 到 end_scale）
func _create_fade_curve(start_scale: float, end_scale: float) -> Curve:
	var curve = Curve.new()
	curve.add_point(Vector2(0, start_scale))
	curve.add_point(Vector2(1, end_scale))
	return curve

## 创建脉动曲线（先大后小再大）
func _create_oscillate_curve() -> Curve:
	var curve = Curve.new()
	curve.add_point(Vector2(0, 0.8))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(0.6, 0.6))
	curve.add_point(Vector2(1.0, 0.8))
	return curve
