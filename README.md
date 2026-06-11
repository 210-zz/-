# 蜂巢意志 (SwarmQueen)

Roguelike + 虫群召唤游戏。玩家扮演虫后，指挥虫群从弱小成长为遮天蔽日的虫群之王。

## 游戏特色

- **虫群召唤**：收集并召唤各种虫子组成你的虫群
- **技能系统**：丰富的技能搭配，参考咒语旅团
- **成长曲线**：从弱小到强大，参考吸血鬼幸存者
- **虫群指挥**：指挥虫群协同作战，参考 Pikmin

## 技术栈

- **引擎**: Godot 4.6
- **语言**: GDScript
- **渲染**: 2D (Pixel Art 风格)
- **平台**: PC
- **操作**: 键盘鼠标 (WASD 移动)

## 项目结构

```
├── CLAUDE.md           # 项目配置
├── project.godot       # Godot 项目文件
├── data/               # 游戏数据
│   ├── bugs/           # 虫子数据
│   ├── skills/         # 技能数据
│   └── recipes/        # 合成配方
├── scenes/             # 场景文件
├── scripts/            # GDScript 脚本
├── design/             # 设计文档
└── production/         # 生产数据
```

## 快速开始

1. 安装 [Godot 4.6](https://godotengine.org/)
2. 打开 `project.godot`
3. 运行游戏

## 参考游戏

- 咒语旅团（技能系统）
- 吸血鬼幸存者（成长曲线）
- Pikmin（虫群指挥）
