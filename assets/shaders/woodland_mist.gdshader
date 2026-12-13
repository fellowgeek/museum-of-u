shader_type fog;
uniform float strength = 0.0;
uniform vec3 eye;
// Low banks soften the distance. Their density falls away below the crowns.
void fog() {
	vec3 p = UVW * SIZE;
	float edge = smoothstep(0.,6.,-SDF);
	float banks = .5+.28*sin(p.x*.19+p.z*.12+TIME*.032)+.17*sin(p.z*.29-p.x*.091-TIME*.024);
	float height = 1.-smoothstep(1.85,8.8,p.y-banks*1.4);
	float distance_fade = smoothstep(1.8,11.,distance(WORLD_POSITION,eye));
	DENSITY = strength * .020 * edge * height * (.28+.72*banks) * distance_fade;
	ALBEDO = vec3(.74,.83,.86);
}
