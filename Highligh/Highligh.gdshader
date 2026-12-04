shader_type canvas_item;
render_mode unshaded;

uniform float highlight_speed: hint_range(0.0, 5.0) = 0.5;
uniform float highlight_width: hint_range(0.01, 1.0) = 0.25;
uniform float highlight_strength: hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float center = mix(-highlight_width, 2.0 + highlight_width, fract(TIME * highlight_speed));
	float distance_to_band = abs(UV.x + UV.y - center) / max(highlight_width, 0.001);
	float highlight = 0.5 + 0.5 * cos(PI * min(distance_to_band, 1.0));
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), highlight * highlight_strength);
}
