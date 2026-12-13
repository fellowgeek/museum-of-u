shader_type spatial;
uniform sampler2D wall_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D floor_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D floor_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D floor_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D runoff_mask : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 cement : source_color = vec4(.69,.68,.64,1.0);
// Floor, exposed lip, lip rise per metre of Z, and Z at the start of the lip.
uniform vec4 weather_section = vec4(-7.5,.46,0.0,0.0);
uniform float weathering : hint_range(0.,1.) = .9;
uniform float sky_visibility = 1.;
varying vec2 metres;
varying vec3 site;
varying float walking_face;

void vertex() {
	bool horizontal = abs(NORMAL.y) > .70;
	walking_face = NORMAL.y;
	site = VERTEX;
	TANGENT = horizontal ? normalize(vec3(1.,0.,0.) - NORMAL*NORMAL.x) : normalize(cross(vec3(0.,1.,0.),NORMAL));
	BINORMAL = normalize(cross(NORMAL,TANGENT));
	// Horizontal landings and inclined decks share their print at the joint.
	metres = horizontal ? VERTEX.xz : vec2(dot(VERTEX,TANGENT),-VERTEX.y);
}

float grain_hash(vec2 cell) {
	vec3 h = fract(vec3(cell.xyx)*vec3(.1031,.11369,.13787));
	h += dot(h,h.yzx+19.19);
	return fract((h.x+h.y)*h.z);
}

float mottling(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = fract(p);
	t = t*t*(3.-2.*t);
	return mix(mix(grain_hash(cell),grain_hash(cell+vec2(1,0)),t.x),
		mix(grain_hash(cell+vec2(0,1)),grain_hash(cell+vec2(1)),t.x),t.y);
}

float wall_deposits(vec3 p) {
	float along = p.x+p.z;
	float corner = mottling(p.xz*.17+vec2(5.1,11.6));
	float lip = weather_section.y+weather_section.z*(p.z-weather_section.w);
	float below = max(lip-p.y,0.);
	float reach = mix(1.15,3.8,corner);
	// Fold the horizontal coordinate so the authored mask never wraps at a hard edge.
	float u = 1.-abs(2.*fract(along/16.7+.31+weather_section.y*.163)-1.);
	float mask = texture(runoff_mask,vec2(.02+.96*u,clamp(below/reach,.001,.996))).r;
	float wet_span = smoothstep(.18,.69,mottling(vec2(along*.13,weather_section.y*.81+6.3)));
	float runoff = smoothstep(.055,.75,1.-mask)*mix(.21,1.,wet_span)*mix(.52,1.,corner)*(1.-smoothstep(.78,1.,below/reach));
	float smudge = mottling(vec2(along*.48,p.y*.89)+vec2(18.,-7.3));
	float scatter = mottling(vec2(along*1.7,p.y*1.21));
	float toe = max(0.,p.y-weather_section.x);
	float damp = (1.-smoothstep(.03,.28+.93*corner,toe))*smoothstep(.30,.78,smudge+.17*scatter);
	float bloom = smoothstep(.56,.91,smudge+.08*scatter)*(.15+.31*corner);
	return clamp(runoff*.95+damp*.66+bloom,0.,.96)*weathering;
}

void fragment() {
	vec3 response;
	if (walking_face > .70) {
		vec2 uv = metres / 2.0;
		vec3 color = texture(floor_color,uv).rgb;
		float wear = dot(color,vec3(.2126,.7152,.0722));
		// A neutral cement finish preserves the trowel and wear in the floor scan.
		vec2 distance_to_pour = abs(fract(metres/6.+.5)-.5)*6.;
		vec2 aa = max(fwidth(metres),vec2(.0001));
		vec2 cut = (1.-smoothstep(vec2(.0015),.003+aa,distance_to_pour))*min(vec2(1.),.005/aa);
		float mineral = mottling(site.xz*.25+vec2(7.,9.))+.27*mottling(site.xz*.83);
		float damp = smoothstep(.40,.94,mineral)*weathering;
		ALBEDO = cement.rgb * vec3(.91,.92,.91) * clamp(.61+7.5*wear,.64,1.42)
			* mix(vec3(1.),vec3(.47,.46,.43),damp) * (1.-.22*max(cut.x,cut.y));
		NORMAL_MAP = texture(floor_normal,uv).rgb;
		NORMAL_MAP_DEPTH = .36;
		response = texture(floor_arm,uv).rgb;
		ROUGHNESS = clamp(.28+.50*response.g-.13*damp,.38,.80);
	} else {
		// The photographed formwork contains the tie holes, pores and shutter joints.
		vec2 uv = metres / 2.7;
		vec3 color = texture(wall_color,uv).rgb;
		float value = dot(color,vec3(.2126,.7152,.0722));
		vec3 cast = mix(vec3(value),color,.52);
		ALBEDO = cement.rgb * clamp(1.+(cast/.32-1.)*1.15,vec3(.40),vec3(1.65));
		float deposits = abs(walking_face)<.70 ? wall_deposits(site) : 0.;
		ALBEDO *= mix(vec3(1.),vec3(.11,.125,.12),deposits);
		NORMAL_MAP = texture(wall_normal,uv).rgb;
		NORMAL_MAP_DEPTH = .68;
		response = texture(wall_arm,uv).rgb;
		ROUGHNESS = clamp(.28+.61*response.g+.10*deposits,.54,.95);
	}
	AO = mix(1.,response.r,.55)*sky_visibility;
	SPECULAR = .32;
}
