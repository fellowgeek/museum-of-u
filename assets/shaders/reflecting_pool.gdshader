shader_type spatial;
render_mode specular_schlick_ggx;

uniform sampler2D basin_stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D court_view : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 half_extent = vec2(4.3, 1.5);
uniform vec2 impact = vec2(-3.68, 0.0);
varying vec2 pool_position;
varying mat3 basin_to_view;

// Wave height in metres and its partial derivatives. Keep refraction,
// reflected rays and the displaced surface on the same wave field.
vec3 swell(vec2 p, vec2 k, float phase, float amplitude) {
	float u = dot(k,p)+phase;
	return amplitude * vec3(sin(u),k*cos(u));
}

vec3 waves(vec2 p, float t) {
	vec2 d = p-impact;
	float r = max(length(d),.001);
	float ring = 25.*r - 7.5*t + .32*sin(2.2*t);
	float wake = 39.*r - 11.*t;
	float envelope = .0058*exp(-1.24*r);
	float ripple = sin(ring)+.31*sin(wake);
	float slope = 25.*cos(ring)+12.09*cos(wake)-1.24*ripple;
	vec3 result = envelope*vec3(ripple,slope*d/r);
	result += swell(p,vec2(2.7,4.9),-1.35*t+.4*sin(t*.18),.0032);
	result += swell(p,vec2(-7.6,3.4),1.72*t,.0017);
	result += swell(p,vec2(5.3,14.6),-2.14*t,.00064);
	result += swell(p,vec2(-21.7,-8.1),-2.94*t,.00038);
	vec2 lip = exp(-max(half_extent-abs(p),vec2(0.))*94.);
	return result + vec3(.0021*(lip.x+lip.y),.1974*sign(p)*lip);
}

void vertex() {
	pool_position = VERTEX.xz;
	VERTEX.y += waves(pool_position,TIME).x;
	basin_to_view = mat3(MODELVIEW_MATRIX);
}

float bubbles(vec2 p, float t) {
	// Distort the bubbles away from the lip, then break up each pocket of air.
	vec2 flow = p*vec2(1.,.81);
	flow *= 1. + .09*sin(length(flow)*35.-t*6.);
	vec2 cells = (flow-vec2(.075*t,0.))*51.;
	vec2 id = floor(cells);
	vec2 seed = fract(sin(vec2(dot(id,vec2(13.,47.)),dot(id,vec2(93.,7.))))*837.2);
	float radius = .075+.27*seed.y;
	float dist = length(fract(cells)-.5-(seed-.5)*.49);
	float aa = clamp(fwidth(dist),.04,.28);
	float bead = 1.-smoothstep(radius-aa,radius+aa,dist);
	float burst = smoothstep(.11,.72,seed.x+.27*sin(t*5.+seed.y*TAU));
	float patch = 1.-smoothstep(.034,.29,length(flow)+.036*sin(cells.y*1.3+t*4.));
	return patch*(.24+.76*bead*burst);
}

void fragment() {
	vec2 p = pool_position;
	vec3 field = waves(p,TIME);
	vec3 n = normalize(vec3(-field.y,1.,-field.z));
	vec3 eye = normalize(transpose(basin_to_view)*VIEW);
	vec3 through = refract(-eye,n,1./1.333);
	vec2 edge = half_extent-abs(p);
	float border = min(edge.x,edge.y);
	// Intersect the submerged walls before the slate bottom at grazing angles.
	vec2 to_wall = (half_extent-sign(through.xz)*p)/max(abs(through.xz),vec2(.0001));
	float bottom = (.36+field.x)/max(-through.y,.20);
	float path = min(bottom,min(to_wall.x,to_wall.y));
	vec2 bed = p + path*through.xz;
	vec3 slate = texture(basin_stone,bed*.85).rgb;
	float grey = dot(slate,vec3(.2126,.7152,.0722));
	vec3 stone = mix(slate,grey*vec3(.78,1.,1.04),.78);
	float wall = 1.-smoothstep(-.022,.0,path-bottom);
	stone = mix(stone,vec3(.27,.28,.25)*(.65+grey),wall);
	vec2 light = bed + .06*sin(bed.yx*6.4+TIME*.85);
	float focus = sin(dot(light,vec2(11.2,5.4))-TIME*1.03)+sin(dot(light,vec2(-6.4,9.2))+TIME*.73);
	float caustic = pow(max(0.,1.-abs(focus)),6.);
	vec3 transmission = exp(-vec3(3.45,1.54,1.09)*path);
	vec3 scatter = vec3(.016,.069,.076);
	float foam = bubbles(p-impact,TIME);
	vec3 bed_light = stone*transmission*(.73+.67*caustic)+scatter*(1.-transmission);
	ALBEDO = mix(bed_light,vec3(.76,.88,.85),foam);
	AO = .50+.50*smoothstep(0.,.135,border);
	NORMAL = normalize(basin_to_view*n);

	// Project the court panorama in local space for rays leaving the screen
	// and for stereo. Godot supplies the view-dependent screen-space detail.
	vec3 reflected = reflect(-eye,n);
	vec3 origin = vec3(p.x,field.x-.12,p.y);
	vec3 boundary = mix(vec3(-13.,-3.,-10.),vec3(13.,9.,10.),step(vec3(0.),reflected));
	vec3 hit = abs(boundary-origin)/max(abs(reflected),vec3(.0001));
	vec3 direction = normalize(origin+reflected*min(hit.x,min(hit.y,hit.z)));
	vec2 pano = vec2(atan(direction.z,direction.x)/TAU+.5,acos(clamp(direction.y,-1.,1.))/PI);
	float turbulence = exp(-2.*length(p-impact));
	vec3 reflection = textureLod(court_view,pano,.32+1.4*turbulence).rgb;
	RADIANCE = vec4(reflection*(1.25+reflection*.76),1.);
	SPECULAR = .35;
	ROUGHNESS = .063+.12*turbulence+.28*foam;
}
