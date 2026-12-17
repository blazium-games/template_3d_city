extends Node3D

# The street's look: KayKit City Builder buildings, road tiles, lamps, props,
# and a little traffic. Collision and rules live in presenter.gd and rules.gd;
# nothing here changes what the walker may do.

const KIT := "res://assets/kaykit_city_builder/"
# Buildings by block width: 2 gets a low one, 3 a mid one (stretched),
# 4 gets two tall ones side by side.
const LOW: PackedStringArray = ["building_A", "building_B"]
const MID: PackedStringArray = ["building_E", "building_F"]
const TALL: PackedStringArray = ["building_C", "building_D", "building_G", "building_H"]
const RISE := 1.0
const ROAD_Z := -3.5
const LANES := [[-3.0, 1.0], [-4.0, -1.0]]
const CARS: PackedStringArray = ["car_taxi", "car_sedan", "car_hatchback", "car_police"]
const CAR_SIZE := 1.8

var cars: Array[Node3D] = []
var cross_x := 0.0
var lamps: Array[StandardMaterial3D] = []
var bar_paint: ShaderMaterial

func dress_block(width: int, index: int, center: Vector3) -> void:
	if width >= 4:
		_place(TALL[(index * 2) % TALL.size()], center + Vector3(-1, 0, 0), Vector3(1, RISE, 1))
		_place(TALL[(index * 2 + 1) % TALL.size()], center + Vector3(1, 0, 0), Vector3(1, RISE, 1))
	elif width == 3:
		_place(MID[index % MID.size()], center, Vector3(1.5, RISE, 1))
	else:
		_place(LOW[index % LOW.size()], center, Vector3(1, RISE, 1))

# Road with a zebra crossing at cross_at, sidewalk props, the skyline behind,
# the posts that hold the curb bar, and cars.
func lay_street(cross_at: float) -> void:
	cross_x = cross_at
	for k in range(-7, 8):
		var tile := "road_straight_crossing" if k == 0 else "road_straight"
		_place(tile, Vector3(cross_x + k * 2.0, -0.06, ROAD_Z), Vector3.ONE, PI / 2.0)
		# Sidewalk slabs, sunk so their top sits just above the ground.
		for z in [-5.5, 3.0, 5.0]:
			_place("base", Vector3(cross_x + k * 2.0, -0.09, z))
	for k in range(-6, 6):
		var x := cross_x + k * 2.0 + 1.0
		var all := LOW + MID + TALL
		_place(all[posmod(k * 3, all.size())], Vector3(x, 0, -7.8), Vector3(1, RISE, 1), PI)
	for x in [-9.0, -3.0, 3.0, 9.0]:
		_place("streetlight", Vector3(cross_x + x, 0, -4.75), Vector3.ONE * 2.2, -PI / 2.0)
		_place("streetlight", Vector3(x + 1.0, 0, 4.6), Vector3.ONE * 2.2, PI / 2.0)
	_place("bench", Vector3(-4.2, 0, 4.4), Vector3.ONE * 2.0, PI)
	_place("bench", Vector3(5.6, 0, 4.4), Vector3.ONE * 2.0, PI)
	_place("bush", Vector3(-2.6, 0, 4.5), Vector3.ONE * 2.2)
	_place("bush", Vector3(7.4, 0, 4.5), Vector3.ONE * 2.2)
	_place("firehydrant", Vector3(cross_x + 1.6, 0, -5.0), Vector3.ONE * 2.2)
	_place("trafficlight_A", Vector3(cross_x - 1.2, 0, -2.2), Vector3.ONE * 2.2, PI / 2.0)
	_build_posts()
	_start_traffic()

func _place(model: String, at: Vector3, stretch := Vector3.ONE, turn := 0.0) -> Node3D:
	var piece: Node3D = load(KIT + model + ".gltf").instantiate()
	piece.position = at
	piece.rotation.y = turn
	piece.scale = stretch
	add_child(piece)
	return piece

# Small posts along the curb; their lamps glow red while the bar is down
# and green once it is up.
func _build_posts() -> void:
	var post := CylinderMesh.new()
	post.top_radius = 0.06
	post.bottom_radius = 0.08
	post.height = 1.0
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.25, 0.25, 0.3)
	post.material = grey
	var bulb := SphereMesh.new()
	bulb.radius = 0.1
	bulb.height = 0.2
	for i in 7:
		var x := -12.0 + i * 4.0
		var stand := MeshInstance3D.new()
		stand.mesh = post
		stand.position = Vector3(x, 0.5, -2.4)
		add_child(stand)
		var glow := StandardMaterial3D.new()
		glow.emission_enabled = true
		lamps.append(glow)
		var lamp := MeshInstance3D.new()
		lamp.mesh = bulb
		lamp.material_override = glow
		lamp.position = Vector3(x, 1.08, -2.4)
		add_child(lamp)
	set_lamps(false)

func set_lamps(open: bool) -> void:
	var tint := Color(0.2, 1.0, 0.4) if open else Color(1.0, 0.15, 0.1)
	for glow in lamps:
		glow.albedo_color = tint
		glow.emission = tint
		glow.emission_energy_multiplier = 2.0

# Red and white stripes for the curb bar.
func paint_bar(bar: MeshInstance3D) -> void:
	var shader := Shader.new()
	shader.code = """shader_type spatial;
uniform float flash = 0.0;
varying float along;
void vertex() { along = VERTEX.x; }
void fragment() {
	float band = step(0.5, fract(along * 1.0));
	vec3 paint = mix(vec3(0.85, 0.08, 0.06), vec3(0.95), band);
	ALBEDO = mix(paint, vec3(1.0, 0.9, 0.3), flash);
	EMISSION = vec3(1.0, 0.5, 0.1) * flash;
	ROUGHNESS = 0.5;
}
"""
	bar_paint = ShaderMaterial.new()
	bar_paint.shader = shader
	bar.material_override = bar_paint

func flash_bar(_bar: MeshInstance3D) -> void:
	if bar_paint == null:
		return
	var tween := create_tween()
	tween.tween_method(func(v: float) -> void: bar_paint.set_shader_parameter("flash", v), 1.0, 0.0, 0.5)

# The real bar hides at once (the rule); a copy swings up and fades for show.
func lift_bar(bar: MeshInstance3D) -> void:
	var ghost := MeshInstance3D.new()
	ghost.mesh = bar.mesh
	ghost.material_override = bar.material_override
	ghost.transform = bar.transform
	add_child(ghost)
	var tween := create_tween().set_parallel()
	tween.tween_property(ghost, "position:y", bar.position.y + 2.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(ghost, "scale", Vector3(1, 0.1, 0.1), 0.5).set_delay(0.1)
	tween.chain().tween_callback(ghost.queue_free)

func _start_traffic() -> void:
	for i in 4:
		var lane: Array = LANES[i % 2]
		var car := _place(CARS[i], Vector3(cross_x - 10.0 + i * 6.0, 0.13, lane[0]), Vector3.ONE * CAR_SIZE, PI / 2.0 * lane[1])
		car.set_meta("heading", lane[1])
		cars.append(car)

# Cars loop along the road. Once the bar is up they wait before the
# crossing so the walker can go; cars already on it drive on.
func _process(delta: float) -> void:
	var stopped: bool = get_parent().rules.may_cross()
	for car in cars:
		var heading: float = car.get_meta("heading")
		var ahead := (cross_x - car.position.x) * heading
		var speed := 3.0
		if stopped and ahead > 1.2 and ahead < 3.2:
			speed = 0.0
		if _queued(car, heading):
			speed = 0.0
		car.position.x += heading * speed * delta
		if car.position.x * heading > 13.0:
			car.position.x -= heading * 26.0

# True when another car in the same lane is just ahead (keeps a queue tidy).
func _queued(car: Node3D, heading: float) -> bool:
	for other in cars:
		if other == car or other.get_meta("heading") != heading:
			continue
		var gap := (other.position.x - car.position.x) * heading
		if gap > 0.0 and gap < 2.4:
			return true
	return false
