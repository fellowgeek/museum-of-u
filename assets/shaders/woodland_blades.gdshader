shader_type spatial;
render_mode cull_disabled;

uniform float wind = .08;
uniform float fade_start = 23.;
varying float tip;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	// Scale distant detail down before its spatial batch is culled.
	float distance_m = distance(origin,MAIN_CAM_INV_VIEW_MATRIX[3].xyz);
	float visible = 1. - smoothstep(fade_start,fade_start+9.,distance_m);
	float phase = origin.x*.63 + origin.z*(TAU/42.);
	float gust = sin(TIME*1.37 + phase + VERTEX.z) + .34*sin(TIME*2.35 + phase*2.);
	tip = COLOR.a;
	float tone = fract(dot(MODEL_MATRIX[0].xz,vec2(54.2,17.9)));
	COLOR.rgb *= mix(vec3(.65,.78,.83),vec3(1.23,1.14,.85),tone);
	VERTEX.xz += vec2(1.,.39)*wind*gust*VERTEX.y*tip;
	VERTEX *= visible;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	AO = .38 + .62*tip;
	BACKLIGHT = ALBEDO*vec3(.64,.53,.30)*tip;
	ROUGHNESS = .87;
	SPECULAR = .12;
}
