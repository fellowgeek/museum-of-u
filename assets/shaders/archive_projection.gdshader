shader_type spatial;
render_mode unshaded;
uniform sampler2D photograph : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D previous : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float screen_ratio = 1.66667;
uniform float dissolve : hint_range(0.,1.) = 1.0;
vec3 project_print(sampler2D image, vec2 uv) {
	vec2 size = vec2(textureSize(image,0));
	float ratio = screen_ratio/(size.x/max(size.y,1.0));
	vec2 picture = (uv-.5)*vec2(max(ratio,1.),max(1./ratio,1.))+.5;
	vec2 edge = min(picture,1.-picture);
	float gate = smoothstep(0.,.004,min(edge.x,edge.y));
	return mix(vec3(.0035,.0031,.0027),texture(image,picture).rgb+vec3(.004,.003,.0015),gate);
}
void fragment() {
	vec3 still = project_print(photograph,UV);
	if (dissolve < 1.) { still = mix(project_print(previous,UV),still,dissolve); }
	float light = (1.0-.24*dot(UV-.5,UV-.5))*(.996+.004*sin(TIME*19.0));
	ALBEDO = still*light;
}
