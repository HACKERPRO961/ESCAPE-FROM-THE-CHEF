class_name FloorNode
extends Node2D
# Zemin: tek cizim cagrisi + shader. (Onceden her karede ~190 cokgen GDScript ile ciziliyordu.)
# Gfx.S/Yz formulleriyle birebir ayni perspektif: S(z)=1/(1+0.09 z), Yz=HOR+(GY-HOR)*S

const CODE := """
shader_type canvas_item;
uniform float d = 0.0;
uniform float zmax = 60.0;
uniform vec4 s0 = vec4(0.48, 0.33, 0.25, 1.0);
uniform vec4 s1 = vec4(0.42, 0.27, 0.21, 1.0);
uniform vec4 t0 = vec4(0.95, 0.93, 0.87, 1.0);
uniform vec4 t1 = vec4(0.84, 0.78, 0.69, 1.0);
uniform vec4 c0 = vec4(0.69, 0.75, 0.78, 1.0);
uniform vec4 c1 = vec4(0.56, 0.64, 0.68, 1.0);
varying vec2 pos;
void vertex() { pos = VERTEX; }
void fragment() {
	float HOR = 230.0; float GY = 640.0; float LW = 135.0; float CX = 240.0;
	float y = pos.y;
	vec4 col = s1;
	if (y < GY && y > HOR) {
		float s = (y - HOR) / (GY - HOR);
		float z = (1.0 / s - 1.0) / 0.09;
		if (z < zmax) {
			float k = floor((z + d) * 0.5);
			float par = mod(k, 2.0);
			float u = (pos.x - CX) / (LW * s);
			float au = abs(u);
			if (au <= 1.5) {
				float i = floor(u + 0.5);
				float q = mod(k + i, 2.0);
				col = (q > 0.5) ? t0 : t1;
			} else if (au <= 1.75) {
				col = (par > 0.5) ? c0 : c1;
			} else {
				col = (par > 0.5) ? s0 : s1;
			}
		}
	}
	COLOR = col;
}
"""

var mat := ShaderMaterial.new()
var _zone := -1

func _init() -> void:
	var sh := Shader.new()
	sh.code = CODE
	mat.shader = sh
	material = mat
	show_behind_parent = true
	z_index = 0

func _draw() -> void:
	draw_rect(Rect2(0, 0, Gfx.W, Gfx.H), Color.WHITE)

func setup(zi: int, dist: float, low: bool) -> void:
	if zi != _zone:
		_zone = zi
		var zp: Dictionary = World.ZPS[zi]
		for k in ["s0", "s1", "t0", "t1", "c0", "c1"]:
			mat.set_shader_parameter(k, Gfx.C(zp[k]))
	mat.set_shader_parameter("d", dist)
	mat.set_shader_parameter("zmax", 52.0 if low else 60.0)
