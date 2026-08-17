extends CanvasLayer


const LOW_HEALTH_SHADER := preload(
	"res://shaders/low_health_effect.gdshader"
)


@onready var health_bar: ProgressBar = $HealthBar
@onready var health_label: Label = $HealthLabel
@onready var low_health_effect: ColorRect = $LowHealthEffect
@onready var death_overlay: ColorRect = $DeathOverlay

@onready var weapon_label: Label = $WeaponLabel
@onready var ammo_label: Label = $AmmoLabel

var player

var health_ratio: float = 1.0

# 呼吸动画计时器
var pulse_time: float = 0.0

# 低生命值 Shader 材质
var effect_material: ShaderMaterial


func _ready() -> void:
	player = get_parent().get_node("Player")

	# 监听生命值变化
	player.health_changed.connect(_on_health_changed)

	# 监听玩家死亡
	player.player_died.connect(_on_player_died)

	player.weapon_changed.connect(
		_on_weapon_changed
	)

	player.ammo_changed.connect(
		_on_ammo_changed
	)

	# 创建 ShaderMaterial
	effect_material = ShaderMaterial.new()
	effect_material.shader = LOW_HEALTH_SHADER

	low_health_effect.material = effect_material

	# 游戏开始时隐藏死亡界面
	death_overlay.visible = false

	# 主动初始化 HUD
	_on_health_changed(
		player.hp,
		player.max_hp
	)
	
	_on_weapon_changed(
		player.get_weapon_display_name()
	)

	_on_ammo_changed(
		player.current_ammo,
		player.get_magazine_size()
	)


func _process(delta: float) -> void:
	pulse_time += delta

	# 一个完整呼吸周期约 1.5 秒。
	# pulse 会在 0～1 之间平滑变化。
	var pulse := (
		sin(pulse_time * TAU / 1.5) + 1.0
	) * 0.5

	var red_intensity := 0.0
	var dark_intensity := 0.0


	# ------------------------------------------------
	# HP < 20%
	# 强烈红色呼吸 + 整个画面亮度呼吸
	# ------------------------------------------------

	if health_ratio < 0.20:

		red_intensity = lerpf(
			0.55,
			0.95,
			pulse
		)

		dark_intensity = lerpf(
			0.08,
			0.28,
			pulse
		)


	# ------------------------------------------------
	# HP < 50%
	# 只有红色边缘呼吸
	# ------------------------------------------------

	elif health_ratio < 0.50:

		red_intensity = lerpf(
			0.15,
			0.50,
			pulse
		)

		dark_intensity = 0.0


	# ------------------------------------------------
	# HP >= 50%
	# 不显示特效
	# ------------------------------------------------

	else:

		red_intensity = 0.0
		dark_intensity = 0.0


	effect_material.set_shader_parameter(
		"red_intensity",
		red_intensity
	)

	effect_material.set_shader_parameter(
		"dark_intensity",
		dark_intensity
	)


func _on_health_changed(
	current_hp: int,
	maximum_hp: int
) -> void:

	health_bar.max_value = maximum_hp
	health_bar.value = current_hp

	health_label.text = "HP %d / %d" % [
		current_hp,
		maximum_hp
	]

	health_ratio = clampf(
		float(current_hp) / float(maximum_hp),
		0.0,
		1.0
	)


func _on_player_died() -> void:
	death_overlay.visible = true
	
func _on_weapon_changed(
	display_name: String
) -> void:

	weapon_label.text = (
		"武器：" + display_name
	)


func _on_ammo_changed(
	current_ammo: int,
	magazine_size: int
) -> void:

	ammo_label.text = (
		"弹药：%d / %d"
		% [
			current_ammo,
			magazine_size
		]
	)
