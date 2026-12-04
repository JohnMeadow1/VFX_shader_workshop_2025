shader_type canvas_item;

uniform sampler2D my_texture;
uniform float position :hint_range(0.0, 4.0, 0.01);
uniform vec3 color :source_color;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float dist = length(uv);
	float animated_pos = fract(position );
	float second_circle = 1.0 - smoothstep(animated_pos, animated_pos + 0.1, dist);
	dist = 1.0 - smoothstep(animated_pos, animated_pos + 0.1, dist + 0.2);
	COLOR.rgb = color;
	COLOR.a = second_circle - dist;
	//COLOR.a = ;
}
