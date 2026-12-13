shader_type spatial;
uniform vec4 wool : source_color = vec4(.18,.32,.34,1.0);
uniform vec4 binding : source_color = vec4(.69,.49,.31,1.0);
void fragment() {
	vec2 m = (UV-.5)*vec2(4.2,3.0);
	float hem = min(2.10-abs(m.x),1.50-abs(m.y));
	float stripe = (1.0-smoothstep(.006,.016,abs(hem-.095))) + .62*(1.0-smoothstep(.006,.016,abs(hem-.165)));
	vec2 yarn = m*115.0;
	float fibers = sin(yarn.x*TAU)*cos(yarn.y*PI);
	fibers *= 1.0-smoothstep(.12,.5,max(fwidth(yarn.x),fwidth(yarn.y)));
	float slub = sin(m.y*25.0+sin(m.x*4.0))*.5+sin(m.y*61.0)*.25;
	ALBEDO = mix(wool.rgb*(.96+.075*fibers+.038*slub),binding.rgb,clamp(stripe,0.0,1.0)*.8);
	ROUGHNESS = .98;
}
