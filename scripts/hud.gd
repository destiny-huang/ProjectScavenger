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

@onready var inventory_bar: HBoxContainer = $InventoryBar

var player

var inventory: InventorySystem

var inventory_slot_panels: Array[ColorRect] = []
var inventory_name_labels: Array[Label] = []
var inventory_amount_labels: Array[Label] = []

var health_ratio: float = 1.0

# 呼吸动画计时器
var pulse_time: float = 0.0

# 低生命值 Shader 材质
var effect_material: ShaderMaterial


func _ready() -> void:
	player = get_parent().get_node("Player")

	inventory = player.inventory

	inventory.inventory_changed.connect(
		_refresh_inventory
	)

	inventory.selection_changed.connect(
		_on_inventory_selection_changed
	)

	_build_inventory_ui()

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
	
	_refresh_inventory()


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

func _build_inventory_ui() -> void:

	for child in inventory_bar.get_children():
		child.queue_free()


	inventory_slot_panels.clear()
	inventory_name_labels.clear()
	inventory_amount_labels.clear()


	for i in range(
		InventorySystem.SLOT_COUNT
	):

		var slot_panel := ColorRect.new()

		slot_panel.custom_minimum_size = Vector2(
			105.0,
			72.0
		)

		slot_panel.color = Color(
			0.10,
			0.12,
			0.16,
			0.92
		)

		slot_panel.mouse_filter = (
			Control.MOUSE_FILTER_IGNORE
		)

		inventory_bar.add_child(
			slot_panel
		)


		# 快捷键编号：1 ~ 8
		var key_label := Label.new()

		key_label.text = str(
			i + 1
		)

		key_label.position = Vector2(
			6.0,
			3.0
		)

		key_label.size = Vector2(
			25.0,
			20.0
		)

		key_label.add_theme_font_size_override(
			"font_size",
			13
		)

		slot_panel.add_child(
			key_label
		)


		# 物品名称
		var name_label := Label.new()

		name_label.position = Vector2(
			5.0,
			23.0
		)

		name_label.size = Vector2(
			95.0,
			38.0
		)

		name_label.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_CENTER
		)

		name_label.vertical_alignment = (
			VERTICAL_ALIGNMENT_CENTER
		)

		name_label.add_theme_font_size_override(
			"font_size",
			12
		)

		slot_panel.add_child(
			name_label
		)


		# 右下角堆叠数量
		var amount_label := Label.new()

		amount_label.position = Vector2(
			63.0,
			50.0
		)

		amount_label.size = Vector2(
			36.0,
			18.0
		)

		amount_label.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_RIGHT
		)

		amount_label.add_theme_font_size_override(
			"font_size",
			13
		)

		slot_panel.add_child(
			amount_label
		)


		inventory_slot_panels.append(
			slot_panel
		)

		inventory_name_labels.append(
			name_label
		)

		inventory_amount_labels.append(
			amount_label
		)

func _refresh_inventory() -> void:

	for i in range(
		InventorySystem.SLOT_COUNT
	):

		var slot: Dictionary = (
			inventory.get_slot(i)
		)

		var item_id: String = str(
			slot["item_id"]
		)

		var amount: int = int(
			slot["amount"]
		)


		# 空格子
		if item_id == "":

			inventory_name_labels[i].text = ""
			inventory_amount_labels[i].text = ""


		# 有物品
		else:

			inventory_name_labels[i].text = (
				inventory.get_item_display_name(
					item_id
				)
			)


			# 只有可以堆叠的弹药显示数量
			if (
				inventory.get_item_type(
					item_id
				) == "ammo"
			):

				inventory_amount_labels[i].text = (
					str(amount)
				)

			else:

				inventory_amount_labels[i].text = ""

	_update_inventory_selection()
	

func _on_inventory_selection_changed(
	_index: int
) -> void:

	_update_inventory_selection()


func _update_inventory_selection() -> void:

	for i in range(
		inventory_slot_panels.size()
	):

		if i == inventory.selected_index:

			inventory_slot_panels[i].color = Color(
				0.22,
				0.48,
				0.72,
				0.96
			)

		else:

			inventory_slot_panels[i].color = Color(
				0.10,
				0.12,
				0.16,
				0.92
			)

func _on_inventory_selection_changed(
	_index: int
) -> void:

	_update_inventory_selection()


func _update_inventory_selection() -> void:

	for i in range(
		inventory_slot_panels.size()
	):

		if i == inventory.selected_index:

			inventory_slot_panels[i].color = Color(
				0.22,
				0.48,
				0.72,
				0.96
			)

		else:

			inventory_slot_panels[i].color = Color(
				0.10,
				0.12,
				0.16,
				0.92
			)
