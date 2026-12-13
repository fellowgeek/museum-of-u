shader_type spatial;

uniform sampler2D aggregate : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pores : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 center;
uniform vec2 half_extent;
varying vec3 stone;
varying vec3 face;

void vertex() {
	stone = VERTEX - vec3(center.x,0.,center.y);
	face = NORMAL;
}

void fragment() {
	vec2 edge = abs(stone.xz) - half_extent;
	vec2 uv = abs(face.y) > .5 ? stone.xz : vec2(stone.x + stone.z, -stone.y);
	vec3 sand = texture(aggregate,uv*.93).rgb;
	vec3 grain = texture(aggregate,uv*3.8).rgb;
	// Splash dampens the inner lip. Keep the outward face dry above its foot.
	float inner = 1.-smoothstep(.0,.20,max(edge.x,edge.y));
	float tide = .375 + .035*(grain.g-.25)+.014*sin(uv.x*5.);
	float wet = (1.-smoothstep(tide-.012,tide+.016,stone.y))*inner;
	wet += .43*(1.-smoothstep(.0,.064,stone.y));
	float worn = smoothstep(.424,.44,stone.y);
	ALBEDO = (sand*.71+grain*.29)*mix(vec3(.76,.73,.65),vec3(.35,.39,.36),wet)*(1.+.20*worn);
	vec3 detail = texture(pores,uv*.93).xyz*2.-1.;
	vec3 along = abs(face.x)>.5 ? vec3(0.,0.,1.) : vec3(1.,0.,0.);
	vec3 down = abs(face.y)>.5 ? vec3(0.,0.,1.) : vec3(0.,-1.,0.);
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX*MODEL_MATRIX)*(along*detail.x-down*detail.y)*.49);
	ROUGHNESS = mix(.83,.32,wet);
	SPECULAR = mix(.26,.41,wet);
	AO = .67+.33*smoothstep(0.,.14,stone.y);
}
