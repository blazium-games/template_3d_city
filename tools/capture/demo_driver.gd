extends Node

# Scripted demo for the preview video. Run it with:
#   blazium --path . res://tools/capture/capture.tscn
# It opens the real main scene, walks the walker to a gap in the blocks,
# shows the closed bar holding the walker at the curb, leaps, pauses,
# opens the bar with a left click, and crosses into scenes/cross.tscn.
# Every check prints a line that starts with "demo:". Nothing here runs
# unless you open this scene on purpose.
# Set DEMO_NO_CAPTIONS=1 to hide the captions and the game HUD (clean frames
# for the header image).

const MAIN := "res://scenes/opener.tscn"

var tick := 0
var step := 0
var step_tick := 0
var gap_x := 0.0
var held_z := 0.0
var checks_failed := 0
var caption: Label
var clean := OS.get_environment("DEMO_NO_CAPTIONS") == "1"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	caption = Label.new()
	caption.position = Vector2(24, 640)
	caption.add_theme_font_size_override("font_size", 28)
	caption.add_theme_color_override("font_outline_color", Color.BLACK)
	caption.add_theme_constant_override("outline_size", 8)
	layer.add_child(caption)
	caption.visible = not clean
	follow_main.call_deferred()

# Step out of the capture scene so the driver survives scene changes,
# then load the real main scene the same way Play does.
func follow_main() -> void:
	var tree := get_tree()
	reparent(tree.root)
	tree.current_scene = null
	tree.change_scene_to_file(MAIN)

func _physics_process(_delta: float) -> void:
	tick += 1
	step_tick += 1
	var opener := get_tree().current_scene
	if clean and opener != null and opener.has_node("Hud"):
		opener.get_node("Hud").visible = false
	match step:
		0:
			say("City: a seeded block street and a walker")
			if opener != null and opener.name == "Opener" and step_tick > 90:
				gap_x = pick_gap(opener.rules.block_widths(7))
				check(is_equal_approx(gap_x, opener.cross_x), "zebra crossing sits in gap x=%.2f" % opener.cross_x)
				next()
		1:
			say("WASD: walk to a gap between the blocks")
			var walker: Node3D = opener.walker
			var dx := gap_x - walker.position.x
			hold("stride_east", dx > 0.05)
			hold("stride_west", dx < -0.05)
			if absf(dx) <= 0.05:
				hold("stride_east", false)
				hold("stride_west", false)
				next()
		2:
			say("The bar is closed: the walker stops at the curb")
			hold("stride_north", true)
			if step_tick == 150:
				var z: float = opener.walker.position.z
				check(z >= -2.01 and z < -1.5, "bar closed holds walker at z=%.2f" % z)
				hold("stride_north", false)
				next()
		3:
			say("Space: leap")
			if step_tick == 2:
				send_action("leap", true)
			if step_tick == 5:
				send_action("leap", false)
			if step_tick == 12:
				var y: float = opener.walker.position.y
				check(y > 1.2, "leap lifts walker to y=%.2f" % y)
			if step_tick == 70:
				next()
		4:
			say("Esc: pause (Esc again resumes)")
			if step_tick == 2:
				send_action("halt", true)
			if step_tick == 4:
				send_action("halt", false)
				hold("stride_south", true)
				held_z = opener.walker.position.z
			if step_tick == 60:
				check(get_tree().paused, "halt pauses the tree")
				check(is_equal_approx(opener.walker.position.z, held_z), "walker frozen while paused")
				hold("stride_south", false)
				send_action("halt", true)
			if step_tick == 62:
				send_action("halt", false)
			if step_tick == 64:
				check(not get_tree().paused, "halt again resumes")
				next()
		5:
			say("Left click: open the bar")
			if step_tick == 10:
				send_click(true)
			if step_tick == 12:
				send_click(false)
			if step_tick == 14:
				check(opener.rules.may_cross(), "primary opens the bar")
				check(not opener.curb_bar.visible, "bar mesh hidden")
			if step_tick == 60:
				next()
		6:
			say("Bar open: cross to the next block")
			hold("stride_north", true)
			if opener != null and opener.name == "Follow":
				hold("stride_north", false)
				check(true, "crossed into scenes/cross.tscn at tick %d" % tick)
				next()
			elif step_tick > 480:
				check(false, "never reached the crossing")
				next()
		7:
			say("Follow-on scene: scenes/cross.tscn")
			if step_tick == 150:
				print("demo: done failed=%d" % checks_failed)
				get_tree().quit(checks_failed)

# Pick the walkable gap nearest the walker's start (x=0), the same layout and choice
# presenter.gd makes for the zebra crossing.
func pick_gap(widths: PackedInt32Array) -> float:
	var cursor := -6.0
	var best_x := 999.0
	for i in widths.size() - 1:
		var right_edge := cursor + widths[i] / 2.0
		var next_cursor := cursor + float(widths[i]) + 1.0
		var left_edge := next_cursor - widths[i + 1] / 2.0
		print("demo: gap %d from %.2f to %.2f" % [i, right_edge, left_edge])
		var middle := (right_edge + left_edge) / 2.0
		if left_edge - right_edge > 0.8 and absf(middle) < absf(best_x):
			best_x = middle
		cursor = next_cursor
	print("demo: widths %s, walking through gap at x=%.2f" % [widths, best_x])
	return best_x

func next() -> void:
	step += 1
	step_tick = 0

func say(text: String) -> void:
	caption.text = text

func hold(action: String, on: bool) -> void:
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)

# Events go through the input pipeline, so _unhandled_input sees them too.
func send_action(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	Input.parse_input_event(ev)

func send_click(pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = Vector2(640, 360)
	Input.parse_input_event(ev)

func check(ok: bool, what: String) -> void:
	if not ok:
		checks_failed += 1
	print("demo: %s %s" % ["PASS" if ok else "FAIL", what])
