shader_type spatial;
render_mode cull_disabled, diffuse_toon, depth_draw_always;

uniform sampler2D refraction:source_color,repeat_enable;
uniform float offset:hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float is_refrat_effect:hint_range(0.0, 1.0, 0.01) = 0.25;
uniform float iridescence_value :hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float pin_light :hint_range(0.0, 1.0, 0.01) = 0.1;
uniform float rim_glow :hint_range(0.0, 100.0, 0.1) = 10.0;
uniform float rim_tint :hint_range(0.0, 1.0, 0.01) = 0.01;
uniform float roughness :hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float specular :hint_range(0.0, 1.0, 0.01) = 0.5;
uniform vec3 color_low  :source_color = vec3(0.0,0.6,0.0);
uniform vec3 color_mid  :source_color = vec3(0.0,1.0,0.0);
uniform vec3 color_high :source_color = vec3(1.0,1.0,0.0);

vec3 pin_light_mix(vec3 color, vec3 blend_value, float opacity) {
	vec3 cutoff = step(0.5, blend_value);
	vec3 mixed_light = cutoff * max (color - 0.5, blend_value);
	mixed_light += (1.0 - cutoff) * min(2.0 * color, blend_value);
	
	return mix(color, mixed_light, opacity);
	}

void fragment() {
	float view_tangent  = dot(-TANGENT, VIEW);
	float view_binormal = dot(BINORMAL, VIEW);
	float view_normal   = dot(NORMAL  , VIEW);
	vec3 view_tangent_space = vec3(view_tangent, view_binormal, view_normal);
	view_tangent_space = normalize(view_tangent_space);
	
	vec2 uv_tangent_offset =  view_tangent_space.xy * offset;
	vec2 uv_pin_offset     =  view_tangent_space.xy * offset * 0.5;

	float t = texture(refraction, UV + uv_tangent_offset).r;
	vec2 uv_distorted = t - uv_tangent_offset;
	
	vec4 albedo = texture(refraction, uv_distorted * is_refrat_effect);

	//albedo *= view_normal ;
	
	float ramp_1 = clamp(t, 0.0, 0.5) * 2.0;
	float ramp_2 = (clamp(t, 0.5, 1.0) - 0.5) * 2.0;
	vec3 color_seteped = mix(color_low, color_mid, ramp_1);
	color_seteped = mix(color_seteped, color_high, ramp_2);
	albedo.rgb *= color_seteped;
	
	vec3 iridescence_offset = texture(refraction, UV + uv_pin_offset).rgb;
	vec3 iridescence_color  = 1.0 - abs(fract(iridescence_offset + view_tangent_space) * 2.0) * iridescence_value;
	
	ALBEDO = pin_light_mix(albedo.rgb, iridescence_color, pin_light) ;
	
	RIM = rim_glow;
	RIM_TINT = rim_tint;
	SPECULAR = specular;
	ROUGHNESS = roughness;

	
	float frensel = pow(max( view_normal, 0.0), 2.0);
	ALPHA = 1.0 - frensel * 0.5;
	

	
}
