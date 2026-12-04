shader_type canvas_item;
uniform float ambient_light: hint_range(0.0, 1.0) = 0.12;
uniform vec4 light_color: source_color = vec4(1.0);
uniform vec4 base_color: source_color = vec4(0.45, 0.4, 0.35, 1.0);
uniform vec3 light_position = vec3(-500.0, -500.0, 350.0);
uniform float lod: hint_range(0.0, 6.0) = 0.0;

uniform sampler2D asteroid_texture_combined: repeat_disable, filter_linear_mipmap;
uniform sampler2D asteroid_texture_normal: hint_normal, repeat_disable, filter_linear_mipmap;

uniform float specular_intensity: hint_range(0.0, 1.0) = 0.5;
uniform float rougness_value: hint_range(-1.0, 1.0) = 0.0;
uniform float metalness_value: hint_range(-1.0, 1.0) = 0.0;
uniform float ambient_occlusion_strength: hint_range(0.0, 1.0) = 0.2;
uniform float brightness: hint_range(1.0, 5.0) = 1.0;

varying vec4 modulate;
varying vec4 color;
varying vec2 local_position;
varying float occlusion;
varying float roughness;
varying float metalness;

vec3 light_normal(vec3 light_vec, vec3 normal, vec3 radiance) {
	float cNdotL = max(0.0, dot(normal, light_vec));
	vec3 view = vec3(0.0, 0.0, 1.0);
	vec3 half_vec = (view + light_vec) / max(length(view + light_vec), 0.0001);

	float cNdotV = max(dot(normal, view), 0.0);
	float cNdotH = max(dot(normal, half_vec), 0.0);
	float shininess = clamp(2.0 / max(pow(roughness, 4.0), 0.0001) - 2.0, 1.0, 8192.0);
	float blinn = pow(cNdotH, shininess);
	blinn *= (shininess + 8.0) * (1.0 / (8.0 * PI));

	float s = (blinn) / max(4.0 * cNdotV * cNdotL, 0.75) * specular_intensity;
	vec3 reflectance = mix(vec3(0.04) * modulate.rgb, color.rgb, metalness);
	vec3 specular = reflectance * s * cNdotL;
	vec3 diffuse = color.rgb * (1.0 - metalness) * cNdotL;
	return (specular + diffuse) * radiance;
}

void vertex() {
	modulate = COLOR.rgba;
	local_position = VERTEX;
}

void fragment() {
	vec3 light_direction = light_position - vec3(local_position, 0.0);
	light_direction /= max(length(light_direction), 0.0001);

	vec4 normal_sample = textureLod(asteroid_texture_normal, UV, lod);

	normal_sample.r = 1.0 - normal_sample.r;
	NORMAL_MAP = normal_sample.rgb;
	vec3 normal_pas = normal_sample.rgb * 2.0 - 1.0;
	normal_pas /= max(length(normal_pas), 0.0001);
	normal_pas.y = -normal_pas.y;

	vec4 combined = textureLod(asteroid_texture_combined, UV, lod);
	roughness = clamp(combined.r + rougness_value, 0.0, 1.0);
	metalness = clamp(combined.g + metalness_value, 0.0, 1.0);
	occlusion = mix(1.0, combined.b, ambient_occlusion_strength);
	color = base_color * modulate;
	color.rgb *= brightness;
	color.a *= normal_sample.a;

	vec3 ambient = color.rgb * (1.0 - metalness) * ambient_light;
	COLOR.rgb = (light_normal(light_direction, normal_pas, light_color.rgb) + ambient) * occlusion;
	COLOR.a   = color.a;
}
void light() {
	LIGHT = vec4(light_normal(LIGHT_DIRECTION, NORMAL, LIGHT_COLOR.rgb * LIGHT_ENERGY) * occlusion, LIGHT_COLOR.a);
}
