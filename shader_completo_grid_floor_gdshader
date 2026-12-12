shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.55, 0.57, 0.60, 1.0);
uniform vec4 line_color : source_color = vec4(0.12, 0.12, 0.14, 1.0);
uniform float cell_size = 1.0;       // separación de las líneas finas (metros)
uniform float line_width = 0.03;     // grosor de las líneas finas
uniform float big_cell = 5.0;        // separación de las líneas gruesas
uniform float big_line_width = 0.07; // grosor de las líneas gruesas

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float grid(vec2 p, float size, float width) {
	vec2 c = p / size;
	vec2 d = fwidth(c);
	vec2 dist = abs(fract(c - 0.5) - 0.5);
	float half_w = width / size * 0.5;
	vec2 l = 1.0 - smoothstep(vec2(half_w) - d, vec2(half_w) + d, dist);
	float fade = 1.0 - smoothstep(0.25, 0.5, max(d.x, d.y)); // evita moiré a lo lejos
	return max(l.x, l.y) * fade;
}

void fragment() {
	float small = grid(world_pos.xz, cell_size, line_width);
	float big = grid(world_pos.xz, big_cell, big_line_width);
	float l = max(small * 0.6, big);
	ALBEDO = mix(base_color.rgb, line_color.rgb, l);
	ROUGHNESS = 0.9;
}
