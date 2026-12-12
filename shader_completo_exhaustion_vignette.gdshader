shader_type canvas_item;

uniform float exhaustion : hint_range(0.0, 1.0) = 0.0;
uniform float pulse : hint_range(0.0, 1.0) = 0.0;
uniform vec4 vignette_color : source_color = vec4(0.01, 0.01, 0.015, 1.0);

void fragment() {
	vec2 centered = UV * 2.0 - 1.0;
	centered.x *= 1.15;
	float dist = length(centered);

	float dynamic_exhaustion = clamp(exhaustion + pulse * 0.12 * exhaustion, 0.0, 1.0);
	float inner = mix(1.45, 0.32, pow(dynamic_exhaustion, 1.15));
	float outer = mix(1.75, 1.08, dynamic_exhaustion);

	float vig = smoothstep(inner, outer, dist);
	float alpha = vig * mix(0.0, 0.92, pow(dynamic_exhaustion, 1.1));

	COLOR = vec4(vignette_color.rgb, alpha);
}
