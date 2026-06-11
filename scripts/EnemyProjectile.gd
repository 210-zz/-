extends Area2D
## 敌方投射物 — 远程敌人发射

@export var speed: float = 200.0
@export var damage: int = 8
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
var _timer: float = 0.0

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    # 旋转朝向
    rotation = direction.angle()

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta

    _timer += delta
    if _timer >= lifetime:
        queue_free()

func _on_body_entered(body: Node) -> void:
    if body.is_in_group("player"):
        Game.take_damage(damage)
        queue_free()
