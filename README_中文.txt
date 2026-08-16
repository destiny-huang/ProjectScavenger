Project Scavenger Starter
=========================

这是一个给第一次学习 Godot 2D 用的最小可玩项目。
不需要任何图片素材，所有图形都由代码直接绘制。

【运行方法】
1. 打开 Godot 项目管理器。
2. 点击“导入”。
3. 选择本文件夹里的 project.godot。
4. 打开项目。
5. 按 F6/F5 或右上角运行按钮。

【操作】
W/A/S/D：移动
鼠标：瞄准
鼠标左键：射击
R：重置场景

【建议先做的 5 个小实验】

实验 1：让玩家跑得更快
打开 scripts/player.gd
找到：
@export var move_speed: float = 320.0
改成：
@export var move_speed: float = 600.0

实验 2：改成机关枪
player.gd 中：
@export var fire_interval: float = 0.18
改成：
@export var fire_interval: float = 0.05

实验 3：让子弹飞慢一点
scripts/bullet.gd 中：
@export var speed: float = 900.0
改成：
@export var speed: float = 400.0

实验 4：让敌人更耐打
scripts/target.gd 中：
@export var max_hp: int = 3
改成：
@export var max_hp: int = 10

实验 5：修改颜色
搜索 Color(...)，修改其中的 RGBA 数值即可观察不同效果。

【文件用途】
project.godot        项目配置
main.tscn            主场景、靶子位置、UI
player.tscn          玩家场景
bullet.tscn          子弹场景
target.tscn          靶子场景
scripts/main.gd      主场景代码
scripts/player.gd    移动、瞄准、射击
scripts/bullet.gd    子弹飞行、伤害
scripts/target.gd    靶子生命值

先不要急着理解每一行。第一轮的目标只有：
“能导入 → 能运行 → 能修改一个数值 → 看见游戏发生变化”。
