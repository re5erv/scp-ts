shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

uniform float aberration_pixels : hint_range(0.0, 5.0) = 1.0; 
uniform float contrast : hint_range(0.5, 2.0) = 1.1;


uniform float scanline_density : hint_range(1.0, 10.0) = 2.0; 
uniform float scanline_opacity : hint_range(0.0, 0.5) = 0.1;  

void fragment() {
	
	vec2 pixel_size = SCREEN_PIXEL_SIZE;
	
	
	vec2 offset = vec2(aberration_pixels * pixel_size.x, 0.0);
	
	vec2 uv = SCREEN_UV;
	
	
	float r = texture(screen_texture, uv + offset).r;
	float g = texture(screen_texture, uv).g;
	float b = texture(screen_texture, uv - offset).b;
	
	vec3 color = vec3(r, g, b);
	
	
	color = (color - 0.5) * contrast + 0.5;
	
	float scanline = sin(FRAGCOORD.y / scanline_density * 3.1415);
	
	color -= scanline * scanline_opacity;
	
	COLOR = vec4(color, 1.0);
}