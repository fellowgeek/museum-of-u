shader_type spatial;
render_mode cull_disabled;
uniform vec4 dye : source_color = vec4(.36,.09,.13,1.);
uniform vec2 span = vec2(2.,4.);
uniform float sky_visibility = 1.;
varying vec2 cloth;
void vertex() {
	cloth = UV*span;
	float pleats = max(3.,round(span.x/.285));
	float phase = TAU*(UV.x*pleats + .065*UV.y*sin(UV.x*4.8));
	float depth = .074 + .045*UV.y;
	VERTEX.z += depth*(1.+cos(phase)) + .012*sin(phase*2.);
	float slope = (-depth*sin(phase)+.024*cos(phase*2.))*TAU*pleats/span.x;
	NORMAL = normalize(vec3(-slope,0.,1.));
}
void fragment() {
	AO = sky_visibility;
	float nap = sin(cloth.y*126.)*.023 + sin(cloth.x*89.+sin(cloth.y*4.))*.016;
	nap *= 1.-smoothstep(.002,.024,length(fwidth(cloth)));
	float grazing = pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.);
	float hem = 1.-smoothstep(.004,.012,abs(span.y-cloth.y-.075));
	ALBEDO = dye.rgb*(.68+nap+grazing*.84+hem*.18);
	ROUGHNESS = .89;
	RIM = .27;
	RIM_TINT = .73;
}
