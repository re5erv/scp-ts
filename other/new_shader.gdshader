shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform float noise_strength : hint_range(0.0, 1.0) = 0.15;
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.25;
uniform float scanline_count = 240.0;
uniform float jitter_strength : hint_range(0.0, 0.05) = 0.004;
uniform float glitch_strength : hint_range(0.0, 0.1) = 0.03;
uniform float glitch_speed = 1.0;
uniform float rgb_shift : hint_range(0.0, 0.02) = 0.003;
uniform float roll_speed = 0.15;
uniform float flicker_strength : hint_range(0.0, 0.3) = 0.04;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.5;
uniform float desaturate : hint_range(0.0, 1.0) = 0.0;

float rand(vec2 co) {
	return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float t = TIME;

	float line = floor(uv.y * scanline_count);
	uv.x += (rand(vec2(line, floor(t * 30.0))) - 0.5) * jitter_strength;

	float slice = floor(t * 8.0 * glitch_speed);
	float band = floor(uv.y * 20.0);
	float glitch_on = step(0.93, rand(vec2(band, slice)));
	uv.x += (rand(vec2(band, slice + 1.0)) - 0.5) * glitch_strength * glitch_on;

	float roll = fract(uv.y - t * roll_speed);
	float bar = 1.0 - smoothstep(0.0, 0.12, roll);
	uv.x += bar * 0.004 * sin(uv.y * 80.0 + t * 20.0);

	vec3 col = vec3(
		texture(screen_texture, uv + vec2(rgb_shift, 0.0)).r,
		texture(screen_texture, uv).g,
		texture(screen_texture, uv - vec2(rgb_shift, 0.0)).b
	);

	float gray = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(gray), desaturate);

	col += bar * 0.06;
	col *= 1.0 - scanline_strength * (0.5 + 0.5 * sin(SCREEN_UV.y * scanline_count * TAU));
	col += (rand(SCREEN_UV * 1000.0 + vec2(fract(t) * 100.0, 0.0)) - 0.5) * noise_strength;
	col *= 1.0 + (rand(vec2(floor(t * 24.0), 0.0)) - 0.5) * flicker_strength * 2.0;

	vec2 d = SCREEN_UV - 0.5;
	col *= clamp(1.0 - dot(d, d) * vignette_strength * 2.5, 0.0, 1.0);

	COLOR = vec4(col, 1.0);
}
