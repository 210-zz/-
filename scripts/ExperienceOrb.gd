extends Area2D
## 经验球 — 敌人死亡掉落，虫后拾取获得经验

@export var experience_value: int = 10  # 经验值
@export var magnet_range: float = 150.0  # 吸附范围
@export var move_speed: float = 300.0  # 移动速度

var player_node: Node2D = null
var is_magnet: bool = false  # 是否正在吸附
var _collected: bool = false  # 防止重复收集和崩溃

func _ready() -> void:
    # 随机颜色（根据经验值）
    if experience_value >= 50:
        modulate = Color.GOLD  # 大经验球
    elif experience_value >= 20:
        modulate = Color.YELLOW  # 中经验球
    else:
        modulate = Color.WHITE  # 小经验球

    # 随机大小
    var scale_factor = clamp(experience_value / 10.0, 0.5, 2.0)
    scale = Vector2(scale_factor, scale_factor)

    # 10秒后自动消失
    var timer = get_tree().create_timer(10.0)
    timer.timeout.connect(queue_free, CONNECT_ONE_SHOT)

func _physics_process(delta: float) -> void:
    if _collected:
        return

    # 查找虫后
    if player_node == null or not is_instance_valid(player_node):
        player_node = get_tree().get_first_node_in_group("player")
        if player_node == null:
            return

    var dist = global_position.distance_to(player_node.global_position)

    # 在吸附范围内，开始吸附
    if dist < magnet_range:
        is_magnet = true

    # 吸附移动
    if is_magnet:
        var dir = global_position.direction_to(player_node.global_position)
        global_position += dir * move_speed * delta

        # 到达虫后位置，获得经验
        if dist < 10.0:
            _collect()

## 收集经验球
func _collect() -> void:
    if _collected:
        return
    _collected = true
    if player_node and is_instance_valid(player_node) and player_node.has_method("add_experience"):
        player_node.add_experience(experience_value)
    queue_free()

## 设置经验值
func set_experience(value: int) -> void:
    experience_value = value
