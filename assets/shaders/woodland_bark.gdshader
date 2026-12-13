shader_type spatial;
render_mode cull_disabled;

uniform sampler2D bark : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 stem;

void vertex() {
	stem = VERTEX;
}

void fragment() {
	vec3 wood = texture(bark,UV).rgb;
	vec3 patina = texture(moss,vec2(stem.x+.63*stem.z,stem.y)*.76).rgb;
	float root = 1.-smoothstep(.12,1.12,stem.y + .28*sin(6.*stem.x + 4.*stem.z));
	float soft = smoothstep(.085,.29,patina.g)*root;
	// A broken band of moss wraps the shaded root flare, with dry bark above.
	ALBEDO = mix(wood*(1.-root*.32),patina*vec3(.49,.64,.32),soft*.71);
	NORMAL_MAP = texture(relief,UV).rgb;
	NORMAL_MAP_DEPTH = .73;
	SPECULAR = .16;
	ROUGHNESS = .92;
	AO = 1.-root*.34;
}
