class_name SkillOrb
extends Resource
## 技能 Orb 数据 — 定义基础技能，支持升级系统

@export var skill_name: String = "技能"
@export var icon: Texture2D
@export var color: Color = Color.WHITE
@export var rarity: Rarity = Rarity.COMMON
@export var base_effect: String = ""        # 基础效果描述
@export var drop_rate: float = 0.15         # 掉落率

# --- 技能升级系统 ---
@export var max_level: int = 3              # 最高等级
var current_level: int = 1                  # 当前等级

# 每级强化倍率（伤害/范围/持续时间等）
var level_multipliers: Array[float] = [1.0, 1.3, 1.6, 2.0]

# 满级额外效果描述
@export var max_level_bonus: String = ""

# 稀有度枚举
enum Rarity {
    COMMON,      # 普通（火球、冰锥）
    UNCOMMON,    # 稀有（闪电、毒雾、治疗脉冲）
    RARE         # 史诗（护盾、加速、荆棘）
}

## 获取当前等级的倍率
func get_level_multiplier() -> float:
    if current_level <= level_multipliers.size():
        return level_multipliers[current_level - 1]
    return level_multipliers[level_multipliers.size() - 1]

## 升级技能
func level_up() -> bool:
    if current_level < max_level:
        current_level += 1
        print("[技能] ", skill_name, " 升级到 ", current_level, " 级")
        return true
    return false

## 是否满级
func is_max_level() -> bool:
    return current_level >= max_level

## 获取等级显示文本
func get_level_text() -> String:
    if is_max_level():
        return "MAX"
    return "Lv." + str(current_level)

## 获取效果描述（含等级加成）
func get_effect_description() -> String:
    var multiplier = get_level_multiplier()
    var base = base_effect
    if multiplier > 1.0:
        base += " (+" + str(int((multiplier - 1.0) * 100)) + "%)"
    if is_max_level() and max_level_bonus != "":
        base += "\n满级: " + max_level_bonus
    return base
