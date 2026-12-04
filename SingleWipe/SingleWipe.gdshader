shader_type canvas_item;

uniform float position : hint_range(0.0, 1.0) = 0.5;
uniform float size     : hint_range(0.0, 1.0) = 0.05;
uniform float angle    : hint_range(0.0, 6.28319) = 0.0;

void fragment() {
	float rotated = (UV.x-0.5) * cos(angle) - (UV.y-0.5) * sin(angle); 
	float ratio = abs(cos(angle)) + abs(sin(angle));
	float progress = (position - 0.5) * ratio - size * (1.0 - position);
	float position = smoothstep(progress, progress + size, rotated);
	COLOR.a = mix(0.0, 1.0, 1.0-pos);
}
