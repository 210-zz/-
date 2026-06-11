class_name BugData
extends Resource
## 虫子数据定义 — 每种虫子一个 .tres 资源文件

# --- 基础属性 ---
@export var bug_name: String = "虫子"
@export var max_health: int = 50          # 提高血量
@export var move_speed: float = 200.0     # 提高速度

# --- 战斗属性（撞击攻击）---
@export var ram_damage: int = 8           # 撞击基础伤害
@export var ram_cooldown: float = 0.8     # 撞击冷却时间
@export var ram_knockback: float = 50.0   # 撞击击退距离

# --- 跟随行为 ---
@export var follow_distance: float = 30.0
@export var follow_speed: float = 200.0   # 提高跟随速度

# --- 特殊能力 ---
@export var ability_type: AbilityType = AbilityType.NONE
@export var ability_value: float = 0.0
@export var ability_duration: float = 0.0

# 能力类型枚举
enum AbilityType {
    NONE,
    POISON,
    EXPLODE,
    HEAL,
    STUN,
    SLOW,
    TAUNT,
}
