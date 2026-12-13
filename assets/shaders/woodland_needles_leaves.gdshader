shader_type spatial;
render_mode cull_disabled;
#include "res://assets/shaders/woodland_wind.gdshaderinc"

uniform sampler2D spray : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float amplitude = .052;
uniform bool conifer = false;
uniform bool understory = false;
uniform vec3 pigment = vec3(1.);
varying vec3 tint;
varying float exposure;

void vertex() {
	// Use the planted rotation, independent of camera motion and origin rebasing.
	float tree = fract(dot(MODEL_MATRIX[0].xz, vec2(63.2,18.7)));
	float cluster = sin(VERTEX.x*2.1 + VERTEX.z*1.35 + sin(VERTEX.y*3.3));
	float gold = smoothstep(.59,1.,tree+.11*cluster);
	tint = mix(vec3(.73,.91,.81),vec3(1.53,1.02,.50),gold * (conifer ? .32 : 1.));
	if (understory) {
		exposure = smoothstep(.0,.36,VERTEX.y);
		float breeze = sin(TIME*1.37 + MODEL_MATRIX[3].x*.63 + MODEL_MATRIX[3].z*(TAU/42.) + VERTEX.z);
		VERTEX.xz += vec2(1.,.39) * amplitude * breeze * VERTEX.y * exposure;
	} else {
		exposure = .23+.77*smoothstep(.35,conifer ? 12. : 8.,VERTEX.y);
		VERTEX += woodland_sway(VERTEX,MODEL_MATRIX,TIME,amplitude);
	}
	tint *= pigment * (.57+.53*exposure+.085*cluster);
}

void fragment() {
	vec4 leaf = texture(spray, UV);
	ALBEDO = leaf.rgb * tint;
	BACKLIGHT = ALBEDO * vec3(1.,.90,.57) * (conifer ? .36 : .67);
	AO = .61 + .39*exposure;
	ROUGHNESS = .84;
	SPECULAR = .18;
	ALPHA = leaf.a;
	ALPHA_SCISSOR_THRESHOLD = .33;
}
