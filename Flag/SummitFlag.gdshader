shader_type canvas_item;

uniform float time_offset = 0.0;
uniform float fps = 5.0;
uniform float resolution = 64.0;

uniform vec2 speed = vec2(2.0, 1.0);
uniform vec2 frequency = vec2(2.5, 7.5);
uniform vec2 amplitude = vec2(0.05, 0.1);

void fragment() {
	float time_stepped = floor(time_offset * fps) / fps * TAU ;
	vec2 uv_stepped = floor(UV * resolution) / resolution;
	float uv_stepped_eased_x = sin(uv_stepped.x * PI);
	
	vec2 offset = vec2(0.0, 0.0);
	offset.y = sin( time_stepped * speed.y + uv_stepped.x * frequency.x) ;
	float offset_y_corrected = offset.y * frequency.y * amplitude.y;
	
	offset.y = offset.y * uv_stepped.x;
	offset.x = cos( time_stepped * speed.x + uv_stepped.y * frequency.y + offset_y_corrected ) * uv_stepped.x;

	COLOR = texture(TEXTURE, uv_stepped + offset * amplitude);
	}
