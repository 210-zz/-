class_name SkillProjectile
extends Area2D
## 技能投射物 — 火球、冰锥等（带粒子拖尾）

@export var damage: int = 20
@export var speed: float = 400.0
@export var lifetime: float = 3.0
@export var slow_factor: float = 0.0
@export var slow_duration: float = 0.0
@export var angle_offset: float = 0.0

var target: Node2D = null
var direction: Vector2 = Vector2.ZERO
var timer: float = 0.0

# 拖尾粒子类型："fire"、"ice"、"none"
var trail_type: String = "none"
var _trail_particles: CPUParticles2D = null

func _ready() -> void:
    # 连接碰撞信号
    area_entered.connect(_on_area_entered)
    body_entered.connect(_on_body_entered)

    # 设置生命周期
    timer = lifetime

    # 根据类型创建拖尾粒子
    _setup_trail()

func _setup_trail() -> void:
    # VFXManager 通过 Autoload 获取
    var vfx = get_node_or_null("/root/VFXManager")
    if vfx == null:
        return

    match trail_type:
        "fire":
            _trail_particles = vfx.spawn_fire_trail(self, Vector2.ZERO)
        "ice":
            _trail_particles = vfx.spawn_ice_trail(self, Vector2.ZERO)

func _physics_process(delta: float) -> void:
    timer -= delta
    if timer <= 0:
        _on_expire()
        return

    # 如果有目标，追踪目标
    if target != null and is_instance_valid(target):
        direction = global_position.direction_to(target.global_position)
        if angle_offset != 0.0:
            direction = direction.rotated(angle_offset)
        rotation = direction.angle()

    # 移动
    global_position += direction * speed * delta

func _on_expire() -> void:
    # 消失时触发命中爆炸粒子
    _spawn_hit_effect()
    queue_free()

func _on_area_entered(area: Area2D) -> void:
    if area.is_in_group("enemy"):
        _hit_target(area)

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("enemy"):
        _hit_target(body)

func _hit_target(hit_node: Node) -> void:
    # 造成伤害
    if hit_node.has_method("take_damage"):
        hit_node.take_damage(damage)

    # 应用减速效果
    if slow_factor > 0 and hit_node.has_method("apply_slow"):
        hit_node.apply_slow(slow_factor, slow_duration)

    # 命中视觉效果
    _spawn_hit_effect()

    # 伤害数字 + 命中闪光
    var vfx = get_node_or_null("/root/VFXManager")
    if vfx:
        var scene = get_tree().current_scene
        # 伤害数字
        var num_color = Color.ORANGE if trail_type == "fire" else Color.CYAN
        vfx.spawn_damage_number(scene, global_position, damage, num_color)
        # 命中闪光
        var flash_color = Color(1, 0.6, 0.2) if trail_type == "fire" else Color(0.5, 0.8, 1)
        vfx.spawn_hit_flash(scene, global_position, flash_color, 20.0)

    queue_free()

## 命中时的爆炸粒子效果
func _spawn_hit_effect() -> void:
    var vfx = get_node_or_null("/root/VFXManager")
    if vfx == null:
        return

    var scene = get_tree().current_scene
    match trail_type:
        "fire":
            vfx.spawn_fire_explosion(scene, global_position)
        "ice":
            vfx.spawn_ice_explosion(scene, global_position)

## 设置目标
func set_target(new_target: Node2D) -> void:
    target = new_target
    if target != null:
        direction = global_position.direction_to(target.global_position)
        rotation = direction.angle()

## 设置方向
func set_direction(new_direction: Vector2) -> void:
    direction = new_direction.normalized()
    rotation = direction.angle()
