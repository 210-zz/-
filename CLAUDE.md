# 蜂巢意志 (SwarmQueen) — 项目配置

Roguelike + 虫群召唤游戏。玩家扮演虫后，指挥虫群从弱小成长为遮天蔽日的虫群之王。

## Technology Stack

- **Engine**: Godot 4.6
- **Language**: GDScript
- **Version Control**: Git with trunk-based development
- **Project Path**: `D:\xiangmu\蜂巢意志 (SwarmQueen)\`

## 技术偏好

- **Rendering**: 2D（Pixel Art 风格）
- **Target Platform**: PC
- **Input**: 键盘鼠标（WASD 移动）

## 协作规则

**用户驱动协作，非自主执行。**
每个任务遵循: **问题 → 选项 → 决定 → 草稿 → 审批**

- 代理在使用 Write/Edit 工具前必须询问 "我可以写入 [filepath] 吗？"
- 代理必须在请求审批前展示草稿或摘要
- 多文件变更需要明确审批
- 没有用户指令不提交

## 编码标准

- 所有公共 API 需要注释
- 游戏数值必须数据驱动（外部配置），不硬编码
- 优先依赖注入而非单例
- 提交信息使用 Conventional Commits 格式

## Autoload 顺序

Game → SwarmManager → SkillSlotManager → VFXManager → AudioManager

## 碰撞层

- BugFollower: layer2 / mask3
- Enemy: layer3 / mask1
- Player: layer1 + mask3

## 项目结构

```
D:\xiangmu\蜂巢意志 (SwarmQueen)\
├── CLAUDE.md                 # 本文件
├── project.godot             # Godot 项目文件
├── data/
│   ├── bugs/                 # 虫子数据 (.tres)
│   ├── skills/               # 技能数据 (.tres)
│   └── recipes/              # 合成配方 (.tres)
├── scenes/                   # 场景文件 (.tscn)
├── scripts/                  # GDScript 脚本
├── design/
│   ├── gdd/                  # 游戏设计文档
│   └── registry/             # 实体注册表
└── production/
    ├── session-state/        # 会话状态
    └── session-logs/         # 会话日志
```

## 设计文档

- 核心设计: `design/gdd/swarm-queen-core.md`
- 实体注册: `design/registry/entities.yaml`

## 当前状态

详见 `production/session-state/active.md`

## 参考游戏

- 咒语旅团（技能系统）
- 吸血鬼幸存者（成长曲线）
- Pikmin（虫群指挥）
