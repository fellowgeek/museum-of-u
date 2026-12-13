shader_type spatial;
uniform sampler2D grains : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec2 p;
void vertex() { p = VERTEX.xz; }
void fragment() {
	float grit = texture(grains,p*1.25).g;
	// Parallel furrows bend around the stone and the tree root collar.
	vec2 around_stone = (p-vec2(-8.08,-63.76))*vec2(.94,1.0);
	float contour = length(around_stone) + .16 * sin(p.y*.72) + .10 * sin(p.x*.47);
	float wave = contour*62.;
	float groove = sin(wave)*(1.-smoothstep(.32,2.8,fwidth(wave)));
	float root_distance = length(p-vec2(-6.42,-61.28));
	float contact = smoothstep(.10, .79, min(root_distance, length(around_stone)*1.18));
	ALBEDO = vec3(.66,.61,.50)*(.63+.56*grit+.075*groove)*mix(.53,1.0,contact);
	ROUGHNESS = .89;
	SPECULAR = .20;
}
