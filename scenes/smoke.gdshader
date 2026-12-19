shader_type canvas_item;
render_mode blend_mix, unshaded;

group_uniforms Look;
uniform vec4 steam_color : source_color = vec4(0.96, 0.95, 0.93, 1.0);

uniform vec4 glow_color : source_color = vec4(1.0, 0.62, 0.35, 0.35);

uniform float density : hint_range(0.0, 1.0, 0.01) = 0.6;

uniform float softness : hint_range(0.05, 1.0, 0.01) = 0.3;

group_uniforms Motion;

uniform float rise_speed : hint_range(0.0, 3.0, 0.01) = 0.55;

uniform float turbulence : hint_range(0.0, 2.0, 0.01) = 0.85;

uniform float sway : hint_range(0.0, 0.5, 0.005) = 0.08;

uniform float wind : hint_range(-1.0, 1.0, 0.01) = 0.0;

uniform float puff_rate : hint_range(0.0, 2.0, 0.01) = 0.25;

group_uniforms Shape;

uniform vec2 source_position = vec2(0.5, 0.88);

uniform float source_width : hint_range(0.01, 1.0, 0.005) = 0.16;

uniform float spread : hint_range(0.0, 2.0, 0.01) = 0.4;

uniform float plume_height : hint_range(0.1, 1.5, 0.01) = 0.85;
uniform float dissipation : hint_range(0.0, 1.0, 0.01) = 0.6;

uniform float noise_scale : hint_range(0.5, 12.0, 0.1) = 3.2;

uniform float aspect_ratio = 0.0;

uniform float seed = 0.0;


float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}


float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}


float fbm(vec2 p) {
	const mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	float sum = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 5; i++) {
		sum += amp * value_noise(p);
		p = rot * p * 2.03 + vec2(17.1, 9.2);
		amp *= 0.5;
	}
	return sum / 0.96875; 
}

void fragment() {
	float aspect = aspect_ratio > 0.0
		? aspect_ratio
		: SCREEN_PIXEL_SIZE.y / max(SCREEN_PIXEL_SIZE.x, 1e-6);
	float t = TIME;

	float h = (source_position.y - UV.y) / plume_height;
	float hc = clamp(h, 0.0, 1.0);

	float x = (UV.x - source_position.x) * aspect;

	x -= sway * sin(hc * 3.4 - t * 0.6 + seed) * hc;
	x -= wind * hc * hc * 0.6;


	vec2 q = vec2(x, hc * plume_height) * noise_scale;
	q.y -= t * rise_speed * noise_scale * 0.35;
	q += seed * vec2(13.7, 7.3);
	vec2 warp = vec2(fbm(q + vec2(0.0, t * 0.15)), fbm(q + vec2(5.2, 1.3) - vec2(t * 0.1, 0.0)));
	float n = fbm(q + turbulence * (warp - 0.5) * 2.0);


	float width = source_width + spread * hc;
	float across = exp(-pow(x / max(width, 1e-4), 2.0) * 1.3);
	float along = smoothstep(-0.02, 0.10, h) * (1.0 - smoothstep(0.55, 1.0, h));


	float puff = 0.0;
	if (puff_rate > 0.0) {
		float phase = fract(hc * 1.3 - t * puff_rate);
		puff = smoothstep(0.0, 0.2, phase) * (1.0 - smoothstep(0.2, 0.85, phase));
	}


	float envelope = across * along;
	float lo = mix(0.62, 0.22, density)
			- 0.12 * (1.0 - hc)
			- 0.12 * puff
			+ dissipation * 0.3 * hc;
	float alpha = smoothstep(lo, lo + softness, n) * envelope;
	alpha *= mix(0.5, 0.95, density);
	alpha *= 0.55 + 0.45 * fbm(q * 2.3 + warp * 3.0 - vec2(0.0, t * rise_speed));

	vec3 col = steam_color.rgb;
	float glow = glow_color.a * (1.0 - smoothstep(0.0, 0.35, hc));
	col = mix(col, col * glow_color.rgb, glow);

	COLOR = vec4(col, clamp(alpha, 0.0, 1.0) * steam_color.a);
}