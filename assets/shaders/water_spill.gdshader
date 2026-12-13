shader_type spatial;
render_mode cull_disabled;

void vertex() {
	// The sheet narrows as it accelerates. Its lip stays attached to the spout.
	VERTEX.z += .006*UV.y*sin(17.*UV.y - TIME*8.);
}

void fragment() {
	float t = TIME;
	float down = UV.y*UV.y;
	float across = UV.x+.021*sin(9.*UV.y-t*3.2)*UV.y;
	float edge = min(across,1.-across);
	float stream = sin(37.*across+1.4*sin(8.*UV.y-t*6.4));
	float threads = sin(89.*across+.94*sin(24.*UV.y-t*13.+stream));
	float beads = pow(.5+.5*sin(35.*UV.y-21.*t+3.*stream+threads),4.);
	float air = smoothstep(.53,1.,UV.y)*(.23+.64*beads);
	float ridge = 1.-smoothstep(.0,.073,edge);
	float sparkle = pow(max(0.,.72*stream+.28*threads),5.);
	float silver = clamp(.21+.48*sparkle+.33*ridge+air,0.,1.);
	ALBEDO = mix(vec3(.071,.17,.18),vec3(.82,.91,.96),silver);
	EMISSION = vec3(.24,.28,.31)*(sparkle+.76*air+ridge*.33);
	NORMAL_MAP = normalize(vec3(.26*stream+.12*threads,.13*cos(17.*UV.y-t*9.),1.))*.5+.5;
	ROUGHNESS = .083+.18*air;
	SPECULAR = .38;
	ALPHA = smoothstep(-.012,.027,edge)*min(.94,.43+.42*silver+.12*down);
}
