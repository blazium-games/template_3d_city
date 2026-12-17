extends Node3D

# The walker's look: the KayKit Rogue, turned toward the way it walks, with
# clips from the KayKit Rig_Medium libraries (same skeleton).

const MOVES := "res://assets/kaykit_adventurers/Rig_Medium_MovementBasic.glb"
const GENERAL := "res://assets/kaykit_adventurers/Rig_Medium_General.glb"
const IDLE := "general/Idle_A"
const WALK := "move/Walking_A"
const AIR := "move/Jump_Idle"

var player: AnimationPlayer
var facing := PI
var busy := 0.0

func _ready() -> void:
	var body: Node3D = get_child(0)
	player = AnimationPlayer.new()
	body.add_child(player)
	player.root_node = NodePath("..")
	player.add_animation_library("move", _library(MOVES))
	player.add_animation_library("general", _library(GENERAL))
	for clip in [IDLE, WALK, AIR]:
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	player.play(IDLE)

func _library(path: String) -> AnimationLibrary:
	# The library .glb files carry a mannequin mesh too; only the clips are kept.
	var holder: Node = load(path).instantiate()
	var source: AnimationPlayer = holder.find_child("AnimationPlayer", true, false)
	var library: AnimationLibrary = source.get_animation_library("")
	source.remove_animation_library("")
	holder.free()
	return library

func pose(velocity: Vector3, grounded: bool, delta: float) -> void:
	var flat := Vector2(velocity.x, velocity.z)
	if flat.length() > 0.1:
		facing = atan2(flat.x, flat.y)
	rotation.y = lerp_angle(rotation.y, facing, minf(1.0, delta * 12.0))
	busy = maxf(0.0, busy - delta)
	if busy > 0.0:
		return
	var clip := IDLE
	if not grounded:
		clip = AIR
	elif flat.length() > 0.1:
		clip = WALK
	if player.current_animation != clip:
		player.play(clip, 0.15)

# A short reach toward the bar when the primary action is pressed.
func act() -> void:
	busy = 0.6
	player.play("general/Interact", 0.1)
