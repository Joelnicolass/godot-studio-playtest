extends Node

## Probe of the click_at self-test. Records the mouse events that reach it, the way a board
## (a GridView3D) takes a click in _unhandled_input and picks the cell with the camera ray.
## Read by `assert {node: "%Probe", prop: ...}` in click_at.json.

@export var camera: Camera3D
@export var cover: Button
## A Button turned 0.6 rad: a click at its center still lands on it.
@export var turned: Button
## A Node2D on the root canvas under a Camera2D, and one in a CanvasLayer with an offset
## and a scale.
@export var world_2d: Node2D
@export var scaled_2d: Node2D

## Presses seen by _input (before the GUI): every click, also the ones a Control takes.
var input_presses := 0
## Presses that reached _unhandled_input: the ones no Control took.
var clicks := 0
var releases := 0
var motions := 0
var last_button := 0
## event.position of the last press, in viewport pixels.
var last_x := -1.0
var last_y := -1.0
## Where the camera ray of the last press meets the ground (y = 0).
var hit_x := 0.0
var hit_z := 0.0
## Presses of the Button that covers the top-left corner.
var cover_presses := 0
var turned_presses := 0
## Pixels between the last press and where the viewport draws World2D / Scaled2D (worked
## out here with the canvas and the layer transforms, not with the kit's maths).
var gap_world_2d := -1.0
var gap_scaled_2d := -1.0


func _ready() -> void:
	cover.pressed.connect(_on_cover_pressed)
	turned.pressed.connect(func() -> void: turned_presses += 1)


func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed:
		input_presses += 1


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		motions += 1
		return
	var mb := event as InputEventMouseButton
	if mb == null:
		return
	if not mb.pressed:
		releases += 1
		return
	clicks += 1
	last_button = mb.button_index
	last_x = mb.position.x
	last_y = mb.position.y
	gap_world_2d = mb.position.distance_to(get_viewport().canvas_transform * world_2d.global_position)
	var layer := scaled_2d.get_canvas_layer_node()
	gap_scaled_2d = mb.position.distance_to(layer.get_final_transform() * scaled_2d.global_position)
	var origin := camera.project_ray_origin(mb.position)
	var normal := camera.project_ray_normal(mb.position)
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(origin, normal)
	if hit != null:
		var point: Vector3 = hit
		hit_x = point.x
		hit_z = point.z


func _on_cover_pressed() -> void:
	cover_presses += 1
