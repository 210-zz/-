class_name SkillSelectionUI
extends CanvasLayer
## 技能选择界面 — 升级时弹出，让玩家选择技能（参考咒语旅团）

signal skill_selected(skill: SkillOrb)

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/VBoxContainer/TitleLabel
@onready var skill_container: HBoxContainer = $Panel/VBoxContainer/SkillContainer

var is_open: bool = false
var available_skills: Array[SkillOrb] = []

func _ready() -> void:
    # 设置处理模式，确保暂停时也能响应
    process_mode = Node.PROCESS_MODE_ALWAYS

    # 隐藏界面
    panel.visible = false

    # 加载所有可用技能
    _load_available_skills()

func _load_available_skills() -> void:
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
                available_skills.append(skill)

    print("[技能选择] 加载了 ", available_skills.size(), " 个可用技能")

## 打开技能选择界面
func open(level: int) -> void:
    if is_open:
        return

    is_open = true
    panel.visible = true

    # 暂停游戏
    get_tree().paused = true

    # 更新标题
    title_label.text = "升级！等级 " + str(level) + " - 选择一个技能"

    # 清空之前的选项
    for child in skill_container.get_children():
        child.queue_free()

    # 等待一帧确保子节点被清除
    await get_tree().process_frame

    # 随机选择3个技能
    var selected_skills = _get_random_skills(3)

    # 创建技能选项
    for i in range(selected_skills.size()):
        var skill = selected_skills[i]
        _create_skill_option(skill, i)

    print("[技能选择] 打开界面，显示 ", selected_skills.size(), " 个选项")

## 获取随机技能
func _get_random_skills(count: int) -> Array[SkillOrb]:
    var result: Array[SkillOrb] = []
    var temp_skills = available_skills.duplicate()

    # 随机打乱
    temp_skills.shuffle()

    # 取前count个
    for i in range(min(count, temp_skills.size())):
        result.append(temp_skills[i])

    return result

## 创建技能选项按钮
func _create_skill_option(skill: SkillOrb, index: int) -> void:
    var button = Button.new()
    button.custom_minimum_size = Vector2(150, 200)
    button.process_mode = Node.PROCESS_MODE_ALWAYS  # 确保暂停时能点击

    # 创建垂直布局
    var vbox = VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER

    # 技能名称
    var name_label = Label.new()
    name_label.text = skill.skill_name
    name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    name_label.add_theme_font_size_override("font_size", 18)
    vbox.add_child(name_label)

    # 技能颜色方块（模拟图标）
    var color_rect = ColorRect.new()
    color_rect.color = skill.color
    color_rect.custom_minimum_size = Vector2(60, 60)
    color_rect.position = Vector2(45, 0)
    vbox.add_child(color_rect)

    # 等级显示（带升级进度）
    var level_label = Label.new()
    var player = get_tree().get_first_node_in_group("player")
    if player and player.has_method("_find_active_skill"):
        var existing = player._find_active_skill(skill.skill_name)
        if existing != null:
            if existing.is_max_level():
                level_label.text = "MAX Lv." + str(existing.max_level)
                level_label.modulate = Color.GOLD
            else:
                level_label.text = "Lv." + str(existing.current_level) + " -> Lv." + str(existing.current_level + 1)
                level_label.modulate = Color.YELLOW
        else:
            level_label.text = "新技能"
            level_label.modulate = Color.WHITE
    else:
        level_label.text = skill.get_level_text()
        level_label.modulate = Color.WHITE
    level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    level_label.add_theme_font_size_override("font_size", 14)
    vbox.add_child(level_label)

    # 稀有度
    var rarity_label = Label.new()
    match skill.rarity:
        SkillOrb.Rarity.COMMON:
            rarity_label.text = "普通"
            rarity_label.modulate = Color.WHITE
        SkillOrb.Rarity.UNCOMMON:
            rarity_label.text = "稀有"
            rarity_label.modulate = Color.GREEN
        SkillOrb.Rarity.RARE:
            rarity_label.text = "史诗"
            rarity_label.modulate = Color.PURPLE
    rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    vbox.add_child(rarity_label)

    # 技能效果（含等级加成描述）
    var effect_label = Label.new()
    effect_label.text = skill.get_effect_description()
    effect_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    vbox.add_child(effect_label)

    button.add_child(vbox)

    # 连接点击信号（使用 bind 传递参数）
    button.pressed.connect(_on_skill_button_pressed.bind(skill))

    skill_container.add_child(button)

    print("[技能选择] 创建按钮: ", skill.skill_name)

## 技能按钮被点击
func _on_skill_button_pressed(skill: SkillOrb) -> void:
    print("[技能选择] 点击了: ", skill.skill_name)

    # 关闭界面
    close()

    # 发送信号
    skill_selected.emit(skill)

## 关闭界面
func close() -> void:
    is_open = false
    panel.visible = false

    # 恢复游戏
    get_tree().paused = false

    print("[技能选择] 关闭界面")
