shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 4.5) = 0.0;
uniform float darkness : hint_range(0.0, 0.85) = 0.42;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_amount * 1.4;
	vec3 col = textureLod(screen_tex, SCREEN_UV, blur_amount).rgb * 0.28;

	col += textureLod(screen_tex, SCREEN_UV + vec2(px.x, 0.0), blur_amount).rgb * 0.12;
	col += textureLod(screen_tex, SCREEN_UV - vec2(px.x, 0.0), blur_amount).rgb * 0.12;
	col += textureLod(screen_tex, SCREEN_UV + vec2(0.0, px.y), blur_amount).rgb * 0.12;
	col += textureLod(screen_tex, SCREEN_UV - vec2(0.0, px.y), blur_amount).rgb * 0.12;

	col += textureLod(screen_tex, SCREEN_UV + vec2(px.x * 0.7, px.y * 0.7), blur_amount).rgb * 0.06;
	col += textureLod(screen_tex, SCREEN_UV + vec2(-px.x * 0.7, px.y * 0.7), blur_amount).rgb * 0.06;
	col += textureLod(screen_tex, SCREEN_UV + vec2(px.x * 0.7, -px.y * 0.7), blur_amount).rgb * 0.06;
	col += textureLod(screen_tex, SCREEN_UV + vec2(-px.x * 0.7, -px.y * 0.7), blur_amount).rgb * 0.06;

	vec3 tinted = mix(col, vec3(0.04, 0.045, 0.06), darkness);
	float alpha = clamp(blur_amount / 2.2, 0.0, 1.0);
	COLOR = vec4(tinted, alpha);
}
