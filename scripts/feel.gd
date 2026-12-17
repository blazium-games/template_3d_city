extends Node3D

# Game feel for the street: sounds, a soft street ambience, and a camera that
# follows the walker and shakes a little. No rules live here.

const SOUNDS := {
	"leap": preload("res://assets/pixelboy_ninja_adventure/Jump.wav"),
	"reject": preload("res://assets/obsydianx_interface_sfx/error_style_1_001.ogg"),
	"open": preload("res://assets/obsydianx_interface_sfx/confirm_style_1_001.ogg"),
	"bird": preload("res://assets/pixelboy_ninja_adventure/Bird.wav"),
}
const AMBIENCE := preload("res://assets/pixelboy_ninja_adventure/Wind2.ogg")
const EYE_OFFSET := Vector3(0, 10.0, 6.0)

var players := {}
var shake := 0.0
var chirp_in := 3.0
var eye: Camera3D
var target: Node3D

func _ready() -> void:
	for key in SOUNDS:
		var player := AudioStreamPlayer.new()
		player.stream = SOUNDS[key]
		player.volume_db = -12.0
		add_child(player)
		players[key] = player
	players["bird"].volume_db = -22.0
	var wind := AudioStreamPlayer.new()
	wind.stream = AMBIENCE
	wind.stream.loop = true
	wind.volume_db = -24.0
	add_child(wind)
	wind.play()

func follow(camera: Camera3D, walker: Node3D) -> void:
	eye = camera
	target = walker
	eye.global_position = _focus() + EYE_OFFSET
	eye.look_at(_focus() + Vector3(0, 0, -1.5))

func _focus() -> Vector3:
	return Vector3(target.global_position.x, 0.8, target.global_position.z)

func _process(delta: float) -> void:
	if eye == null:
		return
	var focus := _focus()
	eye.global_position = eye.global_position.lerp(focus + EYE_OFFSET, minf(1.0, delta * 3.0))
	shake = move_toward(shake, 0.0, delta * 1.5)
	var jitter := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.15
	eye.look_at(eye.global_position - EYE_OFFSET + Vector3(0, 0, -1.5) + jitter)
	# A bird now and then, so the street is not silent.
	chirp_in -= delta
	if chirp_in <= 0.0:
		chirp_in = randf_range(5.0, 11.0)
		players["bird"].pitch_scale = randf_range(0.9, 1.2)
		players["bird"].play()

func play(key: String) -> void:
	players[key].play()

func bump(amount: float) -> void:
	shake = maxf(shake, amount)
