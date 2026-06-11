extends Area2D
## 敌人 — 支持状态效果，死亡掉落经验（参考咒语旅团平衡）

# --- 敌人类型枚举 ---
enum EnemyType {
	NORMAL,   # 普通敌人
	RANGED,   # 远程敌人
	TANK,     # 坦克敌人
	FAST      # 快速敌人
}

@export var enemy_type: EnemyType = EnemyType.NORMAL
@export var speed: float = 60.0           # 降低移速
@export var health: int = 15              # 降低血量
@export var contact_damage: int = 10      # 降低接触伤害
@export var experience_drop: int = 15     # 提高经验掉落

var player_node: Node2D = null
var experience_orb_scene: PackedScene = preload("res://scenes/ExperienceOrb.tscn")
var _is_dead: bool = false  # 防止重复死亡

# --- 远程敌人参数 ---
var projectile_scene: PackedScene = preload("res://scenes/EnemyProjectile.tscn")
var ranged_distance: float = 200.0        # 远程保持距离
var shoot_cooldown: float = 2.0           # 射击间隔
var shoot_timer: float = 0.0

# --- 状态效果 ---
var is_poisoned: bool = false
var poison_damage_per_second: float = 0.0
var poison_duration: float = 0.0
var poison_timer: float = 0.0
var poison_tick_timer: float = 0.0

var is_stunned: bool = false
var stun_duration: float = 0.0
var stun_timer: float = 0.0

var is_slowed: bool = false
var slow_factor: float = 1.0
var slow_duration: float = 0.0
var slow_timer: float = 0.0

func _ready() -> void:
    add_to_group("enemy")
    body_entered.connect(_on_body_entered)
    player_node = get_tree().get_first_node_in_group("player")
    if player_node == null:
        call_deferred("_find_player")

    # 根据敌人类型调整属性
    _apply_type_modifiers()

## 根据敌人类型调整属性
func _apply_type_modifiers() -> void:
    match enemy_type:
        EnemyType.RANGED:
            # 远程敌人：普通属性，不接触伤害
            contact_damage = 5
            experience_drop = 20
            modulate = Color(0.2, 0.6, 1.0)  # 蓝色
        EnemyType.TANK:
            # 坦克：速度减半，血量翻倍
            speed *= 0.5
            health *= 2
            experience_drop = 25
            modulate = Color(0.4, 0.4, 0.4)  # 灰色
        EnemyType.FAST:
            # 快速：速度翻倍，血量减半
            speed *= 2.0
            health = maxi(1, health / 2)
            experience_drop = 10
            modulate = Color(1.0, 0.8, 0.0)  # 黄色

func _find_player() -> void:
    player_node = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
    _update_status_effects(delta)

    if is_stunned:
        return

    if player_node == null:
        return

    var actual_speed = speed * slow_factor
    var dir := global_position.direction_to(player_node.global_position)
    var dist := global_position.distance_to(player_node.global_position)

    match enemy_type:
        EnemyType.RANGED:
            _ranged_behavior(delta, dir, dist, actual_speed)
        _:
            # 普通、坦克、快速都直接追击
            global_position += dir * actual_speed * delta

## 远程敌人行为：保持距离 + 发射投射物
func _ranged_behavior(delta: float, dir: Vector2, dist: float, actual_speed: float) -> void:
    # 射击冷却
    shoot_timer -= delta

    # 保持距离
    var tolerance = 20.0
    if dist > ranged_distance + tolerance:
        # 太远，靠近
        global_position += dir * actual_speed * delta
    elif dist < ranged_distance - tolerance:
        # 太近，后退
        global_position -= dir * actual_speed * delta

    # 发射投射物
    if shoot_timer <= 0 and dist <= ranged_distance + 50:
        _shoot_projectile(dir)
        shoot_timer = shoot_cooldown

## 发射投射物
func _shoot_projectile(dir: Vector2) -> void:
    if projectile_scene == null:
        return
    var proj = projectile_scene.instantiate()
    proj.global_position = global_position
    proj.direction = dir
    get_tree().current_scene.add_child(proj)
    # 远程射击音效
    var audio = get_node_or_null("/root/AudioManager")
    if audio:
        audio.play_sfx_at("skill_ice", global_position, -3.0, 1.5)

func _update_status_effects(delta: float) -> void:
    if is_poisoned:
        poison_timer -= delta
        # 每秒造成毒伤
        poison_tick_timer += delta
        if poison_tick_timer >= 1.0:
            poison_tick_timer -= 1.0
            take_damage(int(poison_damage_per_second))
        if poison_timer <= 0:
            is_poisoned = false
            poison_tick_timer = 0.0
            modulate = Color.WHITE

    if is_stunned:
        stun_timer -= delta
        if stun_timer <= 0:
            is_stunned = false
            modulate = Color.WHITE

    if is_slowed:
        slow_timer -= delta
        if slow_timer <= 0:
            is_slowed = false
            slow_factor = 1.0
            modulate = Color.WHITE

func apply_poison(damage_per_second: float, duration: float) -> void:
    is_poisoned = true
    poison_damage_per_second = damage_per_second
    poison_duration = duration
    poison_timer = duration
    modulate = Color.GREEN

func apply_stun(duration: float) -> void:
    is_stunned = true
    stun_duration = duration
    stun_timer = duration
    modulate = Color.YELLOW

func apply_slow(factor: float, duration: float) -> void:
    is_slowed = true
    slow_factor = 1.0 - factor
    slow_duration = duration
    slow_timer = duration
    modulate = Color.CYAN

func take_damage(amount: int) -> void:
    if _is_dead:
        return
    health -= amount
    # 受击音效
    var audio = get_node_or_null("/root/AudioManager")
    if audio:
        audio.play_sfx_at("enemy_hit", global_position, 0.0, randf_range(0.9, 1.1))
    if not is_poisoned and not is_stunned and not is_slowed:
        modulate = Color.RED
        await get_tree().create_timer(0.1).timeout
        if is_instance_valid(self) and not _is_dead:
            modulate = Color.WHITE

    if health <= 0:
        _die()

func _die() -> void:
    if _is_dead:
        return
    _is_dead = true
    # 死亡音效
    var audio = get_node_or_null("/root/AudioManager")
    if audio:
        audio.play_sfx_at("enemy_die", global_position, 0.0, randf_range(0.8, 1.2))
    Game.add_score(1)
    Game.set_kill_count(Game.kill_count + 1)
    _drop_experience()

    var tween := create_tween()
    tween.tween_property(self, "scale", Vector2.ZERO, 0.2)
    tween.tween_callback(queue_free)

func _drop_experience() -> void:
    var orb = experience_orb_scene.instantiate()
    orb.global_position = global_position
    orb.set_experience(experience_drop)
    # 延迟添加到场景树，避免物理查询期间修改状态
    call_deferred("_add_orb_to_scene", orb)

func _add_orb_to_scene(orb: Node) -> void:
    if is_instance_valid(get_tree().current_scene):
        get_tree().current_scene.add_child(orb)

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player"):
        Game.take_damage(contact_damage)
        # 玩家受伤音效
        var audio = get_node_or_null("/root/AudioManager")
        if audio:
            audio.play_sfx("player_hit", 0.0, randf_range(0.9, 1.1))
        _die()
