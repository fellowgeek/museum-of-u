shader_type spatial;

uniform sampler2D leaf_litter : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D litter_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D meadow : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D meadow_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D limestone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D planting : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform vec4 planting_bounds;
uniform vec4 court;
uniform vec2 pool_center;
uniform vec2 pool_extent;
uniform vec2 glade;
uniform float glade_radius;
uniform float deep_woods_x;

float luminance(vec3 c) {
	return dot(c,vec3(.27,.58,.15));
}

void fragment() {
	vec2 p = UV;
	float shelter = texture(planting,(p-planting_bounds.xy)/max(planting_bounds.zw,vec2(1.))).r;
	vec3 litter = texture(leaf_litter, p / 2.7).rgb;
	vec3 grass = texture(meadow, p / 2.35).rgb;
	// Low frequencies select colonies, the individual leaves break their edges.
	float mottling = luminance(texture(leaf_litter, p.yx / 12.4).rgb);
	float patch = .47 + .25*sin(p.x*.61 + sin(p.y*.49)*1.7)*cos(p.y*.35-p.x*.23);
	float woods = smoothstep(deep_woods_x-4.,deep_woods_x+7.,p.x);
	float cover = smoothstep(.19,.63,patch + .65*mottling - .9*luminance(litter) - .33*woods - .65*shelter);
	vec3 green = grass * vec3(.65,.86,.57);
	vec3 earth = mix(litter * vec3(.70,.71,.55),green,cover);
	earth *= (.82 + .45*mottling) * (1. - .50*shelter);
	vec3 ground_n = mix(texture(litter_normal,p/2.7).rgb,texture(meadow_normal,p/2.35).rgb,cover);

	float verge = 1. - abs(COLOR.r*2. - 1.);
	float trail = smoothstep(.07,.79,COLOR.r + verge * (mottling*.76 - luminance(litter)*1.55 - .06));
	vec3 grains = texture(gravel, p / 2.25).rgb;
	vec3 path = mix(grains,vec3(luminance(grains)),.45) * vec3(1.14,1.08,.97);
	path *= 1. - .28*verge;
	ground_n = mix(ground_n,texture(gravel_normal,p/2.25).rgb,trail);

	vec2 edge = min(p - court.xy, court.zw - p);
	float radial = length(p-glade);
	float paving = max(smoothstep(-.015,.015,min(edge.x,edge.y)),1.-smoothstep(glade_radius-.015,glade_radius+.015,radial));
	vec2 size = vec2(1.18,.64);
	vec2 stones = p / size;
	stones.x += mod(floor(stones.y),2.)*.5;
	vec2 joint = (.5-abs(fract(stones)-.5))*size;
	float line = min(joint.x,joint.y);
	float aa = max(.0015,.5*fwidth(line));
	float mortar = smoothstep(.002-aa,.007+aa,line);
	float variation = fract(sin(dot(floor(stones),vec2(53.7,91.3)))*411.2);
	vec2 slab_uv = p/1.9 + variation;
	vec3 stone = textureGrad(limestone,slab_uv,dFdx(p)/1.9,dFdy(p)/1.9).rgb;
	vec3 slab_n = textureGrad(stone_normal,slab_uv,dFdx(p)/1.9,dFdy(p)/1.9).rgb;
	vec2 bevel = (joint.x < joint.y ? vec2(sign(.5-fract(stones.x)),0.) : vec2(0.,sign(.5-fract(stones.y))));
	slab_n.xy -= bevel * .23 * mortar * (1.-smoothstep(.006,.014,line));
	float wet = 1.-smoothstep(.0,.42,length(max(abs(p-pool_center)-pool_extent,vec2(0.)))+mottling*.18);
	vec3 tiles = mix(vec3(.12,.105,.075),stone * vec3(1.04,.94,.80) * (.87+variation*.22) + .052,mortar);
	float rim = 1.0 - smoothstep(.07,.115,abs(radial-glade_radius+.17));
	tiles *= (1.-rim*.29)*(1.-wet*.38);
	ALBEDO = mix(mix(earth,path,trail),tiles,paving);
	NORMAL_MAP = mix(ground_n,slab_n,paving);
	NORMAL_MAP_DEPTH = mix(.83,.48,paving);
	ROUGHNESS = mix(.94,mix(.83,.42,wet),paving);
	SPECULAR = .26;
	AO = 1. - .49*shelter;
}
