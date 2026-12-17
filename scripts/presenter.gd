extends Node3D

const Rules = preload("res://scripts/rules.gd")
var rules = Rules.new()

@onready var walker: CharacterBody3D = $Walker
@onready var rig_eye: Camera3D = $RigEye
@onready var curb_bar: MeshInstance3D = $CurbBar
@onready var look: Node3D = $Walker/Look
@onready var street_art: Node3D = $StreetArt
@onready var feel: Node3D = $Feel
@onready var hud: CanvasLayer = $Hud

# x of the zebra crossing: the walkable gap between blocks nearest the walker's start.
var cross_x := 0.0
var was_open := false
var bump_cooldown := 0.0

func _ready() -> void:
	if not rules.scale_accepted(1.0):
		push_error("City scale must be 1.")
	var widths := rules.block_widths(7)
	var cursor := -6.0
	var gaps: Array[float] = []
	for i in widths.size():
		var width := widths[i]
		var size := Vector3(float(width), 2, 2)
		var body := StaticBody3D.new()
		body.position = Vector3(cursor, 1, 0)
		var shape := CollisionShape3D.new()
		var col := BoxShape3D.new()
		col.size = size
		shape.shape = col
		body.add_child(shape)
		add_child(body)
		# The block's look: KayKit buildings picked by its width.
		street_art.dress_block(width, i, Vector3(cursor, 0, 0))
		var next_cursor := cursor + float(width) + 1.0
		if i < widths.size() - 1:
			# The walker (0.7 wide) only fits through gaps wider than 0.8.
			var right_edge := cursor + width / 2.0
			var left_edge := next_cursor - widths[i + 1] / 2.0
			if left_edge - right_edge > 0.8:
				gaps.append((right_edge + left_edge) / 2.0)
		cursor = next_cursor
	cross_x = _nearest(gaps, walker.position.x)
	street_art.paint_bar(curb_bar)
	street_art.lay_street(cross_x)
	feel.follow(rig_eye, walker)
	hud.say("Walk through a gap to the curb", Color(0.9, 0.85, 1.0))

func _nearest(values: Array[float], to: float) -> float:
	if values.is_empty():
		return to
	var best := values[0]
	for value in values:
		if absf(value - to) < absf(best - to):
			best = value
	return best

func _physics_process(_delta: float) -> void:
	var wish := Vector2(
		Input.get_action_strength("stride_east") - Input.get_action_strength("stride_west"),
		Input.get_action_strength("stride_south") - Input.get_action_strength("stride_north")
	)
	walker.velocity.x = wish.x * 3.0
	walker.velocity.z = wish.y * 3.0
	if not walker.is_on_floor():
		walker.velocity.y -= 12.0 * _delta
	elif Input.is_action_just_pressed("leap"):
		walker.velocity.y = 5.0
		feel.play("leap")
	walker.move_and_slide()
	look.pose(walker.velocity, walker.is_on_floor(), _delta)
	if Input.is_action_just_pressed("primary"):
		look.act()
		if rules.may_cross():
			hud.say("The bar is already open", Color(0.8, 0.8, 0.9))
		rules.open_bar()
	curb_bar.visible = not rules.may_cross()
	_show_bar_change()
	bump_cooldown = maxf(0.0, bump_cooldown - _delta)
	if not rules.may_cross() and walker.position.z < -2.0:
		walker.position.z = -2.0
		_bump()
	elif rules.may_cross() and walker.position.z < -5.0:
		_go("res://scenes/cross.tscn")

# Feedback when the bar opens (from input, a test, or the game MCP).
func _show_bar_change() -> void:
	var open: bool = rules.may_cross()
	if open == was_open:
		return
	was_open = open
	street_art.set_lamps(open)
	if open:
		street_art.lift_bar(curb_bar)
		feel.play("open")
		hud.say("Bar up: walk north to cross", Color(0.6, 1.0, 0.7))

# The closed bar holds the walker at the curb: say why, once in a while.
func _bump() -> void:
	if bump_cooldown > 0.0 or walker.velocity.z >= 0.0:
		return
	bump_cooldown = 1.4
	feel.play("reject")
	feel.bump(0.5)
	street_art.flash_bar(curb_bar)
	hud.say("The bar is down. Press F or click to open it", Color(1.0, 0.55, 0.5))

func _go(next_path: String) -> void:
	set_physics_process(false)
	get_tree().change_scene_to_file(next_path)
