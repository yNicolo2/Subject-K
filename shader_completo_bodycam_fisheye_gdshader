shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

// Lente gran angular base (suave)
uniform float fisheye_strength : hint_range(0.0, 0.5) = 0.12;
uniform float lens_zoom : hint_range(1.0, 1.35) = 1.05;

// Aberración cromática leve en bordes
uniform float chromatic_aberration : hint_range(0.0, 0.012) = 0.0018;

// Contorno negro pequeño/discreto en reposo (mayor radio = más hacia afuera)
uniform float border_start : hint_range(0.8, 1.6) = 1.18;
uniform float border_end : hint_range(1.0, 2.0) = 1.52;
uniform float border_strength : hint_range(0.0, 1.0) = 0.55;

// Parámetro dinámico enviado desde player.gd (0.0 quieto -> 1.0 movimiento/giro rápido)
uniform float motion_intensity : hint_range(0.0, 1.0) = 0.0;
// Cuánto se abre/agranda el encuadre y se empuja el borde con el movimiento
uniform float dynamic_push : hint_range(0.0, 0.5) = 0.28;

vec2 warp_uv(vec2 uv, float k, float z) {
	vec2 p = uv * 2.0 - 1.0;
	float r2 = dot(p, p);
	vec2 warped = p * (1.0 + k * r2);
	warped /= z;
	return clamp(warped * 0.5 + 0.5, vec2(0.001), vec2(0.999));
}

void fragment() {
	// Al mover o girar la cámara: la lente se abre un poco y el encuadre se agranda suavemente
	float dyn_k = fisheye_strength * (1.0 + motion_intensity * 0.45);
	float dyn_zoom = lens_zoom + motion_intensity * (dynamic_push * 0.35);

	vec2 uv = warp_uv(SCREEN_UV, dyn_k, dyn_zoom);

	// Aberración cromática que sube levemente en movimiento rápido
	vec2 centered = uv * 2.0 - 1.0;
	float edge_factor = clamp(length(centered), 0.0, 1.3);
	vec2 ca_dir = normalize(centered + vec2(0.00001));
	vec2 ca_offset = ca_dir * (chromatic_aberration + motion_intensity * 0.0016) * edge_factor;

	float r = texture(screen_texture, clamp(uv + ca_offset, vec2(0.001), vec2(0.999))).r;
	float g = texture(screen_texture, uv).g;
	float b = texture(screen_texture, clamp(uv - ca_offset, vec2(0.001), vec2(0.999))).b;
	vec3 col = vec3(r, g, b);

	// Contorno negro discreto que se abre hacia afuera al moverse/girar
	vec2 screen_p = SCREEN_UV * 2.0 - 1.0;
	float dist = length(screen_p);
	float push = motion_intensity * dynamic_push;
	float mask = smoothstep(border_start + push, border_end + push, dist);
	float dyn_strength = border_strength * (1.0 - motion_intensity * 0.4);
	col = mix(col, vec3(0.0), clamp(mask * dyn_strength, 0.0, 1.0));

	COLOR = vec4(col, 1.0);
}
