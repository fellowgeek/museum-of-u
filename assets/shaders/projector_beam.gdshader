shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform vec3 lens;
uniform vec3 gate;
uniform vec2 half_size;
uniform vec4 lamp_tint : source_color = vec4(1.0);
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D slide : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D previous_slide : source_color, filter_linear_mipmap, repeat_disable;
uniform float dissolve = 1.0;
varying vec3 exit_point;
varying vec3 eye;

void vertex() {
	exit_point = VERTEX;
	eye = (inverse(MODELVIEW_MATRIX)*vec4(0.,0.,0.,1.)).xyz;
}

// Clip a viewing ray to one of the lamp frustum's six inward half-spaces.
vec2 clip_ray(vec2 span, float at, float slope) {
	if (abs(slope) < .00001) { return at < 0.0 ? vec2(1.0,0.0) : span; }
	float crossing = -at/slope;
	if (slope > 0.) { span.x = max(span.x,crossing); }
	else { span.y = min(span.y,crossing); }
	return span;
}

// Defocus the photograph in the air. Dark screen borders transmit only the
// residual light of the gate. The screen itself still uses the sharp image.
vec3 transmitted(sampler2D film, vec2 gate_uv) {
	vec2 pixels = vec2(textureSize(film,0));
	float ratio = (half_size.x/half_size.y) / (pixels.x/pixels.y);
	vec2 uv = .5 + gate_uv*vec2(max(1.,ratio),-max(1.,1./ratio))*.5;
	float border = min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
	return textureLod(film,clamp(uv,.0,1.), max(0.,log2(max(pixels.x,pixels.y))-3.5)).rgb * smoothstep(-.045,.045,border);
}

void fragment() {
	vec3 ray = normalize(exit_point-eye);
	float depth = lens.z-gate.z;
	float z = (lens.z-eye.z)/depth;
	float dz = -ray.z/depth;
	vec2 offset = eye.xy-mix(lens.xy,gate.xy,z);
	vec2 slope = ray.xy-(gate.xy-lens.xy)*dz;
	// The back face can lie behind a seat or a person standing in the shaft.
	// Integrate only the air in front of the nearest opaque surface.
	float depth_sample = textureLod(scene_depth,SCREEN_UV,0.).r;
	float clip_z = mix(CLIP_SPACE_FAR,1.,depth_sample);
	vec4 opaque = INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,clip_z,1.);
	float visible_distance = length(opaque.xyz)/max(abs(opaque.w),.00001);
	vec2 span = vec2(0.,min(length(exit_point-eye),visible_distance));
	span = clip_ray(span,z,dz);
	span = clip_ray(span,1.-z,-dz);
	span = clip_ray(span,half_size.x*z-offset.x,half_size.x*dz-slope.x);
	span = clip_ray(span,half_size.x*z+offset.x,half_size.x*dz+slope.x);
	span = clip_ray(span,half_size.y*z-offset.y,half_size.y*dz-slope.y);
	span = clip_ray(span,half_size.y*z+offset.y,half_size.y*dz+slope.y);
	if (span.y <= span.x) { discard; }
	float interval = (span.y-span.x)/6.;
	float haze = 0.;
	vec3 film_light = vec3(0.);
	for (int i=0; i<6; i++) {
		float t = span.x + (float(i)+.5)*interval;
		float axial = max(.002,z+t*dz);
		vec2 uv = (offset+t*slope)/(half_size*axial);
		float weight = (1.-smoothstep(.78,1.,max(abs(uv.x),abs(uv.y))))*interval/(1.+5.*axial*axial);
		vec3 color = transmitted(slide,uv);
		if (dissolve < 1.) { color = mix(transmitted(previous_slide,uv),color,dissolve); }
		film_light += weight * sqrt(max(color,vec3(0.)));
		haze += weight;
	}
	float facing_lamp = dot(ray,normalize(lens-gate));
	float angle = .47 + .66*smoothstep(-.92,.60,facing_lamp);
	ALBEDO = .22*lamp_tint.rgb + .19 + .85*film_light/max(haze,.0001);
	float wall_distance = abs((eye+ray*visible_distance).z-gate.z);
	float near_print = (1.-smoothstep(.08,.55,wall_distance))*smoothstep(.12,.70,-facing_lamp);
	ALPHA = angle * min(.68,1.-exp(-.18*haze)) * mix(1.,.25,near_print);
}
