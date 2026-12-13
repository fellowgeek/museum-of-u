shader_type spatial;
varying vec2 metres;
uniform bool fans = true;
uniform float sky_visibility = 1.;
void vertex() { metres = VERTEX.xz; }
void fragment() {
	vec2 p = metres-vec2(18.,-48.);
	float row = floor(p.y/.78);
	vec2 cell = vec2(fract(p.x/1.1+.5*mod(row,2.))-.5,fract(p.y/.78));
	float fan = length(vec2(cell.x*1.45,cell.y));
	float ring = abs(fract(fan*3.)-.5);
	float pattern = 1.-smoothstep(.025,.065+fwidth(fan)*3.,ring);
	float weave = sin(p.x*201.)*sin(p.y*164.);
	weave *= 1.-smoothstep(.001,.025,length(fwidth(p)));
	vec3 wool = mix(vec3(.037,.013,.022),vec3(.085,.043,.038),pattern*.46);
	if (!fans) {
		float warp = sin(metres.x*29.4+sin(metres.y*3.8)) * cos(metres.y*19.);
		float aisle = abs(abs(mod(metres.x+7.38,5.90)-2.95)-.48);
		float piping = 1.-smoothstep(.004,.011+fwidth(aisle),aisle);
		wool = mix(vec3(.021,.044,.046)*(1.+.036*warp),vec3(.16,.12,.075),piping*.63);
	}
	ALBEDO = wool * (1.+weave*.08);
	ROUGHNESS = .96;
	AO = sky_visibility;
	SPECULAR = .16;
}
