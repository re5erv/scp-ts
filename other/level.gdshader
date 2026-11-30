shader_type canvas_item;


uniform float speed = 0.5;

uniform float pulse_intensity = 0.15;

void fragment() {
	vec2 uv = SCREEN_UV;
	float time = TIME * speed;
	

	float noise = sin(uv.x * 3.0 + time) * cos(uv.y * 3.0 - time * 0.8);
	float noise2 = sin((uv.x + uv.y) * 4.0 + time * 1.5) * 0.5;
	
	
	float gray = (noise + noise2) * 0.5 + 0.5;
	

	vec3 dark_gray = vec3(0.05);
	vec3 light_gray = vec3(0.25);
	
	vec3 color = mix(dark_gray, light_gray, gray);
	

	color += pulse_intensity * sin(time * 2.0);
	
	COLOR = vec4(color, 1.0);
}
