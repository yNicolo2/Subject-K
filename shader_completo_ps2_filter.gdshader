shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

// Resolución "de PS2" (píxeles por eje)
uniform vec2 low_res = vec2(320.0, 240.0);
// Niveles de color por canal (menos = más banding)
uniform float color_levels : hint_range(2.0, 32.0) = 12.0;
// Intensidad del dithering ordenado (Bayer 4x4)
uniform float dither_strength : hint_range(0.0, 1.0) = 0.6;
// Mezcla final con la imagen original
uniform float effect_mix : hint_range(0.0, 1.0) = 1.0;

float bayer4(vec2 p) {
	vec2 q = mod(floor(p), 4.0);
	float x = q.x;
	float y = q.y;
	float idx = mod(x + y * 4.0, 16.0);
	// Matriz Bayer 4x4 normalizada
	float m[16] = float[16](
		0.0, 8.0, 2.0, 10.0,
		12.0, 4.0, 14.0, 6.0,
		3.0, 11.0, 1.0, 9.0,
		15.0, 7.0, 13.0, 5.0
	);
	return (m[int(idx)] + 0.5) / 16.0 - 0.5;
}

void fragment() {
	// 1) Pixelado: muestrea en una rejilla baja
	vec2 cell = floor(SCREEN_UV * low_res) / low_res + 0.5 / low_res;
	vec3 col = textureLod(screen_texture, cell, 0.0).rgb;

	// 2) Dithering ordenado antes de cuantizar
	vec2 px = floor(SCREEN_UV * low_res);
	float d = bayer4(px) * dither_strength / color_levels;
	col += d;

	// 3) Posterizado (banding de color típico de PS2)
	col = floor(clamp(col, 0.0, 1.0) * color_levels + 0.5) / color_levels;

	vec3 orig = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;
	COLOR = vec4(mix(orig, col, effect_mix), 1.0);
}
